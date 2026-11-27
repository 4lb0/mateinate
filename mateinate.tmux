#!/bin/sh
#
# tmux plugin entry point: TPM runs every *.tmux file in the plugin directory,
# so this file only prepends the segment (scripts/status.sh) to status-right.
# The segment is a tmux #() command, so tmux re-evaluates it on each status
# refresh: it follows the daemon on its own, no key binding and no polling.
#
# List the plugin *after* the theme that builds status-right, or the theme
# overwrites it:
#
#   set -g @plugin 'dracula/tmux'
#   set -g @plugin '4lb0/mateinate'
#
# Options (defaults shown):
#
#   set -g @mateinate-status-icon '🧉'
#   set -g @mateinate-status-style 'fg=#282a36,bg=#f1fa8c,bold'   # dracula yellow
#
set -u

DIR=$(cd "$(dirname "$0")" && pwd -P)
MARK="#($DIR/scripts/status.sh)"

# Without a tmux server (CI, plain shells) there is nothing to do.
command -v tmux >/dev/null 2>&1 || exit 0
current=$(tmux show-option -gv status-right 2>/dev/null) || exit 0

# Drop a previous copy so a config reload never stacks two segments. The path
# is loose on purpose: a symlinked or moved checkout still gets stripped.
current=$(printf '%s' "$current" |
  sed -E 's|^#\([^)]*/scripts/status\.sh\)||')

tmux set-option -g status-right "$MARK$current" >/dev/null 2>&1 || true
tmux refresh-client -S >/dev/null 2>&1 || true
