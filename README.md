# tmux-dir

Directory-backed tmux sessions with a fast picker.

`tmux-dir` creates or attaches to a tmux session named from the current
directory. It records the canonical directory in a tmux option, so later picker
views can show where each session belongs.

## Install

Requirements:

- zsh
- tmux
- fzf, optional but recommended

Link the scripts somewhere on `PATH`:

```sh
ln -sf "$PWD/bin/tmux-dir" ~/.local/bin/tmux-dir
ln -sf "$PWD/bin/tmux-dir-ssh" ~/.local/bin/tmux-dir-ssh
ln -sf "$PWD/bin/tmux-dir-send" ~/.local/bin/tmux-dir-send
```

## Usage

Create or attach to a session for the current directory:

```sh
tmux-dir
```

Create or attach for another directory:

```sh
tmux-dir ~/github/example
```

Choose from existing directory-backed sessions:

```sh
tmux-dir --choose
```

Print the session name that would be used for a directory:

```sh
tmux-dir --name ~/github/example
```

List known directory-backed sessions:

```sh
tmux-dir --list
```

Send a command to a directory-backed session, then attach:

```sh
tmux-dir-send ~/github/example -- git status
```

## SSH

`tmux-dir-ssh` is an entrypoint for SSH clients that should land in the picker
or create a default session when none exist.

Example zsh login hook:

```sh
if [[ -o interactive && -n "${SSH_CONNECTION:-}" && -z "${TMUX:-}" ]]; then
  command -v tmux-dir-ssh >/dev/null 2>&1 && exec tmux-dir-ssh
fi
```

Set `TMUX_DIR_AUTO_ATTACH=0` before starting a shell to bypass auto-attach logic
in your shell config.

## Configuration

- `TMUX_DIR_TMUX_BIN`: tmux binary to run. Defaults to `tmux`.
- `TMUX_DIR_TMUX_ARGS`: extra args for tmux server selection.
- `TMUX_DIR_ATTACH_FLAGS`: passed as `tmux attach-session -f`.
- `TMUX_DIR_CREATE_IF_EMPTY=1`: create a session instead of failing when the SSH
  picker has no sessions.
- `TMUX_DIR_CLEAR_HISTORY_ON_CONNECT=1`: clear pane history before SSH attach.

Inside tmux, `tmux-dir --update-current` can be used from shell hooks to rename
or retag the current session as the working directory changes.

## Test

Run the isolated smoke test:

```sh
./tests/smoke.zsh
```
