-- Puts a colour swatch in front of colours: #rrggbb anywhere, plus whatever the language server
-- reports (named colours, rgb(), variables) through Neovim's own document colour support.

local icons = require "ui.icons"

local M = {}
local api = vim.api
local ns = api.nvim_create_namespace "ui_colorify"
local SWATCH = icons.swatch .. " "

---@param hex string
local function group(hex)
	local name = "Colorify_" .. hex:sub(2):lower()
	api.nvim_set_hl(0, name, { fg = hex, default = true })
	return name
end

---@param buf integer
local function covered_by_lsp(buf)
	return vim.lsp.document_color and #vim.lsp.get_clients { bufnr = buf, method = "textDocument/documentColor" } > 0
end

--- Redraw the swatches for the visible part of a window.
---@param win integer
local function refresh(win)
	local buf = api.nvim_win_get_buf(win)
	if not vim.bo[buf].buflisted then
		return
	end

	local first, last = vim.fn.line("w0", win) - 1, vim.fn.line("w$", win) + 1
	api.nvim_buf_clear_namespace(buf, ns, 0, -1)
	if covered_by_lsp(buf) then
		return
	end

	for i, line in ipairs(api.nvim_buf_get_lines(buf, first, last, false)) do
		for col, hex in line:gmatch "()(#%x%x%x%x%x%x)" do
			api.nvim_buf_set_extmark(buf, ns, first + i - 1, col - 1, {
				virt_text = { { SWATCH, group(hex) } },
				virt_text_pos = "inline",
			})
		end
	end
end

function M.setup()
	if vim.lsp.document_color then
		vim.lsp.document_color.enable(true, nil, { style = SWATCH })
	end

	api.nvim_create_autocmd({
		"BufEnter",
		"LspAttach",
		"TextChanged",
		"TextChangedI",
		"TextChangedP",
		"VimResized",
		"WinScrolled",
	}, {
		group = api.nvim_create_augroup("UiColorify", {}),
		callback = function()
			refresh(api.nvim_get_current_win())
		end,
	})
end

return M
