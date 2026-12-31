-- Start screen, opened with :Nvdash.

local M = {}
local api = vim.api

local header = {
	"█▄ █ █▀▀ █▀█ █ █ █ █▀▄▀█",
	"█ ▀█ ██▄ █▄█ ▀▄▀ █ █ ▀ █",
}

local buttons = {
	{ icon = "\u{f002}", label = "Find File", keys = "ff", command = "Telescope find_files" },
	{ icon = "\u{f1da}", label = "Recent Files", keys = "fo", command = "Telescope oldfiles" },
	{ icon = "\u{f022d}", label = "Find Word", keys = "fw", command = "Telescope live_grep" },
	{ icon = "\u{f195a}", label = "Themes", keys = "th", command = "Telescope themes" },
	{ icon = "\u{f11c}", label = "Mappings", keys = "ch", command = "NvCheatsheet" },
}

local WIDTH = 32

---@param text string
---@param width integer
local function centre(text, width)
	return (" "):rep(math.max(math.floor((width - api.nvim_strwidth(text)) / 2), 0)) .. text
end

--- Rows the buttons ended up on, filled in while drawing.
---@type integer[]
local rows = {}

local function build(width, height)
	local content = 2 * #buttons + #header + 5
	local lines = {}
	for _ = 1, math.max(math.floor((height - content) / 2), 0) do
		table.insert(lines, {})
	end

	for _, text in ipairs(header) do
		table.insert(lines, { { centre(text, width), "DashboardAscii" } })
	end
	vim.list_extend(lines, { {}, {} })

	rows = {}
	for i, button in ipairs(buttons) do
		local text = button.icon .. "  " .. button.label
		text = text .. (" "):rep(WIDTH - api.nvim_strwidth(text) - #button.keys) .. button.keys
		table.insert(lines, { { centre(text, width), "DashboardButtons" } })
		rows[i] = #lines
		table.insert(lines, {})
	end

	local stats = require("lazy").stats()
	local rule = centre(("─"):rep(WIDTH), width)
	local loaded = ("Loaded %d/%d plugins in %d ms"):format(stats.loaded, stats.count, stats.startuptime)
	table.insert(lines, { { rule, "DashboardFooter" } })
	table.insert(lines, { { centre(loaded, width), "DashboardFooter" } })
	table.insert(lines, { { rule, "DashboardFooter" } })
	return lines
end

function M.toggle()
	local buf = require("ui.scratch").toggle("dashboard", build)
	if not buf then
		return
	end

	local selected = 1
	local function move(step)
		selected = (selected - 1 + step) % #buttons + 1
		local col = api.nvim_buf_get_lines(buf, rows[selected] - 1, rows[selected], false)[1]:find "%S"
		api.nvim_win_set_cursor(0, { rows[selected], col - 1 })
	end

	local function map(lhs, rhs)
		vim.keymap.set("n", lhs, rhs, { buffer = buf })
	end
	for _, key in ipairs { "j", "<Down>" } do
		map(key, function()
			move(1)
		end)
	end
	for _, key in ipairs { "k", "<Up>" } do
		map(key, function()
			move(-1)
		end)
	end
	map("<CR>", function()
		vim.cmd(buttons[selected].command)
	end)
	for _, button in ipairs(buttons) do
		map(button.keys, "<cmd>" .. button.command .. "<CR>")
	end

	move(0)
end

return M
