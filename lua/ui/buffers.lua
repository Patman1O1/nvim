-- Keeps an ordered list of buffers per tabpage in t:bufs and the actions that work on it.

local M = {}
local api = vim.api

---@param buf integer
local function is_listed(buf)
	return api.nvim_buf_is_valid(buf) and vim.bo[buf].buflisted
end

--- Listed buffers of the current tabpage, in display order.
---@return integer[]
function M.list()
	return vim.tbl_filter(is_listed, vim.t.bufs or {})
end

---@param bufs integer[]
---@param buf integer
---@return integer?
local function index_of(bufs, buf)
	for i, value in ipairs(bufs) do
		if value == buf then
			return i
		end
	end
end

---@param buf integer
local function add(buf)
	local bufs = M.list()
	if is_listed(buf) and not index_of(bufs, buf) then
		table.insert(bufs, buf)
	end
	vim.t.bufs = bufs
end

local function track(args)
	local bufs = M.list()

	-- Drop the untouched [No Name] buffer Neovim starts with once a real one shows up
	local first = bufs[1]
	if args.event == "BufAdd" and first and first ~= args.buf then
		if api.nvim_buf_get_name(first) == "" and not vim.bo[first].modified then
			table.remove(bufs, 1)
		end
	end

	vim.t.bufs = bufs
	add(args.buf)
end

---@param step integer
local function cycle(step)
	local bufs = M.list()
	if #bufs == 0 then
		return
	end
	local index = index_of(bufs, api.nvim_get_current_buf())
	api.nvim_set_current_buf(index and bufs[(index - 1 + step) % #bufs + 1] or bufs[1])
end

function M.next()
	cycle(1)
end

function M.prev()
	cycle(-1)
end

--- Show a buffer, moving away from windows that are pinned to theirs (such as the file tree).
---@param buf integer
function M.goto_buf(buf)
	if vim.wo.winfixbuf then
		for _, win in ipairs(api.nvim_tabpage_list_wins(0)) do
			if not vim.wo[win].winfixbuf and vim.bo[api.nvim_win_get_buf(win)].buflisted then
				api.nvim_set_current_win(win)
				break
			end
		end
	end
	api.nvim_set_current_buf(buf)
end

--- Close a buffer while keeping its windows open on a neighbouring one.
---@param buf? integer
function M.close(buf)
	buf = buf or api.nvim_get_current_buf()
	local current = api.nvim_get_current_buf() == buf

	if vim.bo[buf].buftype == "terminal" then
		-- Hide terminals instead of killing the job
		if vim.bo[buf].buflisted then
			vim.bo[buf].buflisted = false
			if current then
				vim.cmd.enew()
			end
		elseif current then
			vim.cmd.hide()
		end
	elseif current and api.nvim_win_get_config(0).relative ~= "" then
		vim.cmd.bwipeout()
	elseif not vim.bo[buf].buflisted then
		-- Scratch views such as the cheatsheet: go back to a real buffer
		local target = M.list()[1]
		if current and target then
			local win = vim.fn.bufwinid(target)
			if win ~= -1 then
				api.nvim_set_current_win(win)
			else
				api.nvim_set_current_buf(target)
			end
		end
		if api.nvim_buf_is_valid(buf) then
			vim.cmd.bwipeout(buf)
		end
	else
		local bufs = M.list()
		local index = index_of(bufs, buf)
		local neighbour = index and (bufs[index + 1] or bufs[index - 1])

		local windows = vim.fn.win_findbuf(buf)
		for _, win in ipairs(windows) do
			api.nvim_win_call(win, function()
				if neighbour then
					api.nvim_win_set_buf(win, neighbour)
				else
					vim.cmd.enew()
				end
			end)
		end
		-- Already gone if it had bufhidden=delete or wipe
		if is_listed(buf) then
			pcall(vim.cmd, "confirm bdelete " .. buf)
		end
		-- Still here means the save prompt was cancelled: put everything back
		if is_listed(buf) then
			for _, win in ipairs(windows) do
				if api.nvim_win_is_valid(win) then
					api.nvim_win_set_buf(win, buf)
				end
			end
		end
	end

	vim.cmd.redrawtabline()
end

function M.close_all()
	for _, buf in ipairs(M.list()) do
		M.close(buf)
	end
end

function M.setup()
	vim.t.bufs = vim.tbl_filter(is_listed, api.nvim_list_bufs())

	local group = api.nvim_create_augroup("UiBuffers", {})
	api.nvim_create_autocmd({ "BufAdd", "BufEnter" }, { group = group, callback = track })

	-- A new tabpage starts with just the buffer it ends up showing
	api.nvim_create_autocmd("TabNew", {
		group = group,
		callback = function()
			vim.t.bufs = {}
			vim.schedule(function()
				add(api.nvim_get_current_buf())
			end)
		end,
	})

	-- The quickfix list should not show up as a buffer
	api.nvim_create_autocmd("FileType", {
		group = group,
		pattern = "qf",
		callback = function()
			vim.opt_local.buflisted = false
		end,
	})
end

return M
