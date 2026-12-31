-- Terminals in splits or a float. `toggle` reuses one terminal per layout, `new` always opens another.

local M = {}
local api = vim.api

local sizes = { horizontal = 0.3, vertical = 0.2 }
local float = { row = 0.3, col = 0.25, width = 0.5, height = 0.4 }

--- Layout each terminal buffer was opened in, so the picker can bring it back the same way.
---@type table<integer, "horizontal"|"vertical"|"float">
local layouts = {}

--- Buffer behind each toggleable terminal, by layout.
---@type table<string, integer>
local toggled = {}

---@param buf integer
---@param layout "horizontal"|"vertical"|"float"
local function open_window(buf, layout)
	if layout == "float" then
		api.nvim_open_win(buf, true, {
			relative = "editor",
			row = math.ceil(float.row * vim.o.lines),
			col = math.ceil(float.col * vim.o.columns),
			width = math.ceil(float.width * vim.o.columns),
			height = math.ceil(float.height * vim.o.lines),
			border = "single",
		})
	elseif layout == "vertical" then
		vim.cmd.vsplit()
		api.nvim_win_set_width(0, math.floor(sizes.vertical * vim.o.columns))
	else
		vim.cmd.split()
		api.nvim_win_set_height(0, math.floor(sizes.horizontal * vim.o.lines))
	end
	api.nvim_win_set_buf(0, buf)
	vim.wo[0][0].number = false
	vim.wo[0][0].relativenumber = false
end

--- Show an existing terminal buffer in the layout it was created with.
---@param buf integer
function M.show(buf)
	if layouts[buf] then
		open_window(buf, layouts[buf])
	else
		api.nvim_set_current_buf(buf)
	end
	vim.cmd.startinsert()
end

--- Open a new terminal.
---@param layout "horizontal"|"vertical"|"float"
---@return integer buf
function M.new(layout)
	local buf = api.nvim_create_buf(false, true)
	layouts[buf] = layout
	open_window(buf, layout)
	-- As a list, Neovim recognises the plain shell and closes the terminal when it exits
	local shell = vim.o.shell
	vim.fn.jobstart(vim.fn.executable(shell) == 1 and { shell } or shell, { term = true })
	vim.cmd.startinsert()
	return buf
end

--- Show or hide the terminal that belongs to a layout, starting it the first time.
---@param layout "horizontal"|"vertical"|"float"
function M.toggle(layout)
	local buf = toggled[layout]
	if not buf or not api.nvim_buf_is_valid(buf) then
		toggled[layout] = M.new(layout)
		return
	end
	local win = vim.fn.bufwinid(buf)
	if win ~= -1 then
		api.nvim_win_close(win, true)
	else
		M.show(buf)
	end
end

--- Every terminal buffer, visible or hidden.
---@return integer[]
function M.list()
	return vim.tbl_filter(function(buf)
		return vim.bo[buf].buftype == "terminal"
	end, api.nvim_list_bufs())
end

function M.setup()
	api.nvim_create_autocmd("TermClose", {
		group = api.nvim_create_augroup("UiTerminal", {}),
		callback = function(args)
			layouts[args.buf] = nil
			for layout, buf in pairs(toggled) do
				if buf == args.buf then
					toggled[layout] = nil
				end
			end
		end,
	})
end

return M
