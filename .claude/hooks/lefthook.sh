#!/usr/bin/env bash
set -uo pipefail

if grep -Eq '"stop_hook_active"[[:space:]]*:[[:space:]]*true'; then
  exit 0
fi

if ! command -v lefthook >/dev/null 2>&1; then
  echo "Skipped the automated checks: lefthook is not installed. Install it (https://lefthook.dev) to run the checks before the agent finishes." >&2
  exit 0
fi

cd "${CLAUDE_PROJECT_DIR:-$(dirname "$0")/../..}" || exit 0

if [[ -z "$(git status --porcelain)" ]]; then
  exit 0
fi

export LEFTHOOK_OUTPUT="failure,execution_out"

# All files in the working tree, new files too (`--all-files` gives only the tracked ones)
file_args=()
while IFS= read -r file; do
  [[ -e "$file" ]] && file_args+=(--file "$file")
done < <(git ls-files --cached --others --exclude-standard)

if ! output=$(lefthook run validate "${file_args[@]}" --no-tty --colors off 2>&1); then
  {
    echo "Lefthook checks failed (the \`validate\` hook in lefthook.yml). Fix the problems below, then finish:"
    echo "$output"
  } >&2
  exit 2
fi
