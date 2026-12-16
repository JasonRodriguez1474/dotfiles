-- Runs in a scratch project created by tests/check. No user repositories needed.
local function check()
  local function write(name, contents)
    vim.fn.mkdir(vim.fs.dirname(name), "p")
    vim.fn.writefile(vim.split(contents or "", "\n"), name)
  end
  write("tofu/.opentofu-version", "1.10.0")
  write("chart/Chart.yaml", "apiVersion: v2\nname: example\nversion: 1.0.0")
  write("ansible.cfg")
  write("go.mod", "module example.com/test")
  write("pyproject.toml", "[project]\nname='example'\nversion='0.0.1'")
  write("Cargo.toml", '[package]\nname="example"\nversion="0.1.0"\nedition="2021"')
  write("tsconfig.json", "{}")
  write("package.json", '{"name":"example","private":true}')
  local failed = {}
  for _, test in ipairs({
    { "tofu/module/main.tf", "tofu_ls", "terraformls" },
    { "terraform/main.tf", "terraformls", "tofu_ls" },
    { "override.tofu", "tofu_ls", "terraformls" },
    { "policy.rego", "regal" },
    { "k8s/deploy.yaml", "yamlls" },
    { "chart/templates/deploy.yaml", "helm_ls" },
    { "playbook.yml", "ansiblels" },
    { "compose.yaml", "docker_compose_language_service" },
    { "Dockerfile", "dockerls" },
    { "example.sh", "bashls" },
    { "config.fish", "fish_lsp" },
    { "example.py", "pyright" },
    { "example.py", "ruff" },
    { "main.go", "gopls" },
    { "src/main.rs", "rust-analyzer" },
    { "example.ts", "vtsls" },
    { "example.astro", "astro" },
    { "example.svelte", "svelte" },
    { "example.html", "html" },
    { "example.css", "cssls" },
    { "example.json", "jsonls" },
    { "example.toml", "taplo" },
    { "example.xml", "lemminx" },
    { "README.md", "marksman" },
    { "example.lua", "lua_ls" },
  }) do
    local file, expected, excluded = unpack(test)
    if vim.fn.filereadable(file) == 0 then
      write(file)
    end
    vim.cmd.edit(file)
    local function attached(name)
      return #vim.lsp.get_clients({ bufnr = 0, name = name }) > 0
    end
    if vim.wait(15000, function() return attached(expected) end, 100)
      and not (excluded and attached(excluded)) then
      print("OK " .. file .. " " .. expected)
    else
      local clients = vim.tbl_map(function(c) return c.name end, vim.lsp.get_clients({ bufnr = 0 }))
      print("FAIL " .. file .. " " .. vim.bo.filetype .. " attached: " .. table.concat(clients, ","))
      table.insert(failed, expected)
    end
  end
  assert(#failed == 0, "Missing or conflicting clients: " .. table.concat(failed, ", "))
end

vim.defer_fn(function()
  local ok, err = xpcall(check, debug.traceback)
  if not ok then
    print(err)
    vim.cmd("cquit 1")
  end
  vim.cmd("qa!")
end, 200)
