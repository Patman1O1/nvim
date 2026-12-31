---@param palette table
---@param opts table
return function(palette, opts)
	local colors = palette.base_30

	return {

		TelescopeNormal = { bg = colors.darker_black },

		TelescopePreviewTitle = {
			fg = colors.black,
			bg = colors.green,
		},

		TelescopePromptTitle = {
			fg = colors.black,
			bg = colors.red,
		},

		TelescopeSelection = { bg = colors.black2, fg = colors.white },
		TelescopeResultsDiffAdd = { fg = colors.green },
		TelescopeResultsDiffChange = { fg = colors.yellow },
		TelescopeResultsDiffDelete = { fg = colors.red },

		TelescopeMatching = { bg = colors.one_bg, fg = colors.blue },

		-- borderless look: borders blend into the panel they surround
		TelescopeBorder = { fg = colors.darker_black, bg = colors.darker_black },
		TelescopePromptBorder = { fg = colors.black2, bg = colors.black2 },
		TelescopePromptNormal = { fg = colors.white, bg = colors.black2 },
		TelescopeResultsTitle = { fg = colors.darker_black, bg = colors.darker_black },
		TelescopePromptPrefix = { fg = colors.red, bg = colors.black2 },
	}
end
