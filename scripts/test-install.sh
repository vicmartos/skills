#!/usr/bin/env bash
# Test scripts/install.sh without touching your real skill directories.
#
# Usage: scripts/test-install.sh
#
# Every check runs with HOME set to a throwaway directory, against a throwaway
# repository that holds a snapshot of this working tree (tracked and untracked
# files, minus ignored ones). This checkout is only read. Exits non-zero on any
# failure.
set -euo pipefail

repo=$(git -C "$(dirname -- "${BASH_SOURCE[0]}")" rev-parse --show-toplevel)
work=$(mktemp -d "${TMPDIR:-/tmp}/test-install.XXXXXX")
work=$(cd -- "$work" && pwd -P)
trap 'rm -rf -- "$work"' EXIT

export HOME="$work/home"
mkdir -p -- "$HOME"

gitc() { git -c user.name=test -c user.email=test@example.invalid -c commit.gpgsign=false "$@"; }

# Snapshot the working tree into a fresh repository.
checkout="$work/checkout"
mkdir -p -- "$checkout"
git -C "$repo" ls-files -z --cached --others --exclude-standard |
  while IFS= read -r -d '' f; do [ -e "$repo/$f" ] && printf '%s\0' "$f"; done |
  tar -cf - -C "$repo" --null -T - | tar -xf - -C "$checkout"
gitc -C "$checkout" init -q
gitc -C "$checkout" add -A
gitc -C "$checkout" commit -qm "test snapshot"

install="$checkout/scripts/install.sh"
agents="$HOME/.agents/skills"
claude="$HOME/.claude/skills"
skills=()
for d in "$checkout"/skills/*/; do
  [ -f "$d/SKILL.md" ] && skills+=("$(basename -- "$d")")
done
expected_links=$((${#skills[@]} * 2))

pass=0
fail=0
check() {
  local name=$1
  shift
  if "$@"; then
    printf 'ok    %s\n' "$name"
    pass=$((pass + 1))
  else
    printf 'FAIL  %s\n' "$name"
    fail=$((fail + 1))
  fi
}

count_links() { find "$agents" "$claude" -mindepth 1 -maxdepth 1 -type l 2>/dev/null | wc -l | tr -d ' '; }

links_resolve_into() { # $1 = checkout root
  local l
  for l in "$agents"/* "$claude"/*; do
    [ -L "$l" ] || return 1
    [ "$(cd -- "$l" && pwd -P)" = "$1/skills/$(basename -- "$l")" ] || return 1
  done
}

snapshot() { ls -li "$agents" "$claude"; }

is_link_into() { [ -L "$1" ] && [ "$(cd -- "$1" && pwd -P)" = "$2" ]; }

no_links_left() { [ "$(count_links)" = 0 ]; }

skills_intact() {
  local s
  for s in "${skills[@]}"; do [ -f "$checkout/skills/$s/SKILL.md" ] || return 1; done
}

checkout_clean() { [ -z "$(git -C "$checkout" status --porcelain)" ]; }

# 1. link --all creates two links per skill, each into the checkout, and is idempotent.
"$install" link --all >/dev/null
check "1. link --all creates $expected_links links" [ "$(count_links)" = "$expected_links" ]
check "1. every link resolves into the checkout" links_resolve_into "$checkout"
before=$(snapshot)
second=$("$install" link --all)
check "1. a second run changes nothing" [ "$before" = "$(snapshot)" ]
check "1. a second run reports every link unchanged" \
  [ "$(grep -c '^unchanged:' <<<"$second")" = "$expected_links" ]

# 2. A plain folder is a conflict: reported, left alone, non-zero exit; --force backs it up.
"$install" remove --all >/dev/null
mkdir -p -- "$claude/to-spec"
printf 'mine\n' >"$claude/to-spec/SKILL.md"
set +e
out=$("$install" link --all 2>&1)
code=$?
set -e
check "2. a conflict exits non-zero" [ "$code" -ne 0 ]
check "2. the conflict is reported" grep -q "^conflict: *$claude/to-spec" <<<"$out"
folder_untouched() { [ ! -L "$claude/to-spec" ] && [ "$(cat "$claude/to-spec/SKILL.md")" = mine ]; }
check "2. the conflicting folder is untouched" folder_untouched
check "2. the other skills are still linked" [ "$(count_links)" = "$((expected_links - 1))" ]
"$install" link --targets claude --force to-spec >/dev/null
backed_up() {
  local b
  for b in "$HOME"/.claude/skills-backup/*/to-spec; do
    [ "$(cat "$b/SKILL.md" 2>/dev/null)" = mine ] && return 0
  done
  return 1
}
check "2. --force moves the folder to ~/.claude/skills-backup/<timestamp>/to-spec" backed_up
check "2. --force then links the skill" is_link_into "$claude/to-spec" "$checkout/skills/to-spec"

# 3. An edit through a link changes the checkout.
printf '\n<!-- edited through the link -->\n' >>"$agents/to-spec/SKILL.md"
check "3. editing ~/.agents/skills/to-spec/SKILL.md changes the checkout" \
  grep -q 'edited through the link' "$checkout/skills/to-spec/SKILL.md"
git -C "$checkout" checkout -q -- skills/to-spec/SKILL.md

# 4. remove --all deletes the links and never touches the checkout.
"$install" remove --all >/dev/null
check "4. remove --all deletes every link" no_links_left
check "4. the checkout's skills are intact" skills_intact
check "4. git status in the checkout is clean" checkout_clean

# 5. copy --ref installs a pinned revision without moving the checkout.
old_sha=$(git -C "$checkout" rev-parse HEAD)
printf '\nchanged after the snapshot\n' >>"$checkout/skills/to-spec/SKILL.md"
gitc -C "$checkout" commit -qam "change to-spec"
new_sha=$(git -C "$checkout" rev-parse HEAD)
branch=$(git -C "$checkout" symbolic-ref --short HEAD)
dest="$work/project/.claude/skills"
"$install" copy --ref "$old_sha" --dest "$dest" to-spec >/dev/null
same_as_rev() { [ "$(git -C "$checkout" show "$1:skills/to-spec/$2")" = "$(cat "$dest/to-spec/$2")" ]; }
check "5. the copied SKILL.md matches the revision" same_as_rev "$old_sha" SKILL.md
check "5. the copied references match the revision" same_as_rev "$old_sha" references/SPEC.md
check "5. .installed-from names the commit" grep -qx "commit=$old_sha" "$dest/to-spec/.installed-from"
check "5. the checkout's branch did not change" [ "$(git -C "$checkout" symbolic-ref --short HEAD)" = "$branch" ]
check "5. the checkout's HEAD did not change" [ "$(git -C "$checkout" rev-parse HEAD)" = "$new_sha" ]
"$install" update --dest "$dest" to-spec >/dev/null
check "5. update re-copies at HEAD" grep -qx "commit=$new_sha" "$dest/to-spec/.installed-from"
check "5. update backs up the old copy" [ -n "$(ls -d "$dest"-backup/*/to-spec 2>/dev/null)" ]
"$install" remove --dest "$dest" to-spec >/dev/null
check "5. remove moves a copy out of the skill directory" [ ! -e "$dest/to-spec" ]

# 6. Moving the checkout leaves dangling links. A plain link reports them as
#    conflicts and leaves them alone; link --force repoints them.
"$install" link --all >/dev/null
moved="$work/moved"
mv -- "$checkout" "$moved"
status=$("$moved/scripts/install.sh" status --all)
check "6. status reports every link as dangling" \
  [ "$(grep -c '^dangling' <<<"$status")" = "$expected_links" ]
rc=0
"$moved/scripts/install.sh" link --all >/dev/null 2>&1 || rc=$?
check "6. link without --force exits non-zero on broken links" [ "$rc" -ne 0 ]
count_broken() {
  local l n=0
  for l in "$agents"/* "$claude"/*; do
    if [ -L "$l" ] && [ ! -e "$l" ]; then n=$((n + 1)); fi
  done
  printf '%s' "$n"
}
check "6. link without --force leaves the broken links alone" \
  [ "$(count_broken)" = "$expected_links" ]
"$moved/scripts/install.sh" link --all --force >/dev/null
check "6. link --force from the new location repoints them" links_resolve_into "$moved"

# 7. A broken link from another collection is never replaced without --force.
other="$agents/to-plan"
rm -- "$other"
ln -s -- "$work/elsewhere/skills/to-plan" "$other"
rc=0
"$moved/scripts/install.sh" link --targets agents to-plan >/dev/null 2>&1 || rc=$?
check "7. a foreign broken link is a conflict" [ "$rc" -ne 0 ]
check "7. the foreign broken link is untouched" \
  [ "$(readlink -- "$other")" = "$work/elsewhere/skills/to-plan" ]

printf '\n%d passed, %d failed\n' "$pass" "$fail"
[ "$fail" -eq 0 ]
