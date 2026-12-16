-- Warm up LazyVim on first use. Interactive Neovim retries missing tools.
require("lazy").load({ plugins = { "mason.nvim", "nvim-treesitter" } })
local registry = require("mason-registry")
registry.refresh()

-- Resolve the servers selected by the language extras to Mason package names.
local tools = vim.deepcopy(LazyVim.opts("mason.nvim").ensure_installed)
local names = require("mason-lspconfig.mappings").get_mason_map().lspconfig_to_package
for server, opts in pairs(LazyVim.opts("nvim-lspconfig").servers) do
  if names[server] and opts.enabled ~= false and opts.mason ~= false then
    table.insert(tools, names[server])
  end
end

local jobs = {}
for _, name in ipairs(tools) do
  local pkg = registry.get_package(name)
  if not pkg:is_installed() then
    if not pkg:is_installing() then pkg:install() end
    table.insert(jobs, pkg)
  end
end

-- LazyVim already started parser installation. Let both queues finish.
local parsers = LazyVim.opts("nvim-treesitter").ensure_installed
local done = vim.wait(180000, function()
  local installed = LazyVim.treesitter.get_installed()
  return vim.iter(parsers):all(function(lang) return installed[lang] end)
    and vim.iter(jobs):all(function(pkg) return not pkg:is_installing() end)
end, 250)
if not done then print("Run :Mason and :TSUpdate in Neovim to finish setup.") end
