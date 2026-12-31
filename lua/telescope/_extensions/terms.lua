-- :Telescope terms, pick a (hidden) terminal.

local function pick()
	local terminal = require "ui.terminal"
	local actions = require "telescope.actions"
	local conf = require("telescope.config").values

	local bufs = terminal.list()
	if #bufs == 0 then
		vim.notify "No terminals are open"
		return
	end

	local entries = vim.tbl_map(function(buf)
		return { bufnr = buf, flag = "", info = vim.fn.getbufinfo(buf)[1] }
	end, bufs)
	local opts = { bufnr_width = #tostring(math.max(unpack(bufs))) }

	require("telescope.pickers")
		.new(opts, {
			prompt_title = "Terminals",
			finder = require("telescope.finders").new_table {
				results = entries,
				entry_maker = require("telescope.make_entry").gen_from_buffer(opts),
			},
			previewer = conf.grep_previewer(opts),
			sorter = conf.generic_sorter(opts),
			attach_mappings = function(prompt_buf)
				actions.select_default:replace(function()
					local entry = require("telescope.actions.state").get_selected_entry()
					actions.close(prompt_buf)
					if entry and vim.fn.bufwinid(entry.bufnr) == -1 then
						terminal.show(entry.bufnr)
					end
				end)
				return true
			end,
		})
		:find()
end

return require("telescope").register_extension { exports = { terms = pick } }
