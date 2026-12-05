#!/usr/bin/env bash
# PostToolUse hook (matcher "write|edit"): strip CR from the file the assistant just wrote or
# edited, when it is a text file inside the llm-skills clone. On Windows the write and edit
# tools can leave CRLF behind, after which multi-line edit calls fail with "string not found"
# (see github-skill-maintenance/references/pitfalls.md). Doing it here removes the need for the
# assistant to remember a check before every edit.
#
# Configure in ~/.posit/assistant/settings.json:
#   "PostToolUse": [{"matcher": "write|edit",
#                    "hooks": [{"type": "command", "command": "bash <repo>/scripts/normalise-eol-hook.sh",
#                               "timeout": 10}]}]
#
# Always exits 0 (fail open) and prints nothing. Touches sh, sbatch and slurm files in any
# project, and files whose path contains "llm-skills/" with extension md, R, sh, py, tsv,
# yml or yaml (the types .gitattributes forces to LF). Reads tool_input.file_path from the JSON payload on stdin.

payload=$(cat 2>/dev/null) || exit 0
tool=$(printf '%s' "$payload" | sed -n 's/.*"tool_name" *: *"\([^"]*\)".*/\1/p' | head -n1)
case "$tool" in write|edit) ;; *) exit 0 ;; esac
f=$(printf '%s' "$payload" | sed -n 's/.*"file_path" *: *"\([^"]*\)".*/\1/p' | head -n1)
# JSON escapes backslashes in Windows paths; turn every run of them into one slash
f=$(printf '%s' "$f" | tr '\\' '/' | sed 's#//*#/#g')
case "$f" in /*|[A-Za-z]:/*) ;; *)
  # relative path (tools resolve it against the working directory)
  cwd=$(printf '%s' "$payload" | sed -n 's/.*"cwd" *: *"\([^"]*\)".*/\1/p' | head -n1 | tr '\\' '/' | sed 's#//*#/#g')
  f="${cwd:-${PA_PROJECT_DIR:-.}}/$f" ;;
esac
[ -f "$f" ] || exit 0
# Shell and batch scripts are never validly CRLF, in any project (cluster scripts)
case "$f" in *.sh|*.sbatch|*.slurm) sed -i 's/\r$//' "$f" 2>/dev/null; exit 0 ;; esac
case "$f" in *llm-skills/*) ;; *) exit 0 ;; esac
case "$f" in *.md|*.R|*.sh|*.py|*.tsv|*.yml|*.yaml) ;; *) exit 0 ;; esac
sed -i 's/\r$//' "$f" 2>/dev/null
exit 0
