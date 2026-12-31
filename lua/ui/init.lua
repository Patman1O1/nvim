-- Statusline, tabline and the small editor features around them.

local M = {}

function M.setup()
	require("ui.statusline").setup()
	require("ui.tabline").setup()
	require("ui.terminal").setup()
	require("ui.colorify").setup()

	vim.api.nvim_create_user_command("Nvdash", function()
		require("ui.dashboard").toggle()
	end, { desc = "Toggle the dashboard" })

	vim.api.nvim_create_user_command("NvCheatsheet", function()
		require("ui.cheatsheet").toggle()
	end, { desc = "Toggle the mappings cheatsheet" })
end

return M
