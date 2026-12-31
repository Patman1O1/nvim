local buffers = require "ui.buffers"
local icons = require "ui.icons"

local M = {}
local api = vim.api

local CELL_WIDTH = 21
local tabs_collapsed = false

---@param hl string
---@param text string
local function paint(hl, text)
	return ("%%#Tb%s#%s"):format(hl, text)
end

--- Make `text` clickable. `handler` is a key of M.click; `id` is passed to it.
---@param handler string
---@param text string
---@param id? integer
local function button(handler, text, id)
	return ("%%%d@v:lua.require'ui.tabline'.click.%s@%s%%X"):format(id or 0, handler, text)
end

M.click = {
	goto_buf = function(buf)
		buffers.goto_buf(buf)
	end,
	close_buf = function(buf)
		buffers.close(buf)
	end,
	close_all = function()
		buffers.close_all()
	end,
	goto_tab = function(nr)
		vim.cmd.tabnext(nr)
	end,
	new_tab = function()
		vim.cmd.tabnew()
	end,
	collapse_tabs = function()
		tabs_collapsed = not tabs_collapsed
		vim.cmd.redrawtabline()
	end,
	toggle_theme = function()
		require("theme").toggle()
	end,
}

--- Highlight group with the icon's foreground on the cell's background.
---@param icon_hl string
---@param cell_hl string
local function icon_group(icon_hl, cell_hl)
	local name = icon_hl .. cell_hl
	api.nvim_set_hl(0, name, {
		fg = api.nvim_get_hl(0, { name = icon_hl, link = false }).fg,
		bg = api.nvim_get_hl(0, { name = "Tb" .. cell_hl, link = false }).bg,
	})
	return "%#" .. name .. "#"
end

---@param buf integer
---@param bufs integer[]
local function display_name(buf, bufs)
	local path = api.nvim_buf_get_name(buf)
	local name = vim.fs.basename(path)
	if name == "" then
		return " No Name "
	end
	for _, other in ipairs(bufs) do
		if other ~= buf and vim.fs.basename(api.nvim_buf_get_name(other)) == name then
			return vim.fs.basename(vim.fs.dirname(path)) .. "/" .. name
		end
	end
	return name
end

---@param buf integer
---@param bufs integer[]
local function cell(buf, bufs)
	local state = buf == api.nvim_get_current_buf() and "BufOn" or "BufOff"
	local name = display_name(buf, bufs)

	local icon, icon_hl = require("nvim-web-devicons").get_icon(vim.fs.basename(name))
	icon_hl = icon_group(icon_hl or "DevIconDefault", state)
	icon = icon and " " .. icon or icons.file

	local room = CELL_WIDTH - 5 -- icon and close button
	local padding = (" "):rep(math.max(math.floor((room - api.nvim_strwidth(name)) / 2) - 1, 0))
	if api.nvim_strwidth(name) > room then
		name = vim.fn.strcharpart(name, 0, room - 2) .. ".."
	end
	name = name:gsub("%%", "%%%%")

	local label = paint(state, padding) .. icon_hl .. icon .. " " .. paint(state, name .. padding)
	local close
	if vim.bo[buf].modified then
		close = paint(state .. "Modified", " " .. icons.tabline.modified .. " ")
	else
		close = paint(state .. "Close", button("close_buf", " " .. icons.tabline.close .. " ", buf))
	end
	return button("goto_buf", label, buf) .. close
end

--- Blank space above the file tree so buffers line up with the editing area.
local function tree_offset()
	for _, win in ipairs(api.nvim_tabpage_list_wins(0)) do
		if vim.bo[api.nvim_win_get_buf(win)].filetype == "NvimTree" then
			return "%#NvimTreeNormal#" .. (" "):rep(api.nvim_win_get_width(win)) .. "%#NvimTreeWinSeparator#│"
		end
	end
	return ""
end

local function tab_buttons()
	local count = vim.fn.tabpagenr "$"
	if count < 2 then
		return ""
	end
	if tabs_collapsed then
		return paint("TabTitle", button("collapse_tabs", " " .. icons.tabline.collapse .. " "))
	end
	local result = paint("TabNewBtn", button("new_tab", " " .. icons.tabline.new_tab .. " "))
		.. paint("TabTitle", button("collapse_tabs", " TABS "))
	for nr = 1, count do
		local hl = nr == vim.fn.tabpagenr() and "TabOn" or "TabOff"
		result = result .. paint(hl, button("goto_tab", " " .. nr .. " ", nr))
	end
	return result
end

local function action_buttons()
	local toggled = require("theme").current == require("settings").theme_toggle[2]
	local toggle = " " .. icons.tabline[toggled and "toggle_off" or "toggle_on"] .. "  "
	return paint("ThemeToggleBtn", button("toggle_theme", toggle))
		.. paint("CloseAllBufsBtn", button("close_all", " " .. icons.tabline.close .. " "))
end

function M.render()
	local left, right = tree_offset(), tab_buttons() .. action_buttons()
	local used = api.nvim_eval_statusline(left .. right, { use_tabline = true }).width
	local fits = math.max(math.floor((vim.o.columns - used) / CELL_WIDTH), 1)

	-- Scroll just far enough that the current buffer is the last one visible
	local bufs = buffers.list()
	local start = 1
	for i, buf in ipairs(bufs) do
		if buf == api.nvim_get_current_buf() then
			start = math.max(i - fits + 1, 1)
		end
	end

	local cells = {}
	for i = start, math.min(start + fits - 1, #bufs) do
		table.insert(cells, cell(bufs[i], bufs))
	end
	return left .. table.concat(cells) .. paint("Fill", "%=") .. right
end

--- The tabline stays hidden until there is a second buffer or tabpage.
function M.setup()
	buffers.setup()
	vim.api.nvim_create_autocmd({ "BufNew", "BufNewFile", "BufRead", "TabEnter", "TermOpen" }, {
		group = vim.api.nvim_create_augroup("UiTabline", {}),
		callback = function()
			if #vim.fn.getbufinfo { buflisted = 1 } < 2 and vim.fn.tabpagenr "$" < 2 then
				return
			end
			vim.o.showtabline = 2
			vim.o.tabline = "%!v:lua.require'ui.tabline'.render()"
			return true -- done, remove this autocmd
		end,
	})
end

return M
