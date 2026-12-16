# DevSecOps dotfiles

[chezmoi](https://www.chezmoi.io/) manages developer settings under `~/.config`.
[mise](https://mise.jdx.dev/) installs the tools, [LazyVim](https://www.lazyvim.org/)
configures Neovim, and [workmux](https://workmux.dev/) opens a workspace per branch.

## New machine

Start with Git on Arch or CachyOS. On macOS, install Xcode Command Line Tools
and [Homebrew](https://brew.sh/). Back up existing mise, Neovim and workmux
settings before applying.

```sh
git clone https://github.com/JasonRodriguez1474/dotfiles.git ~/.local/share/chezmoi
cd ~/.local/share/chezmoi
./bootstrap --system
```

`--system` installs prerequisites with pacman or the Brewfile. For later updates,
run `git pull --ff-only`, review `chezmoi diff` and run `./bootstrap` again.
Clone your repos manually under `~/src`. Existing shell startup files stay untouched.

## Use it

Run `mise exec -- nvim` or `mise exec -- tmux`. If mise is already active in
your shell, use `nvim` or `tmux` directly. In Fish you can activate it for the
current session with `mise activate fish | source`.

Sign in locally with `gh auth login` and `codex login`. Inside tmux in a Git
checkout, run `workmux add my-feature`. Neovim opens on the left (70%) and
Codex gets focus on the right (30%). Use `--agent pi` to switch agents.
Workmux uses Nerd Font icons. Set `nerdfont: false` for plain terminals.

In Fish, `wm` is an alias for `workmux`. Both `wm open <Tab>` and
`workmux open <Tab>` suggest worktree names in the current repository.
Open a new Fish session after setup. Completions come from workmux itself.

For Zsh on macOS, after `compinit` and mise activation, use these optional lines.

```zsh
alias wm=workmux
eval "$(workmux completions zsh)"
compdef _workmux wm
```

## Customize

- Edit `private_dot_config/mise/config.toml` for command-line tools.
- Edit `private_dot_config/nvim/init.lua` for language extras and
  `lua/plugins/tools.lua` for additional servers, schemas and formatters.
  OpenTofu handles `.tofu`, `.tofuvars` and projects with `.opentofu-version`.
  Other `.tf` and `.tfvars` files use Terraform.
- Edit `private_dot_config/workmux/config.yaml` for the agent and split.

Use `:Lazy update` to update plugins. Each machine keeps its own lockfile.
If a download fails, rerun bootstrap or open `:Mason` and `:TSUpdate`.
Check a project file with `:checkhealth vim.lsp`. To roll back, check out
the previous commit, run `chezmoi apply` and restore any backed-up files.
