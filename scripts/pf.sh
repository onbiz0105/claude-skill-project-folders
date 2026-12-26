#!/usr/bin/env bash
# usage: pf.sh check | next <0|1|2|3|4> | rename <old> <new>
# Project root: PF_ROOT, default = current directory.
set -euo pipefail
ROOT="${PF_ROOT:-$PWD}"
SESS="$HOME/.claude/projects"

# Rule: {3 digits}_{category}_{lowercase-hyphen}. Allowed categories per band. (keep in sync with SKILL.md)
valid() {
  [[ $1 =~ ^([0-9])[0-9]{2}_([a-z]+)_[a-z0-9]+(-[a-z0-9]+)*$ ]] || return 1
  local cat=${BASH_REMATCH[2]}
  [[ $cat != common ]] || return 1
  case ${BASH_REMATCH[1]} in
    0) [[ ! $cat =~ ^(skill|plugin)$ ]] ;;   # free category, except skill/plugin (those are 1xx)
    1) [[ $cat =~ ^(skill|plugin)$ ]] ;;
    2) [[ $cat =~ ^(web|desktop|mobile|api|bot)$ ]] ;;
    3) [[ $cat == design ]] ;;
    4) [[ $cat == tool ]] ;;
    *) return 1 ;;
  esac
}

enc() { printf '%s' "$1" | sed 's/[^A-Za-z0-9]/-/g'; }  # Claude session folder name rule

case "${1:-}" in
  check)
    bad=0
    for d in "$ROOT"/*/; do
      n=$(basename "$d")
      valid "$n" && echo "OK   $n" || { echo "BAD  $n"; bad=1; }
    done
    exit $bad ;;
  next)
    b=${2:?first digit of the band (0,1,2,3,4)}
    max=$(ls -1 "$ROOT" | grep -E "^${b}[0-9]{2}_" | cut -c1-3 | sort | tail -1 || true)
    printf '%03d\n' $(( 10#${max:-${b}00} + 1 )) ;;
  rename)
    old=${2:?old name}; new=${3:?new name}
    [[ -d $ROOT/$old ]] || { echo "not found: $old" >&2; exit 1; }
    [[ ! -e $ROOT/$new ]] || { echo "already exists: $new" >&2; exit 1; }
    valid "$new" || { echo "rule violation: $new" >&2; exit 1; }
    mv "$ROOT/$old" "$ROOT/$new"
    os="$SESS/$(enc "$ROOT/$old")"; ns="$SESS/$(enc "$ROOT/$new")"
    if [[ -d $os ]]; then
      [[ ! -e $ns ]] || { echo "session folder already exists: $ns" >&2; exit 1; }
      mv "$os" "$ns" && echo "session folder moved: $(basename "$ns")"
    fi
    echo "--- .md files that still contain the old name (fix by hand)"
    grep -rIn --include=*.md --exclude-dir=.venv "$old" "$ROOT/$new" | cut -c1-120 || true
    [[ -d $ROOT/$new/.venv ]] && echo "!!! .venv has the old path baked in: recreate it"
    exit 0 ;;
  *) sed -n '2p' "$0" >&2; exit 2 ;;
esac
