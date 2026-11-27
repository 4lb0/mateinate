#!/bin/sh
#
# Print the mateinate segment for the tmux status bar, or nothing when the
# daemon is not running. Meant to be run as a tmux #() command, so it has to
# stay cheap: it reads daemon.pid and checks that the process is alive, the
# same signal `mateinate status` reports as "daemon : running".
#
# Called by mateinate.tmux; options come from the user's tmux.conf:
#
#   set -g @mateinate-status-icon '🧉'
#   set -g @mateinate-status-style 'fg=#282a36,bg=#f1fa8c,bold'
#
set -u

STATE="${MATEINATE_STATE:-$HOME/Library/Application Support/mateinate}"

option() {
  command -v tmux >/dev/null 2>&1 || return 0
  tmux show-option -gqv "$1" 2>/dev/null || true
}

icon=$(option @mateinate-status-icon)
icon=${icon:-🧉}
style=$(option @mateinate-status-style)
style=${style:-fg=#282a36,bg=#f1fa8c,bold}

pid=$(cat "$STATE/daemon.pid" 2>/dev/null) || exit 0
[ -n "$pid" ] || exit 0
kill -0 "$pid" 2>/dev/null || exit 0

printf '#[%s] %s ' "$style" "$icon"
