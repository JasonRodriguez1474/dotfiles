-- Use OpenTofu for its own file extensions and projects with a version marker.
local function uses_tofu(buf)
  local file = vim.api.nvim_buf_get_name(buf)
  if file:match("%.tofu$") or file:match("%.tofuvars$") then return true end
  local root = vim.fs.root(buf, { ".opentofu-version", ".git" })
  return root ~= nil and vim.uv.fs_stat(root .. "/.opentofu-version") ~= nil
end

-- Only the selected language server gets a workspace.
local function project_root(tofu)
  return function(buf, start)
    if uses_tofu(buf) == tofu then
      start(vim.fs.root(buf, { ".terraform", ".git", ".opentofu-version" })
        or vim.fs.dirname(vim.api.nvim_buf_get_name(buf)))
    end
  end
end

local function formatter(buf)
  return { uses_tofu(buf) and "tofu_fmt" or "terraform_fmt" }
end

-- Most servers come from LazyVim extras in init.lua.
local servers = {
  bashls = {},
  fish_lsp = {},
  html = {},
  cssls = {},
  lemminx = {},
  regal = {},
  terraformls = { root_dir = project_root(false) },
  tofu_ls = { root_dir = project_root(true) },
}

-- Mason installs Ansible alongside ansible-lint.
local ansible = vim.fn.stdpath("data") .. "/mason/packages/ansible-lint/venv/bin/ansible"
servers.ansiblels = { settings = { ansible = { ansible = { path = ansible } } } }

-- The YAML extra also supplies GitHub Actions schemas through SchemaStore.
local manifests = { "**/k8s/**/*.yaml", "**/k8s/**/*.yml", "**/kubernetes/**/*.yaml", "**/kubernetes/**/*.yml" }
servers.yamlls = { settings = { yaml = { schemas = { kubernetes = manifests } } } }

return {
  { "neovim/nvim-lspconfig", opts = { servers = servers } },
  { "nvim-treesitter/nvim-treesitter", opts = { ensure_installed = { "fish" } } },
  {
    "mason-org/mason.nvim",
    opts = function(_, opts)
      -- mise already provides shfmt.
      opts.ensure_installed = vim.tbl_filter(function(tool) return tool ~= "shfmt" end, opts.ensure_installed)
      vim.list_extend(opts.ensure_installed, { "actionlint", "rust-analyzer" })
    end,
  },
  {
    "stevearc/conform.nvim",
    opts = { formatters_by_ft = { terraform = formatter, ["terraform-vars"] = formatter } },
  },
  {
    "mfussenegger/nvim-lint",
    opts = function(_, opts)
      opts.linters_by_ft.terraform = {} -- The TFLint language server handles this.
      opts.linters_by_ft.yaml = { "actionlint" }
      opts.linters.actionlint = {
        condition = function(ctx)
          return ctx.filename:match("/%.github/workflows/[^/]+%.ya?ml$") ~= nil
        end,
      }
    end,
  },
}
