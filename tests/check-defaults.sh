#!/usr/bin/env bash
set -euo pipefail

repo_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
audit="$repo_dir/scripts/audit-whitespace.sh"
tmp_dir="$(mktemp -d)"
trap 'rm -rf "$tmp_dir"' EXIT

clean_dir="$tmp_dir/clean"
dirty_dir="$tmp_dir/dirty"
mkdir -p "$clean_dir" "$dirty_dir"

printf '%s\n' '#!/usr/bin/env bash' > "$clean_dir/ok.sh"
printf '%s\n' 'printf "ok\n"' >> "$clean_dir/ok.sh"

if ! "$audit" "$clean_dir" > "$tmp_dir/clean.out" 2>&1; then
  printf '%s\n' 'expected clean tree to pass'
  cat "$tmp_dir/clean.out"
  exit 1
fi

grep -q 'no whitespace issues' "$tmp_dir/clean.out"

printf '%s\n' '#!/usr/bin/env bash' > "$dirty_dir/bad.sh"
printf '%s' 'echo bad   ' >> "$dirty_dir/bad.sh"

set +e
"$audit" "$dirty_dir" > "$tmp_dir/dirty.out" 2>&1
status=$?
set -e

if [ "$status" -ne 1 ]; then
  printf 'expected exit 1, got %s\n' "$status"
  cat "$tmp_dir/dirty.out"
  exit 1
fi

grep -q 'trailing whitespace' "$tmp_dir/dirty.out"
grep -q 'missing final newline' "$tmp_dir/dirty.out"

printf '%s\n' 'audit tests passed'
