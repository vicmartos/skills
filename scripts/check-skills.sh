#!/usr/bin/env bash
# Validate every skill under skills/ against the collection's structure rules.
#
# Usage: scripts/check-skills.sh
#
# Exits non-zero when any check fails. Warnings do not fail the run.
# Checks:
#   1. frontmatter name equals the folder name, is kebab-case, and is at most 64 characters
#   2. description is present, at most 1,024 characters, and says "Use when" and "Not for"
#   3. SKILL.md is at most 500 lines (warns outside 60-150)
#   4. relative links under skills/ resolve inside the skill and never start with ../;
#      reference files link to no other file
#   5. the artifact-rules block is identical in every skill that writes files
#   6. SKILL.md has the required sections, in skeleton order, and every step says "Done when"
#   7. skills-ref validate, when skills-ref is installed, on a copy of each skill
#      without the tool-specific keys disable-model-invocation and argument-hint
#   8. no file under skills/ mentions the old docs/changes/ default
# Extra skeleton checks: only known frontmatter keys, no $ARGUMENTS placeholder.
set -euo pipefail

repo=$(git -C "$(dirname "${BASH_SOURCE[0]}")" rev-parse --show-toplevel)
status=0

python3 -I - "$repo" <<'PY' || status=1
import re
import sys
from pathlib import Path

repo = Path(sys.argv[1])
skills_root = repo / "skills"
errors: list[str] = []
warnings: list[str] = []


def rel(path: Path) -> str:
    return str(path.relative_to(repo))


def err(path: Path, msg: str) -> None:
    errors.append(f"{rel(path)}: {msg}")


def warn(path: Path, msg: str) -> None:
    warnings.append(f"{rel(path)}: {msg}")


NAME_RE = re.compile(r"^[a-z0-9]+(-[a-z0-9]+)*$")
ALLOWED_KEYS = {
    "name", "description", "disable-model-invocation", "argument-hint",
    "license", "compatibility", "metadata", "allowed-tools",
}
SECTIONS = ["Inputs", "Rules", "Steps", "Output", "Stop conditions", "Next step", "Where to save"]
REQUIRED = ["Inputs", "Steps", "Output", "Stop conditions", "Next step"]
START = "<!-- artifact-rules:start -->"
END = "<!-- artifact-rules:end -->"
FILE_LINE = "File for this skill:"
LINK_RE = re.compile(r"\[[^\]]*\]\(([^)\s]+)(?:\s+\"[^\"]*\")?\)")
SCHEME_RE = re.compile(r"^[a-zA-Z][a-zA-Z0-9+.-]*:")
FENCE_RE = re.compile(r"^\s{0,3}(`{3,}|~{3,})")
INLINE_CODE_RE = re.compile(r"(`+)(?:(?!\1).)+?\1")


def strip_code(text: str) -> str:
    """Blank out fenced blocks and inline code, keeping line numbers."""
    out = []
    fence = None
    for line in text.split("\n"):
        m = FENCE_RE.match(line)
        if fence is None and m:
            fence = m.group(1)
            out.append("")
            continue
        if fence is not None:
            stripped = line.strip()
            if stripped.startswith(fence[0] * len(fence)) and set(stripped) == {fence[0]}:
                fence = None
            out.append("")
            continue
        out.append(INLINE_CODE_RE.sub("", line))
    return "\n".join(out)


def parse_frontmatter(path: Path, text: str):
    lines = text.split("\n")
    if not lines or lines[0].strip() != "---":
        err(path, "missing YAML frontmatter")
        return None
    for end in range(1, len(lines)):
        if lines[end].strip() == "---":
            break
    else:
        err(path, "frontmatter is not closed with ---")
        return None
    fm = {}
    for raw in lines[1:end]:
        if not raw.strip() or raw.lstrip().startswith("#") or raw[0] in " \t":
            continue
        key, sep, value = raw.partition(":")
        key = key.strip()
        if not sep:
            err(path, f"malformed frontmatter line: {raw!r}")
            continue
        value = value.strip()
        if value[:1] in ("'", '"'):
            if len(value) < 2 or value[-1] != value[0]:
                err(path, f"frontmatter {key}: unbalanced quotes")
            value = value[1:-1]
        elif ": " in value or " #" in value:
            err(path, f"frontmatter {key}: quote the value, it contains ': ' or ' #'")
        if key not in ALLOWED_KEYS:
            err(path, f"frontmatter key {key!r} is not allowed (context/agent are tool-specific)")
        fm[key] = value
    return fm


def sections(code_free: str):
    found = []
    for i, line in enumerate(code_free.split("\n"), 1):
        m = re.match(r"^## (.+?)\s*$", line)
        if m:
            found.append((m.group(1), i))
    return found


def check_steps(path: Path, code_free: str) -> None:
    lines = code_free.split("\n")
    in_steps = False
    items: list[list[str]] = []
    for line in lines:
        if line.startswith("## "):
            in_steps = line.strip() == "## Steps"
            continue
        if not in_steps:
            continue
        if re.match(r"^\d+\. ", line):
            items.append([line])
        elif items:
            items[-1].append(line)
    if not items:
        err(path, "## Steps has no numbered steps")
    for item in items:
        if "Done when" not in "\n".join(item):
            err(path, f"step does not say 'Done when': {item[0][:60]!r}")


def check_links(path: Path, skill_dir: Path, code_free: str) -> None:
    in_refs = path.parent.name == "references"
    for lineno, line in enumerate(code_free.split("\n"), 1):
        for target in LINK_RE.findall(line):
            if SCHEME_RE.match(target) or target.startswith("#"):
                continue
            target = target.split("#", 1)[0]
            if not target:
                continue
            where = f"line {lineno}: link {target!r}"
            if target.startswith("../"):
                err(path, f"{where} leaves the skill folder")
                continue
            if in_refs:
                err(path, f"{where}: reference files must not link to other files (one level deep)")
                continue
            resolved = (path.parent / target).resolve()
            try:
                resolved.relative_to(skill_dir.resolve())
            except ValueError:
                err(path, f"{where} resolves outside the skill folder")
                continue
            if not resolved.exists():
                err(path, f"{where} does not resolve")


blocks: dict[str, str] = {}
skill_dirs = sorted(p for p in skills_root.iterdir() if p.is_dir())
if not skill_dirs:
    errors.append("skills/: no skill folders found")

for skill_dir in skill_dirs:
    skill = skill_dir / "SKILL.md"
    if not skill.is_file():
        err(skill_dir, "missing SKILL.md")
        continue
    text = skill.read_text(encoding="utf-8")
    fm = parse_frontmatter(skill, text) or {}

    # 1. name
    name = fm.get("name", "")
    if name != skill_dir.name:
        err(skill, f"name {name!r} does not match folder {skill_dir.name!r}")
    if not NAME_RE.match(name) or len(name) > 64:
        err(skill, f"name {name!r} must be lowercase kebab-case, at most 64 characters")

    # 2. description
    desc = fm.get("description", "")
    if not desc:
        err(skill, "description is empty")
    if len(desc) > 1024:
        err(skill, f"description is {len(desc)} characters (max 1,024)")
    for phrase in ("Use when", "Not for"):
        if phrase not in desc:
            err(skill, f"description lacks {phrase!r}")

    # 3. length
    n_lines = len(text.rstrip("\n").split("\n"))
    if n_lines > 500:
        err(skill, f"{n_lines} lines (max 500)")
    elif not 60 <= n_lines <= 150:
        warn(skill, f"{n_lines} lines (target 60-150)")

    if "$ARGUMENTS" in text:
        err(skill, "uses $ARGUMENTS, which Cursor does not substitute")

    code_free = strip_code(text)

    # 6. sections and order
    found = sections(code_free)
    names = [s for s, _ in found]
    for required in REQUIRED:
        if required not in names:
            err(skill, f"missing section '## {required}'")
    known = [s for s in names if s in SECTIONS]
    if known != sorted(known, key=SECTIONS.index):
        err(skill, f"sections out of order: {known}")
    for s, line in found:
        if s not in SECTIONS:
            warn(skill, f"line {line}: section '## {s}' is not in the skeleton")
    check_steps(skill, code_free)

    # 5. artifact-rules block
    has_start, has_end = START in text, END in text
    if has_start != has_end:
        err(skill, "artifact-rules markers are unbalanced")
    elif has_start:
        block = text.split(START, 1)[1].split(END, 1)[0]
        blocks[skill_dir.name] = block
        after = text.split(END, 1)[1].lstrip("\n").split("\n", 1)[0]
        if not after.startswith(FILE_LINE):
            err(skill, f"the line after the artifact-rules block must start with '{FILE_LINE}'")
    elif FILE_LINE in text or "## Where to save" in code_free:
        err(skill, "writes files but has no artifact-rules block")

    # 4 and 8 for every file in the skill
    for f in sorted(skill_dir.rglob("*")):
        if not f.is_file():
            continue
        if f.parent != skill_dir and f.parent.parent != skill_dir:
            err(f, "files must sit at most one folder below the skill")
        try:
            content = f.read_text(encoding="utf-8")
        except UnicodeDecodeError:
            continue
        if "docs/changes/" in content:
            err(f, "mentions the old docs/changes/ default")
        if f.suffix == ".md":
            check_links(f, skill_dir, strip_code(content))

# 5. identical blocks
if blocks:
    reference_name, reference = next(iter(blocks.items()))
    counts: dict[str, int] = {}
    for b in blocks.values():
        counts[b] = counts.get(b, 0) + 1
    majority = max(counts, key=counts.get)
    for skill_name, b in blocks.items():
        if b != majority:
            errors.append(
                f"skills/{skill_name}/SKILL.md: artifact-rules block differs from the other "
                f"{counts[majority]} copies"
            )

for w in warnings:
    print(f"warn: {w}")
for e in errors:
    print(f"FAIL: {e}")
print(f"{len(skill_dirs)} skills checked, {len(blocks)} artifact-rules blocks, "
      f"{len(errors)} failures, {len(warnings)} warnings")
sys.exit(1 if errors else 0)
PY

# 7. skills-ref, when installed. The spec allows only its own frontmatter keys,
#    so skills-ref rejects keys that Cursor and Claude Code read. Validate a
#    copy of each skill without those keys, so any other failure still counts.
tool_keys='disable-model-invocation|argument-hint'
if command -v skills-ref >/dev/null 2>&1; then
  tmp=$(mktemp -d "${TMPDIR:-/tmp}/check-skills.XXXXXX")
  trap 'rm -rf -- "$tmp"' EXIT
  for dir in "$repo"/skills/*/; do
    dir=${dir%/}
    name=$(basename -- "$dir")
    cp -R -- "$dir" "$tmp/$name"
    # Drop the tool-specific keys from the frontmatter only (between the first two ---).
    awk -v keys="^($tool_keys):" '
      NR == 1 && /^---[[:space:]]*$/ { infm = 1; print; next }
      infm && /^---[[:space:]]*$/ { infm = 0; print; next }
      infm && $0 ~ keys { next }
      { print }
    ' "$dir/SKILL.md" >"$tmp/$name/SKILL.md"
    if out=$(skills-ref validate "$tmp/$name" 2>&1); then
      printf '%s\n' "${out//"$tmp/"/"$repo/skills/"}"
    else
      printf '%s\n' "${out//"$tmp/"/"$repo/skills/"}"
      status=1
    fi
  done
  echo "note: skills-ref ran without the tool-specific keys ${tool_keys//|/, } (check 7)"
else
  echo "skip: skills-ref is not installed (check 7)"
fi

exit "$status"
