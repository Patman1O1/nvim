-- Puts a colour swatch in front of colours: #rrggbb in any file, plus whatever else the language
-- server reports (named colours, rgb(), variables).

local icons = require "ui.icons"

local M = {}
local api = vim.api
local hex_ns = api.nvim_create_namespace "ui_colorify_hex"
local lsp_ns = api.nvim_create_namespace "ui_colorify_lsp"

local METHOD = "textDocument/documentColor"
local HEX = "#%x%x%x%x%x%x"

---@param buf integer
---@param ns integer
---@param row integer
---@param col integer
---@param hex string
local function add_swatch(buf, ns, row, col, hex)
	local group = "Colorify_" .. hex:sub(2):lower()
	api.nvim_set_hl(0, group, { fg = hex, default = true })
	api.nvim_buf_set_extmark(buf, ns, row, col, {
		virt_text = { { icons.swatch .. " ", group } },
		virt_text_pos = "inline",
	})
end

--- Mark every #rrggbb in the visible part of the current window.
local function refresh_hex()
	local buf = api.nvim_get_current_buf()
	if not vim.bo[buf].buflisted then
		return
	end
	api.nvim_buf_clear_namespace(buf, hex_ns, 0, -1)
	local first = vim.fn.line "w0" - 1
	for i, line in ipairs(api.nvim_buf_get_lines(buf, first, vim.fn.line "w$" + 1, false)) do
		for col, hex in line:gmatch("()(" .. HEX .. ")") do
			add_swatch(buf, hex_ns, first + i - 1, col - 1, hex)
		end
	end
end

--- Ask the language server for the remaining colours of the current buffer.
local function refresh_lsp()
	local buf = api.nvim_get_current_buf()
	local client = vim.lsp.get_clients({ bufnr = buf, method = METHOD })[1]
	if not client or not vim.bo[buf].buflisted then
		return
	end

	local tick = vim.b[buf].changedtick
	local params = { textDocument = vim.lsp.util.make_text_document_params(buf) }
	client:request(METHOD, params, function(err, result)
		-- An edit since then has already sent a newer request
		if err or not api.nvim_buf_is_loaded(buf) or vim.b[buf].changedtick ~= tick then
			return
		end
		api.nvim_buf_clear_namespace(buf, lsp_ns, 0, -1)
		for _, item in ipairs(result or {}) do
			local start = item.range.start
			local line = api.nvim_buf_get_lines(buf, start.line, start.line + 1, false)[1] or ""
			local col = vim.str_byteindex(line, client.offset_encoding, start.character, false)
			if not line:find("^" .. HEX, col + 1) then
				local rgb = vim.tbl_map(function(channel)
					return math.floor(channel * 255 + 0.5)
				end, { item.color.red, item.color.green, item.color.blue })
				add_swatch(buf, lsp_ns, start.line, col, ("#%02x%02x%02x"):format(unpack(rgb)))
			end
		end
	end, buf)
end

function M.setup()
	-- Neovim's own version would show the same colours twice
	if vim.lsp.document_color then
		vim.lsp.document_color.enable(false)
	end

	local group = api.nvim_create_augroup("UiColorify", {})
	local edits = { "BufEnter", "LspAttach", "TextChanged", "TextChangedI", "TextChangedP" }
	api.nvim_create_autocmd(vim.list_extend({ "VimResized", "WinScrolled" }, edits), {
		group = group,
		callback = refresh_hex,
	})
	api.nvim_create_autocmd(edits, { group = group, callback = refresh_lsp })
end

return M
