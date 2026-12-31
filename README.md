This repositry has xtetsuji's dotfiles.

You can use at ordinary 

- Linux (especially Debian GNU/Linux & Ubuntu)
- macOS (Darwin)

environment maybe.

Now, I am using this dotfiles on my MacBook Air environment (Mountain Lion -> Mavericks),
and some version's Debian GNU/Linux environment.

## Features

### Adaptive shell

In interactive zsh, run `shell-min` to replace it with a minimal mksh.
Run `shell-normal` in mksh to start the shell named by `SHELL` as a login
shell (or zsh if `SHELL` is unset). This is normally the login shell, which
may differ from the zsh that ran `shell-min`. Both commands refuse
to switch while the shell has jobs. The current directory and exported
environment are carried over, but shell functions and non-exported variables
are not. mksh uses its own `~/.mksh_history` file. Install `mksh` first.
In either shell, press Ctrl-X then Enter to insert the command for switching
shells; press Enter again to run it.

### cdwt - Change Directory to git WorkTree

Interactive git worktree directory selector command.

```bash
cdwt
# select git worktree directories interactively
pwd
# change directory!
```

- Uses `fzf` for interactive selection if available
- Falls back to numbered selection if `fzf` is not installed
- Works in both bash and zsh environments

Those files license are **MIT License** without mentioned in it.

OGATA Tetsuji at 2013/03/19
OGATA Tetsuji at 2014/05/15
