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

status=0
output=$(lefthook run pre-commit --all-files --no-tty --colors off 2>&1) || status=1
push_output=$(lefthook run pre-push --no-tty --colors off 2>&1) || status=1

if [[ $status -ne 0 ]]; then
  {
    echo "Lefthook checks failed (pre-commit on all files, pre-push). Fix the problems below, then finish:"
    echo "$output"
    echo "$push_output"
  } >&2
  exit 2
fi
