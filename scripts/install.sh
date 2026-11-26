#!/usr/bin/env bash
# Install the skills from this checkout for Claude Code, Cursor, and Codex.
set -euo pipefail

usage() {
  cat <<'EOF'
Usage: scripts/install.sh [link|copy|update|remove|status] [options] [<skill>... | --all]

Subcommands:
  link     (default) symlink each skill folder into the targets
  copy     copy each skill as it is at --ref, with an .installed-from file
  update   re-copy copied skills whose .installed-from commit differs from --ref
  remove   delete links into this checkout; move copies to the backup folder
  status   print linked, copied, missing, conflict, or dangling per skill and target

Options:
  --all                    every skill in skills/ (status uses it by default)
  --targets agents,claude  agents = ~/.agents/skills, claude = ~/.claude/skills
                           (default: both)
  --dest <dir>             use <dir> instead of --targets, such as a project's
                           .claude/skills or .agents/skills
  --ref <rev>              revision for copy and update (default: HEAD)
  --force                  move a conflicting entry to <target>-backup/<timestamp>/
                           before installing (link and copy only)
  --dry-run                print what would happen and change nothing
  -h, --help               show this help

The script never deletes or overwrites a skill it did not install. A conflict is
reported and left alone, the other skills are processed, and the exit code is 1.
EOF
}

die() {
  printf 'install.sh: %s\n' "$*" >&2
  exit 2
}

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
repo=$(git -C "$script_dir" rev-parse --show-toplevel)
repo=$(cd -- "$repo" && pwd -P)
skills_dir="$repo/skills"

cmd=link
case "${1:-}" in
  link | copy | update | remove | status)
    cmd=$1
    shift
    ;;
esac

all=0 force=0 dry=0 targets="" dest="" ref=""
names=()
while [ $# -gt 0 ]; do
  case $1 in
    --all) all=1 ;;
    --targets) [ $# -ge 2 ] || die "--targets needs a value"; targets=$2; shift ;;
    --targets=*) targets=${1#*=} ;;
    --dest) [ $# -ge 2 ] || die "--dest needs a value"; dest=$2; shift ;;
    --dest=*) dest=${1#*=} ;;
    --ref) [ $# -ge 2 ] || die "--ref needs a value"; ref=$2; shift ;;
    --ref=*) ref=${1#*=} ;;
    --force) force=1 ;;
    --dry-run) dry=1 ;;
    -h | --help) usage; exit 0 ;;
    -*) die "unknown option: $1 (see --help)" ;;
    *) names+=("$1") ;;
  esac
  shift
done

[ -n "$targets" ] && [ -n "$dest" ] && die "use --targets or --dest, not both"
case $cmd in
  copy | update) ;;
  *) [ -z "$ref" ] || die "--ref applies to copy and update only; links follow the checkout" ;;
esac
[ "$force" = 0 ] || [ "$cmd" = link ] || [ "$cmd" = copy ] || die "--force applies to link and copy only"
if [ "$all" = 1 ] && [ ${#names[@]} -gt 0 ]; then
  die "name skills or use --all, not both"
fi
if [ "$all" = 0 ] && [ ${#names[@]} -eq 0 ]; then
  [ "$cmd" = status ] || { usage >&2; exit 2; }
  all=1
fi

# Targets.
target_dirs=()
if [ -n "$dest" ]; then
  case $dest in /*) ;; *) dest="$PWD/$dest" ;; esac
  target_dirs+=("${dest%/}")
else
  IFS=, read -r -a wanted <<<"${targets:-agents,claude}"
  for t in "${wanted[@]}"; do
    case $t in
      agents) target_dirs+=("$HOME/.agents/skills") ;;
      claude) target_dirs+=("$HOME/.claude/skills") ;;
      *) die "unknown target: $t (use agents, claude, or --dest)" ;;
    esac
  done
fi

# The revision, for copy and update.
sha=""
origin=""
if [ "$cmd" = copy ] || [ "$cmd" = update ]; then
  sha=$(git -C "$repo" rev-parse --verify --quiet "${ref:-HEAD}^{commit}") ||
    die "unknown revision: ${ref:-HEAD}"
  origin=$(git -C "$repo" remote get-url origin 2>/dev/null || printf '%s' "$repo")
fi

# Skill names.
if [ "$all" = 1 ]; then
  if [ -n "$sha" ]; then
    while IFS= read -r path; do
      names+=("${path#skills/}")
    done < <(git -C "$repo" ls-tree -d --name-only "$sha" skills/)
  else
    for d in "$skills_dir"/*/; do
      [ -f "$d/SKILL.md" ] && names+=("$(basename -- "$d")")
    done
  fi
fi
[ ${#names[@]} -gt 0 ] || die "no skills found"
for name in "${names[@]}"; do
  case $name in
    */* | .* | "") die "invalid skill name: $name" ;;
  esac
  case $cmd in
    link)
      [ -f "$skills_dir/$name/SKILL.md" ] || die "no such skill in this checkout: $name"
      ;;
    copy | update)
      git -C "$repo" cat-file -e "$sha:skills/$name/SKILL.md" 2>/dev/null ||
        die "no such skill at ${sha:0:7}: $name"
      ;;
  esac
done

timestamp=$(date +%Y%m%dT%H%M%S)
failures=0

say() { printf '%s\n' "$*"; }

exists() { [ -e "$1" ] || [ -L "$1" ]; }

# A symlink that points at this checkout's copy of the skill.
is_our_link() {
  [ -L "$1" ] || return 1
  [ "$(readlink -- "$1")" = "$skills_dir/$2" ] && return 0
  [ -d "$1" ] && [ "$(cd -- "$1" && pwd -P)" = "$skills_dir/$2" ]
}

is_dangling() { [ -L "$1" ] && [ ! -e "$1" ]; }

# A plain folder that this script copied.
is_copy() { [ -d "$1" ] && [ ! -L "$1" ] && [ -f "$1/.installed-from" ]; }

copy_commit() { sed -n 's/^commit=//p' "$1/.installed-from"; }

conflict() {
  say "conflict:  $1 ($2; left alone)"
  failures=$((failures + 1))
}

# Move an entry out of every skill directory, into <target>-backup/<timestamp>/.
backup() {
  local entry=$1 target=$2 name=$3
  local dir="$target-backup/$timestamp"
  if [ "$dry" = 1 ]; then
    say "would back up: $entry -> $dir/$name"
    return
  fi
  mkdir -p -- "$dir"
  mv -- "$entry" "$dir/$name"
  say "backed up: $entry -> $dir/$name"
}

write_copy() {
  local target=$1 name=$2
  if [ "$dry" = 1 ]; then
    say "would copy: $name at ${sha:0:7} -> $target/$name"
    return
  fi
  mkdir -p -- "$target"
  git -C "$repo" archive "$sha" "skills/$name" | tar -x -C "$target" --strip-components=1
  printf 'repository=%s\ncommit=%s\n' "$origin" "$sha" >"$target/$name/.installed-from"
  say "copied:    $target/$name (commit $sha)"
}

do_link() {
  local target=$1 name=$2
  local entry="$target/$name" src="$skills_dir/$name"
  if is_our_link "$entry" "$name"; then
    say "unchanged: $entry"
    return
  fi
  if is_dangling "$entry"; then
    local old
    old=$(readlink -- "$entry")
    case $old in
      */skills/"$name")
        if [ "$dry" = 1 ]; then
          say "would repair: $entry -> $src (was $old)"
        else
          rm -- "$entry"
          ln -s -- "$src" "$entry"
          say "repaired:  $entry -> $src (was $old)"
        fi
        return
        ;;
    esac
  fi
  if exists "$entry"; then
    if [ "$force" = 1 ]; then
      backup "$entry" "$target" "$name"
    else
      conflict "$entry" "not a link into this checkout; --force moves it to $target-backup/"
      return
    fi
  fi
  if [ "$dry" = 1 ]; then
    say "would link: $entry -> $src"
    return
  fi
  mkdir -p -- "$target"
  ln -s -- "$src" "$entry"
  say "linked:    $entry -> $src"
}

do_copy() {
  local target=$1 name=$2
  local entry="$target/$name"
  if exists "$entry"; then
    if [ "$force" = 1 ]; then
      backup "$entry" "$target" "$name"
    elif is_copy "$entry"; then
      conflict "$entry" "already copied at $(copy_commit "$entry"); use update"
      return
    else
      conflict "$entry" "already exists; --force moves it to $target-backup/"
      return
    fi
  fi
  write_copy "$target" "$name"
}

do_update() {
  local target=$1 name=$2
  local entry="$target/$name"
  if is_our_link "$entry" "$name"; then
    say "linked:    $entry (links need no update; git pull in $repo updates them)"
  elif ! exists "$entry"; then
    say "missing:   $entry (use copy to install it)"
  elif ! is_copy "$entry"; then
    conflict "$entry" "not a copy made by this script"
  elif [ "$(copy_commit "$entry")" = "$sha" ]; then
    say "current:   $entry (commit $sha)"
  else
    local old
    old=$(copy_commit "$entry")
    backup "$entry" "$target" "$name"
    write_copy "$target" "$name"
    [ "$dry" = 1 ] || say "updated:   $entry (${old:0:7} -> ${sha:0:7})"
  fi
}

do_remove() {
  local target=$1 name=$2
  local entry="$target/$name"
  if is_our_link "$entry" "$name"; then
    if [ "$dry" = 1 ]; then
      say "would remove link: $entry"
    else
      rm -- "$entry"
      say "removed:   $entry"
    fi
  elif is_copy "$entry"; then
    backup "$entry" "$target" "$name"
  elif is_dangling "$entry"; then
    conflict "$entry" "dangling link to $(readlink -- "$entry"); run link to repair it, or delete the link yourself"
  elif exists "$entry"; then
    conflict "$entry" "not installed by this script"
  else
    say "missing:   $entry"
  fi
}

do_status() {
  local target=$1 name=$2
  local entry="$target/$name" state
  if is_our_link "$entry" "$name"; then
    state="linked"
  elif is_dangling "$entry"; then
    state="dangling (-> $(readlink -- "$entry"))"
  elif is_copy "$entry"; then
    state="copied ($(copy_commit "$entry"))"
  elif [ -L "$entry" ]; then
    state="conflict (link to $(readlink -- "$entry"))"
  elif exists "$entry"; then
    state="conflict (not installed by this script)"
  else
    state="missing"
  fi
  printf '%-9s %-19s %s\n' "${state%% *}" "$name" "$entry${state#"${state%% *}"}"
}

for target in "${target_dirs[@]}"; do
  for name in "${names[@]}"; do
    "do_$cmd" "$target" "$name"
  done
done

if [ "$cmd" != status ] && [ "$failures" -gt 0 ]; then
  say "$failures conflict(s) left alone." >&2
  exit 1
fi
