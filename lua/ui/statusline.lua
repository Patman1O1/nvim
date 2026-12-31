local icons = require "ui.icons"

local M = {}

-- First character of mode() -> label and highlight. Longer mode strings that deserve their own
-- label are listed too and win over the single character.
local modes = {
	n = { "NORMAL", "Normal" },
	niI = { "NORMAL i", "Normal" },
	niR = { "NORMAL r", "Normal" },
	niV = { "NORMAL v", "Normal" },
	no = { "NORMAL (no)", "Normal" },
	nt = { "NTERMINAL", "NTerminal" },
	ntT = { "NTERMINAL (ntT)", "NTerminal" },
	v = { "VISUAL", "Visual" },
	vs = { "V-CHAR (Ctrl O)", "Visual" },
	V = { "V-LINE", "Visual" },
	["\22"] = { "V-BLOCK", "Visual" },
	i = { "INSERT", "Insert" },
	t = { "TERMINAL", "Terminal" },
	R = { "REPLACE", "Replace" },
	Rv = { "V-REPLACE", "Replace" },
	s = { "SELECT", "Select" },
	S = { "S-LINE", "Select" },
	["\19"] = { "S-BLOCK", "Select" },
	c = { "COMMAND", "Command" },
	r = { "PROMPT", "Confirm" },
	rm = { "MORE", "Confirm" },
	["r?"] = { "CONFIRM", "Confirm" },
	["!"] = { "SHELL", "Terminal" },
}

local progress = ""

---@param text string
local function escape(text)
	return (text:gsub("%%", "%%%%"))
end

local function mode()
	local current = vim.api.nvim_get_mode().mode
	local label, hl = unpack(modes[current] or modes[current:sub(1, 2)] or modes[current:sub(1, 1)] or modes.n)
	local sep = icons.separators.right
	return ("%%#St_%sMode# %s %s%%#St_%sModeSep#%s%%#St_EmptySpace#%s"):format(hl, icons.mode, label, hl, sep, sep)
end

local function file(buf)
	local name = vim.fs.basename(vim.api.nvim_buf_get_name(buf))
	local icon = icons.file
	if name == "" then
		name = "Empty"
	else
		local ok, devicons = pcall(require, "nvim-web-devicons")
		icon = ok and devicons.get_icon(name) or icon
	end
	return ("%%#St_file# %s %s %%#St_file_sep#%s"):format(icon, escape(name), icons.separators.right)
end

local function git(buf)
	local status = vim.b[buf].gitsigns_status_dict
	if not status or not status.head then
		return ""
	end
	local parts = { "%#St_gitIcons# " .. icons.git.branch .. " " .. escape(status.head) }
	for _, kind in ipairs { "added", "changed", "removed" } do
		if (status[kind] or 0) > 0 then
			table.insert(parts, icons.git[kind] .. " " .. status[kind])
		end
	end
	return table.concat(parts, " ")
end

local function diagnostics(buf)
	local counts = vim.diagnostic.count(buf)
	local result = " "
	for _, item in ipairs {
		{ "ERROR", "Error", "error" },
		{ "WARN", "Warning", "warn" },
		{ "HINT", "Hints", "hint" },
		{ "INFO", "Info", "info" },
	} do
		local count = counts[vim.diagnostic.severity[item[1]]]
		if count then
			result = result .. ("%%#St_Lsp%s#%s %d "):format(item[2], icons.diagnostics[item[3]], count)
		end
	end
	return result
end

local function lsp(buf)
	local client = vim.lsp.get_clients({ bufnr = buf })[1]
	if not client then
		return ""
	end
	local name = vim.o.columns > 100 and " ~ " .. escape(client.name) or ""
	return ("%%#St_Lsp# %s  LSP%s "):format(icons.lsp, name)
end

local function cwd()
	if vim.o.columns <= 85 then
		return ""
	end
	local path = vim.uv.cwd() or ""
	local name = vim.fs.basename(path)
	return ("%%#St_cwd_sep#%s%%#St_cwd_icon#%s %%#St_cwd_text# %s "):format(
		icons.separators.left,
		icons.folder,
		escape(name ~= "" and name or path)
	)
end

function M.render()
	local win = vim.g.statusline_winid or vim.api.nvim_get_current_win()
	local buf = vim.api.nvim_win_get_buf(win)
	return table.concat {
		win == vim.api.nvim_get_current_win() and mode() or "",
		file(buf),
		git(buf),
		"%=%#St_LspMsg#",
		vim.o.columns >= 120 and progress or "",
		"%=",
		diagnostics(buf),
		lsp(buf),
		cwd(),
		("%%#St_pos_sep#%s%%#St_pos_icon#%s %%#St_pos_text# %%l/%%v "):format(icons.separators.left, icons.cursor),
	}
end

local function on_progress(args)
	local value = vim.tbl_get(args, "data", "params", "value")
	if type(value) ~= "table" then
		return
	end

	if value.kind == "end" then
		progress = ""
	else
		local parts = {}
		if value.percentage then
			local frame = math.min(math.max(math.floor(value.percentage / 10), 1), #icons.spinner)
			table.insert(parts, ("%s %d%%%%"):format(icons.spinner[frame], value.percentage))
		end
		table.insert(parts, escape(value.title or ""))
		table.insert(parts, (value.message or ""):match "^%d+/%d+")
		progress = table.concat(parts, " ")
	end
	vim.cmd.redrawstatus()
end

function M.setup()
	vim.o.statusline = "%!v:lua.require'ui.statusline'.render()"
	vim.api.nvim_create_autocmd("LspProgress", {
		group = vim.api.nvim_create_augroup("UiStatusline", {}),
		callback = on_progress,
	})
end

return M
