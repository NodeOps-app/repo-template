#!/usr/bin/env bash
# PreToolUse hook for Edit | Write | MultiEdit.
# Refuses any write to a path that looks like a secret or credential.
# Returns JSON on stdout per Claude Code hook protocol; non-zero exit blocks.

set -euo pipefail

payload="$(cat)"
file_path="$(jq -r '.tool_input.file_path // .tool_input.path // ""' <<<"$payload")"

if [[ -z "$file_path" ]]; then
  exit 0
fi

# Patterns that indicate secret material. Adjust per project.
deny_re='(^|/)(\.env(\.[^/]+)?|\.envrc|.*\.pem|.*\.key|.*\.p12|.*\.pfx|.*\.kdbx|.*credentials.*|.*secret.*|id_rsa|id_ed25519|.*\.sops\.yaml|.*\.sops\.pem)$'

# Whitelisted example / template files are allowed (devs commit those on purpose).
allow_re='(\.env\.example|\.env\.sample|secrets\.example\.[^/]+)$'

base="$(basename "$file_path")"

if [[ "$base" =~ $allow_re ]]; then
  exit 0
fi

if [[ "$file_path" =~ $deny_re || "$base" =~ $deny_re ]]; then
  cat <<EOF
{
  "decision": "block",
  "reason": "pre-edit-secret-scan: refused to write to ${file_path}. Path matches secret pattern. If this is intentional, commit a .example file or update the deny_re in .claude/hooks/pre-edit-secret-scan.sh."
}
EOF
  exit 2
fi

exit 0
