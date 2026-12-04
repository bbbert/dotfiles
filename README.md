# dotfiles

Personal dotfiles, powered by [chezmoi](https://github.com/twpayne/chezmoi).

## Components

- Bash and zsh configuration
  - Shared environment, aliases, and colours in `~/.config/shell`
  - [gitstatus](https://github.com/romkatv/gitstatus) support in both prompts
  - Python venv and git status indicators
  - Lazy pyenv and nvm initialization with `.python-version` / `.nvmrc`
    autodetection
  - zsh completion, autosuggestions, and syntax highlighting
  - [grc](https://github.com/garabik/grc)-coloured aliases for common commands
    when grc is installed
  - Base16-generated `LS_COLORS`, with the Solarized-dark table as a fallback
    and GNU/Homebrew/BSD `ls` detection
- Git configuration and aliases
  - `git-clean` prunes branches with deleted upstreams and offers to remove
    un-checked-out local branches that no longer exist on `origin`
- SSH configuration
- `tmux` configuration
- [tinty](https://github.com/tinted-theming/tinty)-managed themes across kitty,
  foot, tmux, bash, zsh, Vim, and Neovim
- Portable sops helpers for named secret environments
  - `sops-env` edits, decrypts, and runs commands with per-project env files
  - Age identities are read from the platform key store
- Minimal `.vimrc` for convenience
  - Auto-installs plugins on first load
  - Bidirectional pane navigation with `tmux` using backtick + `hjkl`

## Shell layout

`~/.bashrc` and `~/.zshrc` are thin orchestrators. Shell-neutral code lives in
`~/.config/shell`, and shell-specific code lives in its `bash/` and `zsh/`
subdirectories. `~/.zshenv` holds only environment needed by every zsh process.

Machine-local additions are intentionally **not** managed by chezmoi. Put
shared settings in `~/.shellrc.local[.after]` and shell-specific settings in
`~/.bashrc.local[.after]` or `~/.zshrc.local[.after]`; the `.after` variants run
late so they can override the managed configuration. Copy the samples in
`~/.config/shell/samples` to get started.

## Colours and themes

Themes are managed by [tinty](https://github.com/tinted-theming/tinty) and apply
to kitty, foot, tmux, bash, zsh, Vim, and Neovim. Base16, Base24, and Tinted8
schemes are supported; Vim supports Base16 and Base24 only. Switch with
`~/bin/theme`.

## Secrets (sops)

`~/bin/sops-env` manages named sops-encrypted environment files. Each name maps
to one file in the secret directory, and recipients are recorded in the file's
sops metadata and in `$SOPS_ENV_DIR/.sops.yaml`. sops reads the key from the
platform key store at decryption time. `~/bin/sops-age-keychain` asks
`~/bin/sops-key` for it, which uses Secret Service (`secret-tool`) on Linux and
1Password (`op`) on macOS. The prerequisites are `sops`, `age`, and the
platform key-store client.

The default secret directory is `~/.secrets/env`. Put a `.sops.yaml` there with
the recipient list:

```yaml
creation_rules:
  - path_regex: .*\.env$
    age: age1...
```

The secret directory and its `.sops.yaml` are machine-local and ignored by
chezmoi.

Commands:

| Command                                       | Purpose                                                |
| --------------------------------------------- | ------------------------------------------------------ |
| `sops-env edit example`                       | Create or edit `example.env`                           |
| `sops-env cat example`                        | Decrypt to stdout                                      |
| `sops-env run example tofu plan`              | Run a command with the secrets in its environment      |
| `sops-env run example 'tofu plan'`            | Run a shell string with the secrets in its environment |
| `sops-env ls`                                 | List environment names                                 |
| `sops-key import ~/.config/sops/age/keys.txt` | Import identities into the platform key store          |
| `sops-key ls`                                 | List stored recipients                                 |
| `sops-key test <recipient>`                   | Verify a key lookup                                    |

Settings are environment variables. Export them from a machine-local shell
file such as `~/.shellrc.local`, or from the service environment for
non-interactive processes. The samples in `~/.config/shell/samples` show the
shell form.

| Variable            | Default          | Purpose                              |
| ------------------- | ---------------- | ------------------------------------ |
| `SOPS_ENV_DIR`      | `~/.secrets/env` | Base directory for environment files |
| `SOPS_KEY_BACKEND`  | by OS            | `secret-tool` or `op`                |
| `SOPS_KEY_OP_VAULT` | `Private`        | 1Password vault                      |
| `SOPS_KEY_OP_FIELD` | `password`       | 1Password field                      |

`~/.config/shell/env.sh` exports `SOPS_AGE_KEY_CMD` for shell sessions when
`~/bin/sops-age-keychain` exists. Set a different value in a machine-local
shell file to use another helper. For non-shell processes, set the same
variable through the platform environment mechanism (for example
`~/.config/environment.d` on Linux).

Enrollment is explicit. Run `sops-key import <identity-file>` on each machine
before decrypting an environment. `sops-env` does not import keys.

## Installation

Add the machine's SSH key to the deploy keys for this repo or to GitHub, then
run:

```bash
sh -c "$(curl -fsLS git.io/chezmoi)" -- init --ssh --apply bbbert
```

That should prompt for the GitHub name and email, and then run the default
installation. To customize the `chezmoi` config before applying, run without
`--apply` and then apply after.

```bash
sh -c "$(curl -fsLS git.io/chezmoi)" -- init --ssh bbbert
vim ~/.config/chezmoi/chezmoi.toml
chezmoi apply
```
