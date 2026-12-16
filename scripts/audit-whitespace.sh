#!/usr/bin/env bash
set -euo pipefail

usage() {
  printf '%s\n' 'usage: audit-whitespace.sh [directory]'
  printf '%s\n' ''
  printf '%s\n' 'Reports trailing whitespace and missing final newlines.'
  printf '%s\n' 'Exit codes: 0 clean, 1 issues, 2 bad arguments.'
}

if [ "${1:-}" = '-h' ] || [ "${1:-}" = '--help' ]; then
  usage
  exit 0
fi

target="${1:-.}"

if [ ! -d "$target" ]; then
  printf 'not a directory: %s\n' "$target" >&2
  exit 2
fi

issues=0
checked=0

is_text_file() {
  case "$1" in
    *.sh|*.bash|*.py|*.pyi|*.go|*.rs|*.js|*.jsx|*.ts|*.tsx) return 0 ;;
    *.json|*.jsonc|*.yml|*.yaml|*.toml|*.md|*.markdown) return 0 ;;
    *.sol|*.css|*.scss|*.less|*.html|*.htm|*.xml|*.svg) return 0 ;;
    *.ini|*.cfg|*.conf|*.editorconfig) return 0 ;;
    *) return 1 ;;
  esac
}

while IFS= read -r -d '' file; do
  base="${file##*/}"
  if ! is_text_file "$base"; then
    continue
  fi
  checked=$((checked + 1))

  if matches=$(grep -n '[[:blank:]]$' "$file" 2>/dev/null); then
    issues=$((issues + 1))
    printf '%s\n' "$file"
    while IFS= read -r line; do
      printf '  trailing whitespace: %s\n' "$line"
    done <<< "$matches"
  fi

  if [ -s "$file" ]; then
    last_lines=$(tail -c 1 "$file" | wc -l | tr -d ' ')
    if [ "$last_lines" -eq 0 ]; then
      issues=$((issues + 1))
      printf '%s\n' "$file"
      printf '%s\n' '  missing final newline'
    fi
  fi
done < <(find "$target" -type f ! -path '*/.git/*' -print0)

printf 'checked %s files\n' "$checked"
if [ "$issues" -gt 0 ]; then
  printf 'found %s issues\n' "$issues"
  exit 1
fi

printf '%s\n' 'no whitespace issues'
exit 0
