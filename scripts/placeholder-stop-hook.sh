#!/usr/bin/env bash
# Stop hook: block once when the last assistant message has a shell code block containing an
# angle-bracket placeholder such as <id> or <path>. Pasted literally, bash reads it as a redirect.
# Why a hook: a memory rule against placeholders already existed and was still broken.
# Behaviour: reads the Stop payload on stdin (no jq), checks only fenced blocks tagged
# bash/sh/shell/zsh/console or untagged, ignores heredocs (<<), redirects (< file, 2>&1) because it
# needs the form <word> with no spaces. Blocks at most once per turn (stop_hook_active guard).
# Fails open on any problem. Registered under "Stop" in ~/.posit/assistant/settings.json.
payload=$(cat)
case "$payload" in *'"stop_hook_active":true'*|*'"stop_hook_active": true'*) exit 0 ;; esac
case "$payload" in *last_assistant_message*) ;; *) exit 0 ;; esac

hits=$(printf '%s' "$payload" \
  | sed 's/.*"last_assistant_message" *: *"//' \
  | sed 's/\\n/\n/g; s/\\"/"/g; s/\\\\/\\/g' \
  | awk '
      BEGIN { state = 0 }   # 0 outside, 1 in shell fence, 2 in other fence
      /^[ \t]*```/ {
        if (state != 0) { state = 0; next }
        lang = $0; sub(/^[ \t]*```/, "", lang); gsub(/[ \t\r]/, "", lang)
        state = (lang == "" || lang ~ /^(bash|sh|shell|zsh|console)$/) ? 1 : 2
        next
      }
      state == 1 && /<[A-Za-z][A-Za-z0-9_-]*>/ && !/^[ \t]*#/ {
        match($0, /<[A-Za-z][A-Za-z0-9_-]*>/); print substr($0, RSTART, RLENGTH)
      }
    ' 2>/dev/null | sort -u | head -5 | tr '\n' ' ')

[ -z "$hits" ] && exit 0
printf '{"decision":"block","reason":"A shell code block in your last message contains angle-bracket placeholders (%s). Pasted literally they break the shell. Replace each with the real value from earlier in the conversation, or split the step so the value is known first, then resend the block."}\n' "$hits"
exit 0
