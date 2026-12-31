local M = {}

--- Parsers wanted regardless of which language servers are configured.
local base = { "lua", "luadoc", "printf", "vim", "vimdoc" }

---@return string[]
function M.parsers()
  local parsers = vim.list_extend({}, base)
  for _, parser in ipairs(require("configs.lspconfig").ts_parsers()) do
    if not vim.list_contains(parsers, parser) then
      table.insert(parsers, parser)
    end
  end
  return parsers
end

--- Install missing parsers. nvim-treesitter compiles them with the tree-sitter CLI.
function M.install()
  if vim.fn.executable "tree-sitter" == 0 then
    vim.notify("Install the tree-sitter CLI, then run :TSInstallAll to get syntax parsers", vim.log.levels.WARN)
    return
  end
  return require("nvim-treesitter").install(M.parsers())
end

return M
