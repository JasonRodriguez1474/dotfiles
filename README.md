# DevSecOps dotfiles

[chezmoi](https://www.chezmoi.io/) manages developer settings under `~/.config`.
[mise](https://mise.jdx.dev/) installs the tools, [LazyVim](https://www.lazyvim.org/)
configures Neovim, and [workmux](https://workmux.dev/) opens a workspace per branch.

## Setup

Install Git, chezmoi and mise with your package manager. LazyVim also needs
a C compiler, make, curl, tar and unzip. On Arch or CachyOS, install
`base-devel` for the build tools. On macOS, install Xcode Command Line Tools
and optionally use the included Brewfile for chezmoi and mise.

From the root of this checkout, review any existing settings with
`chezmoi diff --source "$PWD"`, then run

```sh
chezmoi apply --source "$PWD"
mise install
```

On a new machine without a checkout, [chezmoi init](https://www.chezmoi.io/quick-start/)
can clone and apply the repository in one step.

```sh
chezmoi init --apply JasonRodriguez1474
mise install
```

With the default checkout at `~/.local/share/chezmoi`, use `chezmoi update`
and `mise install` for later updates. Clone your projects manually under `~/src`.

## Use it

Run `mise exec -- nvim` or `mise exec -- tmux`. If mise is already active in
your shell, use `nvim` or `tmux` directly. In Fish you can activate it for the
current session with `mise activate fish | source`.

Open a project file in Neovim and let LazyVim finish installing plugins,
parsers and language servers. Check progress with `:Lazy` and `:Mason`.
If you see missing package warnings during setup, reopen Neovim once the
downloads finish.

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
If a download fails, retry it in `:Mason` or run `:TSUpdate` for parsers.
Check a project file with `:checkhealth vim.lsp`. To roll back, check out
the previous commit, run `chezmoi apply` and restore any backed-up files.
