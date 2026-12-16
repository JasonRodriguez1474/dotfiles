-- Use a POSIX shell for plugins even when Neovim starts in Fish.
vim.opt.shell = "sh"
vim.g.lazyvim_ts_lsp = "vtsls"
vim.g.filetype_tf = "terraform" -- include new and comment-only .tf files

-- Reuse Terraform highlighting for OpenTofu files.
vim.filetype.add({
  extension = { tofu = "terraform", tofuvars = "terraform-vars" },
  filename = {
    ["compose.yml"] = "yaml.docker-compose",
    ["compose.yaml"] = "yaml.docker-compose",
    ["docker-compose.yml"] = "yaml.docker-compose",
    ["docker-compose.yaml"] = "yaml.docker-compose",
  },
})
