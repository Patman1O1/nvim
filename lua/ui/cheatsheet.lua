-- Every described mapping, in cards grouped by the first word of its description.

local M = {}
local api = vim.api

local MAX_DESC = 25
local GAP = 2
local HEADINGS = 8 -- CheatsheetHeading1..8, see lua/theme/groups/cheatsheet.lua

-- Groups that are not worth a card: Neovim's and autopairs' built-in mappings, and terminal mode
local EXCLUDED = { [":help"] = true, autopairs = true, Nvim = true, Opens = true, ["terminal (t)"] = true }

---@param text string
---@param width integer
local function fit(text, width)
	if vim.fn.strchars(text) > width then
		return vim.fn.strcharpart(text, 0, width - 1) .. "…"
	end
	return text
end

---@param text string
local function capitalize(text)
	return (text:gsub("^%l", string.upper))
end

---@param buf integer buffer whose local mappings are included
---@return { name: string, maps: [string, string][] }[]
local function collect(buf)
	local groups = {}
	for _, mode in ipairs { "n", "i", "v", "t" } do
		local maps = vim.list_extend(api.nvim_get_keymap(mode), api.nvim_buf_get_keymap(buf, mode))
		for _, map in ipairs(maps) do
			local group, desc = (map.desc or ""):match "^(%S+)%s+([^\n]+)$"
			local name = group and group .. (mode == "n" and "" or " (" .. mode .. ")")
			if group and not (EXCLUDED[group] or EXCLUDED[name] or map.lhs:find "<Plug>") then
				name = capitalize(name)
				local lhs = map.lhs:gsub("^ ", "<leader> ")
				groups[name] = groups[name] or {}
				table.insert(groups[name], { fit(capitalize(desc), MAX_DESC), lhs })
			end
		end
	end

	local result = {}
	for name, maps in vim.spairs(groups) do
		table.sort(maps, function(a, b)
			return a[1] < b[1]
		end)
		table.insert(result, { name = name, maps = maps })
	end
	return result
end

---@param group { name: string, maps: [string, string][] }
---@param width integer
---@param heading string
---@return ui.Line[]
local function card(group, width, heading)
	local blank = { { (" "):rep(width), "CheatsheetSection" } }
	local title = " " .. group.name .. " "
	local left = math.floor((width - api.nvim_strwidth(title)) / 2)
	local lines = {
		{
			{ (" "):rep(left), "CheatsheetSection" },
			{ title, heading },
			{ (" "):rep(width - left - api.nvim_strwidth(title)), "CheatsheetSection" },
		},
		blank,
	}
	for _, map in ipairs(group.maps) do
		local space = width - 4 - api.nvim_strwidth(map[1]) - api.nvim_strwidth(map[2])
		table.insert(lines, { { "  " .. map[1] .. (" "):rep(space) .. map[2] .. "  ", "CheatsheetSection" } })
		table.insert(lines, blank)
	end
	table.insert(lines, { { (" "):rep(width) } })
	return lines
end

---@param groups { name: string, maps: [string, string][] }[]
---@param width integer
---@return ui.Line[]
local function layout(groups, width)
	local widest = 0
	for _, group in ipairs(groups) do
		for _, map in ipairs(group.maps) do
			widest = math.max(widest, api.nvim_strwidth(map[1]) + api.nvim_strwidth(map[2]) + 8)
		end
	end

	local count = math.max(math.floor((width - GAP) / (widest + GAP)), 1)
	local card_width = math.max(math.floor((width - GAP) / count) - GAP, widest)

	-- Put each card in whichever column is shortest so far
	local columns = {}
	for i = 1, count do
		columns[i] = {}
	end
	for i, group in ipairs(groups) do
		local shortest = columns[1]
		for _, column in ipairs(columns) do
			if #column < #shortest then
				shortest = column
			end
		end
		vim.list_extend(shortest, card(group, card_width, "CheatsheetHeading" .. ((i - 1) % HEADINGS + 1)))
	end

	local height = 0
	for _, column in ipairs(columns) do
		height = math.max(height, #column)
	end

	local title = "K E Y M A P S"
	local lines = { {}, { { (" "):rep(math.floor((width - #title) / 2)) .. title, "CheatsheetTitle" } }, {} }
	for row = 1, height do
		local line = {}
		for _, column in ipairs(columns) do
			table.insert(line, { (" "):rep(GAP) })
			vim.list_extend(line, column[row] or { { (" "):rep(card_width) } })
		end
		table.insert(lines, line)
	end
	return lines
end

function M.toggle()
	-- Collected up front, while the buffer being worked in is still the current one
	local groups = collect(api.nvim_get_current_buf())
	local buf = require("ui.scratch").toggle("cheatsheet", function(width)
		return layout(groups, width)
	end)
	if buf then
		for _, key in ipairs { "q", "<Esc>" } do
			vim.keymap.set("n", key, function()
				require("ui.buffers").close(buf)
			end, { buffer = buf })
		end
	end
end

return M
