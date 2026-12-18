#!/bin/sh
# Checks that a change to the plugin comes with a version bump and a changelog entry.
#
#   scripts/check-version.sh --staged   compare the index with HEAD (pre-commit hook)
#   scripts/check-version.sh <ref>      compare HEAD with <ref>, e.g. origin/main (CI)
#
# Rules:
#   1. If anything under skills/ or .claude-plugin/plugin.json changed, the version
#      in plugin.json must be higher than before.
#   2. A new version must be MAJOR.MINOR.PATCH and have a "## [x.y.z]" heading in
#      CHANGELOG.md.
#   3. marketplace.json must not set a version, so plugin.json stays the one source.

set -u
cd "$(git rev-parse --show-toplevel)" || exit 2

if [ "${1:-}" = "--staged" ]; then
  base=HEAD; new=""          # "" reads the index: git show :path
  changed=$(git diff --cached --name-only)
elif [ -n "${1:-}" ]; then
  base=$1; new=HEAD
  changed=$(git diff --name-only "$base"...HEAD) || exit 2
else
  echo "usage: $0 --staged | <base-ref>" >&2; exit 2
fi

show() { git show "$1:$2" 2>/dev/null; }
version_of() { sed -n 's/^ *"version": *"\([^"]*\)".*/\1/p' | head -n 1; }
fail() { echo "check-version: $1" >&2; exit 1; }

old_v=$(show "$base" .claude-plugin/plugin.json | version_of)
new_v=$(show "$new" .claude-plugin/plugin.json | version_of)

if show "$new" .claude-plugin/marketplace.json | grep -q '"version"'; then
  fail "set the version in .claude-plugin/plugin.json only, not in marketplace.json"
fi

plugin_changed=$(printf '%s\n' "$changed" | grep -E '^(skills/|\.claude-plugin/plugin\.json$)')
[ -n "$plugin_changed" ] || [ "$old_v" != "$new_v" ] || exit 0

[ -n "$new_v" ] || fail "plugin.json has no version"
echo "$new_v" | grep -Eq '^(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)$' \
  || fail "version '$new_v' is not MAJOR.MINOR.PATCH"

# True when $1 is a higher MAJOR.MINOR.PATCH than $2. An empty $2 counts as 0.0.0.
higher() {
  set -- $(echo "$1 ${2:-0.0.0}" | tr '.' ' ')
  [ "$1" -ne "$4" ] && { [ "$1" -gt "$4" ]; return; }
  [ "$2" -ne "$5" ] && { [ "$2" -gt "$5" ]; return; }
  [ "$3" -gt "$6" ]
}
higher "$new_v" "$old_v" || fail "plugin changed, so raise the version in .claude-plugin/plugin.json above ${old_v:-none} and add it to CHANGELOG.md. Changed:
$plugin_changed"

show "$new" CHANGELOG.md | grep -Fq "## [$new_v]" \
  || fail "CHANGELOG.md has no '## [$new_v]' section"
exit 0
