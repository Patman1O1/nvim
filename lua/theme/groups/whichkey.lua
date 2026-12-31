---@param palette table
---@param opts table
return function(palette, opts)
	local colors = palette.base_30

	return {
		WhichKey = { fg = colors.blue },
		WhichKeySeparator = { fg = colors.light_grey },
		WhichKeyDesc = { fg = colors.red },
		WhichKeyGroup = { fg = colors.green },
		WhichKeyValue = { fg = colors.green },
	}
end
