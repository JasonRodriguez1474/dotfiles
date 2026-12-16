# DevSecOps workstation

[chezmoi](https://www.chezmoi.io/) manages the mise, Neovim and workmux configuration.
[mise](https://mise.jdx.dev/) installs the development tools. The only project
directory created is `~/src`. Clone repositories there manually.

## First setup

Start with Git. On Arch or CachyOS, install it with `sudo pacman -S --needed git`
on an up-to-date system. On macOS install the Xcode Command Line Tools with
`xcode-select --install` and [Homebrew](https://brew.sh/).

Run as your normal user, starting from a fresh checkout. If you already use
chezmoi, check `chezmoi source-path` before cloning.

```sh
git clone https://github.com/JasonRodriguez1474/dotfiles.git ~/.local/share/chezmoi
cd ~/.local/share/chezmoi
./scripts/prerequisites
chezmoi diff
./bootstrap
```

Review the diff before running bootstrap. Back up any existing
`~/.config/{mise,nvim,workmux}` and Neovim data you want to keep. Start with
a clean Neovim configuration to avoid mixing plugin sets. The prerequisite
script installs system packages via pacman or the included Brewfile.
Bootstrap runs chezmoi, mise, Rust component setup and headless editor
installation. The first pass downloads several GB and needs network access.
Rerun it to finish an interrupted installation.

No shell startup files or terminal settings are managed. Use `mise exec -- nvim`
or `mise exec -- tmux` without activation. To activate tools in the current
shell, choose one of these commands.

| Shell | Command |
| --- | --- |
| Fish | `mise activate fish \| source` |
| Bash | `eval "$(mise activate bash)"` |
| Zsh | `eval "$(mise activate zsh)"` |

Sign in locally with `gh auth login` and `codex login` as needed. Keep credentials
and agent state outside this repository.

## Daily workflow

Inside a Git checkout, start tmux with mise active. From inside tmux run
`workmux add feature-name`. This opens a new worktree with `nvim .` on the left
(70%) and keyboard focus on Codex on the right (30%). The status sidebar stays
off. [Workmux](https://workmux.dev/guide/configuration/) calls this side-by-side
split `horizontal`. Project configuration can override the defaults.

Use `workmux add another-feature --agent pi` to choose another agent.
On first use, workmux may ask about Nerd Font support and optional hooks.
Choose the font setting that matches your terminal. Hooks are optional and
bootstrap does not install them.

[LazyVim](https://www.lazyvim.org/) loads language extras for infrastructure,
containers, automation, Go, Python, Rust, TypeScript, Astro, Svelte, Markdown
and structured data. Mason also installs Bash, Fish, HTML, CSS, XML, Rego and
OpenTofu servers. ShellCheck and shfmt come from mise.

- A project with an `.opentofu-version` file uses OpenTofu for `.tf` and
  `.tfvars`. Files ending in `.tofu` or `.tofuvars` use OpenTofu directly.
  Other Terraform files use Terraform. The formatter follows the same choice.
- YAML under `k8s/` and `kubernetes/` gets Kubernetes schemas. SchemaStore covers
  GitHub Actions workflows, where actionlint also runs.
- Use `:checkhealth vim.lsp` in a file to inspect clients, `:Mason` to manage
  editor tools, and `:MasonLog` or `:TSLog` to diagnose failed installs.

## Verify and update

From the checkout, verify the managed files and run the smoke tests.

```sh
chezmoi verify
mise exec -- ./tests/check
```

The tests open disposable sample files and verify LSP attachment. They use
a separate tmux socket and a stand-in for Codex to check pane sizes and focus
without sending a prompt. The macOS workflow repeats bootstrap in a temporary home.

To take updates on the main branch, run `git pull --ff-only`, inspect
`chezmoi diff` and rerun `./bootstrap`. Use `mise upgrade` to advance tool versions
deliberately. Use `:Lazy restore` to restore installed plugins to the lockfile.
For an intentional plugin update, run `:Lazy update`, test the result and
capture the new lock with `chezmoi re-add ~/.config/nvim/lazy-lock.json`.
Review changes before committing. Keep local history, tokens and downloaded
tools out of Git.

## Rollback

Before an update, record the current commit with `git rev-parse HEAD`. To roll
back, switch the source checkout to that commit using `git switch --detach <commit>`,
review `chezmoi diff` and run `chezmoi apply`. For files first introduced by the
update, move them aside and restore your backups. Restore the previous Neovim
data if applicable. Applying older source files leaves installed tools and
unmanaged repositories in place. Switch back with `git switch main`.
