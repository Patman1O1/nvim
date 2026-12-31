-- :Telescope themes, pick a theme with a live preview. <CR> saves it to lua/settings.lua, closing
-- the picker any other way goes back to the previous theme.

local icons = require "ui.icons"

-- base16 slots shown as swatches next to each name
local SLOTS = { "base01", "base02", "base03", "base04", "base08", "base09", "base0A", "base0B", "base0C", "base0D" }

---@param name string
local function entry_maker(name)
	return {
		value = name,
		ordinal = name,
		display = function()
			local palette = require("theme").palette(name)
			local text = ("%-26s"):format(name)
			local highlights = {}
			for _, slot in ipairs(SLOTS) do
				local color = palette.base_16[slot]
				local group = "ThemeSwatch_" .. color:sub(2):lower()
				vim.api.nvim_set_hl(0, group, { fg = color })
				table.insert(highlights, { { #text, #text + #icons.swatch }, group })
				text = text .. icons.swatch .. " "
			end
			return text, highlights
		end,
	}
end

local function pick()
	local theme = require "theme"
	local actions = require "telescope.actions"
	local state = require "telescope.actions.state"

	local names = theme.list()
	local original = theme.current
	local confirmed = false

	local opts = require("telescope.themes").get_dropdown {
		previewer = false,
		layout_config = { width = 52, height = 20 },
	}

	local picker = require("telescope.pickers").new(opts, {
		prompt_title = "Themes",
		finder = require("telescope.finders").new_table { results = names, entry_maker = entry_maker },
		sorter = require("telescope.config").values.generic_sorter(opts),
		default_selection_index = vim.fn.index(names, original) + 1,
		attach_mappings = function(prompt_buf)
			actions.select_default:replace(function()
				local entry = state.get_selected_entry()
				confirmed = entry ~= nil
				actions.close(prompt_buf)
				if entry then
					theme.load(entry.value)
					theme.save(entry.value)
				end
			end)
			return true
		end,
	})

	-- Runs on every change of selection, whether from moving or from typing
	local set_selection = picker.set_selection
	function picker:set_selection(row)
		set_selection(self, row)
		local entry = state.get_selected_entry()
		if entry and entry.value ~= theme.current then
			theme.load(entry.value)
		end
	end

	local close_windows = picker.close_windows
	picker.close_windows = function(status)
		close_windows(status)
		if not confirmed and theme.current ~= original then
			theme.load(original)
		end
	end

	picker:find()
end

return require("telescope").register_extension { exports = { themes = pick } }
