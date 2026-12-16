local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
  local out = vim.fn.system({
    "git", "clone", "--filter=blob:none", "--branch=stable",
    "https://github.com/folke/lazy.nvim.git", lazypath,
  })
  if vim.v.shell_error ~= 0 then
    error("Could not install lazy.nvim: " .. out)
  end
end
vim.opt.rtp:prepend(lazypath)

local spec = { { "LazyVim/LazyVim", import = "lazyvim.plugins" } }
for _, lang in ipairs({
  "ansible", "docker", "go", "helm", "json", "markdown", "python", "rust",
  "terraform", "toml", "typescript", "astro", "svelte", "yaml",
}) do
  table.insert(spec, { import = "lazyvim.plugins.extras.lang." .. lang })
end
table.insert(spec, { import = "plugins" })
require("lazy").setup({
  spec = spec,
  defaults = { lazy = false, version = false },
  checker = { enabled = false },
  rocks = { enabled = false }, -- No plugins in the lockfile need LuaRocks.
  concurrency = 6,
})
