-- Run in headless Neovim before opening a buffer. Reuse the merged LazyVim
-- lists, taking ownership of installation so exiting won't cancel async jobs.
local function install()
  local mason = LazyVim.opts("mason.nvim")
  local treesitter = LazyVim.opts("nvim-treesitter")
  local packages, languages = mason.ensure_installed, treesitter.ensure_installed
  mason.ensure_installed, treesitter.ensure_installed = {}, {}
  require("lazy").load({ plugins = { "mason.nvim", "nvim-treesitter" } })
  local ts = require("nvim-treesitter").install(languages, { summary = true, max_jobs = 4 })

  local registry = require("mason-registry")
  registry.refresh()
  local mapping = require("mason-lspconfig.mappings").get_mason_map().lspconfig_to_package
  for name, opts in pairs(LazyVim.opts("nvim-lspconfig").servers) do
    if name ~= "*" and opts.enabled ~= false and opts.mason ~= false then
      packages[#packages + 1] = assert(mapping[name], "No Mason package for " .. name)
    end
  end
  -- Lazy's first-install build hooks can already be installing some of
  -- these packages. Join those jobs instead of starting a second installer.
  local jobs = {}
  for _, name in ipairs(packages) do
    local pkg = registry.get_package(name)
    if not pkg:is_installed() then
      table.insert(jobs, pkg)
      if not pkg:is_installing() then
        print("Installing " .. name)
        pkg:install()
      end
    end
  end
  assert(vim.wait(900000, function()
    for _, pkg in ipairs(jobs) do
      if pkg:is_installing() then
        return false
      end
    end
    return true
  end, 200), "Mason timed out. See :MasonLog")
  assert(ts:wait(600000), "Tree-sitter installation failed. See :TSLog")
  for _, name in ipairs(packages) do
    assert(registry.is_installed(name), "Missing Mason package: " .. name .. " (see :MasonLog)")
  end
  print(("Ready: %d Mason packages, %d parser requests"):format(#packages, #languages))
end

local ok, err = xpcall(install, debug.traceback)
if not ok then
  print(err)
  vim.cmd("cquit 1")
end
