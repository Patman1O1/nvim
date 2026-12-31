local M = {}

--- Mason packages for the configured language servers and formatters.
---@return string[]
local function packages()
  local result = {}
  local to_package = require("mason-lspconfig").get_mappings().lspconfig_to_package
  for _, server in ipairs(require("configs.lspconfig").mason_servers()) do
    table.insert(result, to_package[server])
  end
  -- Formatters mostly share their name with the package
  for _, formatter in ipairs(require("conform").list_all_formatters()) do
    table.insert(result, (formatter.name:gsub("_", "-")))
  end
  return result
end

function M.install_all()
  -- Loads Mason and shows the progress
  vim.cmd.Mason()

  local registry = require "mason-registry"
  registry.refresh(vim.schedule_wrap(function()
    for _, name in ipairs(packages()) do
      if not registry.has_package(name) then
        vim.notify("Mason has no package called " .. name, vim.log.levels.WARN)
      elseif not registry.is_installed(name) then
        registry.get_package(name):install()
      end
    end
  end))
end

return M
