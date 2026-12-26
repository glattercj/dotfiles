# dotfiles

One consistent terminal setup on macOS and Linux, installed with one command.

```bash
curl -fsSL https://raw.githubusercontent.com/glattercj/dotfiles/main/install.sh | bash
```

The install never asks questions and is safe to run again. Anything it would
replace is first copied to `~/.dotfiles-backup/<date>/`.

## What you get

| Area | Setup |
| --- | --- |
| Shell | Plain zsh with no framework: autosuggestions, syntax highlighting, fzf tab completion and cached startup. bash gets the same look as a fallback. |
| Prompt | Two lines, no extra dependencies. Path and git state on top, `❯` below (red after a failure). Host name only over SSH, as root or in a container. Old prompts collapse to one line. |
| Tools | fzf, zoxide (`z`), eza, bat, ripgrep, fd, delta, gh, jq. Each is optional: the config adapts to what is installed. |
| Git | Aliases, delta diffs, sensible modern defaults. Identity stays in `~/.gitconfig.local`. |
| tmux | `C-a` prefix, vi keys, `-` and `\|` splits, session save and restore, open paths and links from copy mode. |
| vim | Native packages (fugitive, surround, commentary, gitgutter, NERDTree, fzf, Markdown), EditorConfig on. |
| Terminal | [Ghostty](https://ghostty.org) with JetBrains Mono, on machines with a screen. On macOS, iTerm2 also gets a matching "Dotfiles" profile. |
| Colours | Monokai on a near-black background everywhere: prompt, terminal, tmux, vim, fzf, bat and git diffs. |

Supported: macOS (Homebrew) and Linux with apt, dnf or pacman. On a machine
where you have no root access, packages are skipped and everything else still
works.

## Everyday use

```text
dot apply      apply the dotfiles to this machine (safe to repeat)
dot update     pull the latest version, refresh plugins, then apply
dot diff       show what apply would change, without changing anything
dot edit FILE  edit a managed file, then apply it
dot doctor     check this machine's setup
dot macos      apply the optional macOS system preferences
dot cd         open a shell in the dotfiles repository
```

To change something everywhere: `dot edit ~/.zshrc`, then commit and push
from `dot cd`. Other machines pick it up with `dot update`.

## This machine only

These files are never committed and never overwritten:

| File | For |
| --- | --- |
| `~/.zshrc.local` | environment variables, tokens, work-specific aliases |
| `~/.gitconfig.local` | your git name and email |
| `~/.bashrc.local`, `~/.vimrc.local`, `~/.tmux.conf.local` | per-tool additions |

No secrets live in this repository. Each machine creates its own SSH key
(`~/.ssh/id_ed25519`, no passphrase) if it has none; add it to GitHub with
`gh ssh-key add ~/.ssh/id_ed25519.pub`.

## Prompt reference

```text
~/Projects/dotfiles  main !? ⇡1  12s
❯
```

| Mark | Meaning |
| --- | --- |
| `+` | staged changes |
| `!` | unstaged changes |
| `?` | untracked files |
| `$` | stashed changes |
| `⇡n` `⇣n` | commits ahead of / behind the remote |
| `12s` | how long the last command took, when over 5 seconds |

Set `DOT_PROMPT_GIT=0` in `~/.zshrc.local` to skip git status in very large
repositories.

## How it is put together

The repository is a [chezmoi](https://chezmoi.io) source tree. chezmoi copies
files into place, so nothing in your home folder is a symlink into this
checkout.

```text
install.sh                       one-line bootstrap: installs chezmoi, then applies
home/                            everything that lands in ~
  dot_zshrc, dot_config/zsh/     shell: env, prompt, aliases, functions, tools
  dot_gitconfig, dot_tmux.conf, dot_vimrc, dot_config/ghostty/
  dot_local/bin/executable_dot   the `dot` command
  .chezmoidata/packages.yaml     package lists per platform
  .chezmoiexternal.toml          zsh, tmux and vim plugins fetched at install
  .chezmoiscripts/               package install and finishing steps
scripts/macos-defaults.sh        optional macOS preferences (`dot macos`)
tests/linux.sh                   installs twice in a container and checks the result
```

To add a package, edit `home/.chezmoidata/packages.yaml` and run `dot apply`.

## Testing

```bash
tests/linux.sh ubuntu:24.04 root
```

```bash
tests/linux.sh ubuntu:24.04 user
```

The first installs everything as root; the second installs as an ordinary user
with no sudo. Both run the installer twice and fail if the second run changes
anything.

## Credits

The original structure and terminal style came from
[Cătălin Mariș's dotfiles](https://github.com/alrra/dotfiles).
