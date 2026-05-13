#!/usr/bin/env bash
# PreToolUse hook for Bash.
# Blocks destructive shell commands that the user must confirm explicitly.

set -euo pipefail

payload="$(cat)"
cmd="$(jq -r '.tool_input.command // ""' <<<"$payload")"

if [[ -z "$cmd" ]]; then
  exit 0
fi

# Patterns considered destructive and out-of-scope for an agent.
# Each entry: regex + reason.
declare -a denies=(
  '(^|[^[:alnum:]])git[[:space:]]+push[[:space:]]+(-f|--force(-with-lease)?[^[:space:]]*)|git[[:space:]]+push[[:space:]]+--force=force-with-lease|"force pushing is destructive"'
  '(^|[^[:alnum:]])git[[:space:]]+reset[[:space:]]+--hard|"git reset --hard discards working-tree changes"'
  '(^|[^[:alnum:]])git[[:space:]]+clean[[:space:]]+-[a-z]*f|"git clean -f deletes untracked files"'
  '(^|[^[:alnum:]])git[[:space:]]+branch[[:space:]]+-D|"git branch -D force-deletes branches"'
  '(^|[^[:alnum:]])git[[:space:]]+checkout[[:space:]]+(--|\.\b)|"git checkout -- discards changes"'
  '(^|[^[:alnum:]])rm[[:space:]]+(-[a-zA-Z]*r[a-zA-Z]*f|-rf|-fr)[[:space:]]+/|"rm -rf against an absolute path"'
  'DROP[[:space:]]+TABLE|"DROP TABLE is irreversible — run via migration"'
  'TRUNCATE[[:space:]]+TABLE|"TRUNCATE is irreversible"'
  '--no-verify|"--no-verify bypasses pre-commit hooks; fix the failing hook instead"'
  '--no-gpg-sign|"--no-gpg-sign skips commit signing"'
)

for entry in "${denies[@]}"; do
  re="${entry%%|*}"
  reason="${entry#*|}"
  reason="${reason#\"}"
  reason="${reason%\"}"
  if [[ "$cmd" =~ $re ]]; then
    jq -nc --arg r "pre-bash-guard: $reason. Command: $cmd" \
      '{decision:"block", reason:$r}'
    exit 2
  fi
done

exit 0
