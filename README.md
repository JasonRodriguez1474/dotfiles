# Dotfiles

Personal configuration managed with [chezmoi](https://www.chezmoi.io/).

## Mappings

- `private_dot_config/mise/config.toml` → `~/.config/mise/config.toml`

## Logic
- [mise](https://mise.jdx.dev/) manages toolchains and developer utilities.
- For system prerequisites and system libraries, I still prefer Ansible and native package managers for Linux, and Brewfiles for macOS.

## Setup

Install chezmoi and mise, then apply this source directory and install the configured tools:

```sh
chezmoi apply --source "$PWD"
mise install
```

