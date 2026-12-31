-- Full-window, read-only views (cheatsheet, dashboard) that redraw themselves on resize.

local M = {}
local api = vim.api
local ns = api.nvim_create_namespace "ui_scratch"

--- A line is a list of { text, highlight? } chunks.
---@alias ui.Line [string, string?][]

---@param buf integer
---@param lines ui.Line[]
local function draw(buf, lines)
	local text, marks = {}, {}
	for row, chunks in ipairs(lines) do
		local line = ""
		for _, chunk in ipairs(chunks) do
			if chunk[2] then
				table.insert(marks, { row - 1, #line, #line + #chunk[1], chunk[2] })
			end
			line = line .. chunk[1]
		end
		text[row] = line
	end

	vim.bo[buf].modifiable = true
	api.nvim_buf_set_lines(buf, 0, -1, false, text)
	vim.bo[buf].modifiable = false

	api.nvim_buf_clear_namespace(buf, ns, 0, -1)
	for _, mark in ipairs(marks) do
		api.nvim_buf_set_extmark(buf, ns, mark[1], mark[2], { end_col = mark[3], hl_group = mark[4] })
	end
end

--- Open the view called `filetype`, or close it if it is already visible.
---@param filetype string
---@param build fun(width: integer, height: integer): ui.Line[]
---@return integer? buf the new buffer, nil when the view was closed
function M.toggle(filetype, build)
	for _, win in ipairs(api.nvim_tabpage_list_wins(0)) do
		local buf = api.nvim_win_get_buf(win)
		if vim.bo[buf].filetype == filetype then
			require("ui.buffers").close(buf)
			return
		end
	end

	-- Don't take over the file tree or another side window
	if not vim.bo.buflisted then
		for _, win in ipairs(api.nvim_tabpage_list_wins(0)) do
			if vim.bo[api.nvim_win_get_buf(win)].buflisted then
				api.nvim_set_current_win(win)
				break
			end
		end
	end

	local buf = api.nvim_create_buf(false, true)
	vim.bo[buf].bufhidden = "wipe"
	api.nvim_win_set_buf(0, buf)

	local options = vim.wo[0][0]
	options.number = false
	options.relativenumber = false
	options.list = false
	options.wrap = false
	options.cursorline = false
	options.colorcolumn = ""
	options.foldcolumn = "0"

	local function redraw()
		local win = vim.fn.bufwinid(buf)
		if win ~= -1 then
			local width = api.nvim_win_get_width(win) - vim.fn.getwininfo(win)[1].textoff
			draw(buf, build(width, api.nvim_win_get_height(win)))
		end
	end

	vim.bo[buf].filetype = filetype
	redraw()

	api.nvim_create_autocmd({ "WinResized", "VimResized" }, {
		group = api.nvim_create_augroup("UiScratch_" .. filetype, {}),
		callback = function()
			if not api.nvim_buf_is_valid(buf) then
				return true
			end
			redraw()
		end,
	})
	return buf
end

return M
