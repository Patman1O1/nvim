-- LSP rename with a small prompt at the cursor.

local M = {}
local api = vim.api

local METHOD = "textDocument/rename"

--- Apply a rename. Files that were not open are saved and closed again, so a project-wide rename
--- does not leave a pile of modified hidden buffers behind.
local function apply(err, result, client)
	if err then
		vim.notify("Rename failed: " .. err.message, vim.log.levels.ERROR)
		return
	end
	if not result then
		vim.notify "Nothing to rename"
		return
	end

	local loaded = {}
	for _, buf in ipairs(api.nvim_list_bufs()) do
		loaded[buf] = api.nvim_buf_is_loaded(buf)
	end

	vim.lsp.util.apply_workspace_edit(result, client.offset_encoding)

	for _, buf in ipairs(api.nvim_list_bufs()) do
		if api.nvim_buf_is_loaded(buf) and not loaded[buf] then
			api.nvim_buf_call(buf, function()
				vim.cmd "silent noautocmd write"
			end)
			api.nvim_buf_delete(buf, {})
		end
	end
end

---@param default string
---@param on_confirm fun(name: string)
local function prompt(default, on_confirm)
	local buf = api.nvim_create_buf(false, true)
	vim.bo[buf].bufhidden = "wipe"
	api.nvim_buf_set_lines(buf, 0, -1, false, { default })

	local win = api.nvim_open_win(buf, true, {
		relative = "cursor",
		row = 1,
		col = 1,
		width = api.nvim_strwidth(default) + 15,
		height = 1,
		style = "minimal",
		border = "single",
		title = { { " Rename ", "@comment.danger" } },
		title_pos = "center",
	})
	vim.wo[win].winhighlight = "Normal:Normal,FloatBorder:Removed"

	local function close()
		vim.cmd.stopinsert()
		if api.nvim_win_is_valid(win) then
			api.nvim_win_close(win, true)
		end
	end

	vim.keymap.set({ "n", "i" }, "<Esc>", close, { buffer = buf })
	vim.keymap.set({ "n", "i" }, "<CR>", function()
		local name = vim.trim(api.nvim_get_current_line())
		close()
		if name ~= "" and name ~= default then
			on_confirm(name)
		end
	end, { buffer = buf })

	vim.cmd "startinsert!"
end

function M.rename()
	local buf = api.nvim_get_current_buf()
	local win = api.nvim_get_current_win()
	local client = vim.lsp.get_clients({ bufnr = buf, method = METHOD })[1]
	if not client then
		vim.notify("No attached language server supports renaming", vim.log.levels.WARN)
		return
	end

	local params = vim.lsp.util.make_position_params(win, client.offset_encoding)
	prompt(vim.fn.expand "<cword>", function(name)
		---@cast params lsp.RenameParams
		params.newName = name
		client:request(METHOD, params, function(err, result)
			apply(err, result, client)
		end, buf)
	end)
end

return M
