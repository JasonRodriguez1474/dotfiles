-- Both servers speak Terraform. Find the project marker independently of
-- nested module directories and only start the matching client.
local function uses_tofu(buf)
  local name = vim.api.nvim_buf_get_name(buf)
  local root = vim.fs.root(buf, { ".opentofu-version", ".git" })
  return name:match("%.tofu$") ~= nil or name:match("%.tofuvars$") ~= nil
    or (root ~= nil and vim.uv.fs_stat(root .. "/.opentofu-version") ~= nil)
end

local function root_for(tofu)
  return function(buf, on_dir)
    if uses_tofu(buf) == tofu then
      on_dir(vim.fs.root(buf, { ".terraform", ".git", ".opentofu-version" })
        or vim.fs.dirname(vim.api.nvim_buf_get_name(buf)))
    end
  end
end

local function formatter(buf)
  return { uses_tofu(buf) and "tofu_fmt" or "terraform_fmt" }
end

return {
  {
    "mason-org/mason.nvim",
    opts = function(_, opts)
      -- mise already provides shfmt; rustaceanvim needs an external server.
      opts.ensure_installed = vim.tbl_filter(function(tool)
        return tool ~= "shfmt"
      end, opts.ensure_installed)
      vim.list_extend(opts.ensure_installed, { "actionlint", "rust-analyzer" })
    end,
  },
  { "nvim-treesitter/nvim-treesitter", opts = { ensure_installed = { "fish" } } },
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        terraformls = { root_dir = root_for(false) },
        tofu_ls = { root_dir = root_for(true) },
        ansiblels = {
          settings = {
            ansible = {
              ansible = { path = vim.fn.stdpath("data") .. "/mason/packages/ansible-lint/venv/bin/ansible" },
            },
          },
        },
        bashls = {},
        fish_lsp = {},
        html = {},
        cssls = {},
        lemminx = {},
        regal = {},
        yamlls = {
          settings = {
            yaml = {
              -- The YAML extra merges these with SchemaStore (including Actions).
              schemas = {
                kubernetes = { "**/k8s/**/*.yaml", "**/k8s/**/*.yml", "**/kubernetes/**/*.yaml", "**/kubernetes/**/*.yml" },
              },
            },
          },
        },
      },
    },
  },
  {
    "stevearc/conform.nvim",
    opts = {
      formatters_by_ft = { terraform = formatter, ["terraform-vars"] = formatter },
    },
  },
  {
    "mfussenegger/nvim-lint",
    opts = function(_, opts)
      opts.linters_by_ft.terraform = {} -- Mason enables the TFLint language server.
      opts.linters_by_ft.yaml = { "actionlint" }
      opts.linters.actionlint = {
        condition = function(ctx)
          return ctx.filename:match("/%.github/workflows/[^/]+%.ya?ml$") ~= nil
        end,
      }
    end,
  },
}
