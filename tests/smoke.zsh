#!/usr/bin/env zsh
set -euo pipefail

repo_root="$(cd "${0:h}/.." && /bin/pwd -P)"
tmp="$(mktemp -d "${TMPDIR:-/tmp}/tmux-dir-test.XXXXXX")"
socket="$tmp/socket"
work="$tmp/project"

cleanup() {
  TMUX_DIR_TMUX_ARGS="-S $socket" tmux kill-server 2>/dev/null || true
  rm -rf "$tmp"
}
trap cleanup EXIT

mkdir -p "$work"
export PATH="$repo_root/bin:$PATH"
export TMUX_DIR_TMUX_ARGS="-S $socket"
unset TMUX TMUX_PANE

name="$(tmux-dir --name "$work")"
[[ "$name" == project ]] || {
  print -u2 -- "expected session name project, got $name"
  exit 1
}

tmux -S "$socket" new-session -d -s "$name" -c "$work"
tmux -S "$socket" set-option -q -t "$name" @dir_path "$work"

listed="$(tmux-dir --list)"
[[ "$listed" == $'project\t'"$work" ]] || {
  print -u2 -- "unexpected list output: $listed"
  exit 1
}

colored="$(tmux-dir --list | tmux-dir --colorize)"
[[ "$colored" == *$'\e['*project*"$work"* ]] || {
  print -u2 -- "colorized output missing expected session"
  exit 1
}

print -- "smoke ok"
