-- Applies a palette from lua/theme/palettes to the highlight groups in lua/theme/groups.

local M = {}

local groups = {
	"blankline",
	"blink",
	"defaults",
	"devicons",
	"git",
	"lsp",
	"mason",
	"cheatsheet",
	"nvimtree",
	"statusline",
	"syntax",
	"treesitter",
	"tabline",
	"telescope",
	"whichkey",
}

-- base16 slots behind g:terminal_color_0 .. g:terminal_color_15
local terminal_slots = {
	"base01",
	"base08",
	"base0B",
	"base0A",
	"base0D",
	"base0E",
	"base0C",
	"base05",
	"base03",
	"base08",
	"base0B",
	"base0A",
	"base0D",
	"base0E",
	"base0C",
	"base07",
}

--- Name of the theme that is currently applied.
M.current = nil

---@param name string
---@return table
function M.palette(name)
	return require("theme.palettes." .. name)
end

--- Every available theme, dark ones first.
---@return string[]
function M.list()
	local dark, light = {}, {}
	for _, path in ipairs(vim.api.nvim_get_runtime_file("lua/theme/palettes/*.lua", true)) do
		local name = vim.fn.fnamemodify(path, ":t:r")
		table.insert(M.palette(name).type == "light" and light or dark, name)
	end
	table.sort(dark)
	table.sort(light)
	return vim.list_extend(dark, light)
end

--- Set the highlights of one file in lua/theme/groups using the current palette.
---@param group string
function M.apply(group)
	local settings = require "settings"
	local palette = M.palette(M.current)
	local highlights = require("theme.groups." .. group)(palette, settings)
	highlights = vim.tbl_deep_extend("force", highlights, vim.tbl_get(palette, "polish_hl", group) or {})
	local transparent = settings.transparency and require "theme.transparent"(palette) or {}

	for hl, value in pairs(highlights) do
		if transparent[hl] then
			value = vim.tbl_extend("force", value, transparent[hl])
		end
		vim.api.nvim_set_hl(0, hl, value)
	end
end

--- Apply a theme. Without a name, applies the one from lua/settings.lua.
---@param name? string
function M.load(name)
	local settings = require "settings"
	name = name or settings.theme

	local palette = M.palette(name)
	M.current = name

	vim.o.termguicolors = true
	-- Some groups depend on 'background', so set it before building them
	vim.o.background = palette.type

	for _, group in ipairs(groups) do
		M.apply(group)
	end

	for hl, value in pairs(settings.highlights) do
		vim.api.nvim_set_hl(0, hl, value)
	end

	for i, slot in ipairs(terminal_slots) do
		vim.g["terminal_color_" .. (i - 1)] = palette.base_16[slot]
	end

	-- indent-blankline derives groups from ours, and replaces some of ours while doing so
	if package.loaded.ibl then
		require("ibl").update()
		M.apply "blankline"
	end
	vim.api.nvim_exec_autocmds("User", { pattern = "ThemeLoaded", modeline = false })
end

--- Make `name` the configured theme by rewriting lua/settings.lua.
---@param name string
function M.save(name)
	require("settings").theme = name

	local path = vim.fn.stdpath "config" .. "/lua/settings.lua"
	local file = io.open(path, "r")
	if not file then
		return
	end
	local content = file:read "*a"
	file:close()

	local updated, count = content:gsub('(\n%s*theme%s*=%s*)"[^"]*"', function(prefix)
		return prefix .. '"' .. name .. '"'
	end, 1)

	file = count == 1 and io.open(path, "w")
	if not file then
		vim.notify("Could not save the theme to " .. path, vim.log.levels.WARN)
		return
	end
	file:write(updated)
	file:close()
end

--- Switch between the two themes in `theme_toggle`.
function M.toggle()
	local first, second = unpack(require("settings").theme_toggle)
	if M.current ~= first and M.current ~= second then
		vim.notify "Set your theme to one of those in theme_toggle (lua/settings.lua) to toggle between them"
		return
	end
	local target = M.current == first and second or first
	M.load(target)
	M.save(target)
end

--- Re-read the settings, palettes and groups from disk and apply them again.
function M.reload()
	for module in pairs(package.loaded) do
		if module == "settings" or vim.startswith(module, "theme.") then
			package.loaded[module] = nil
		end
	end
	M.load()
end

return M
