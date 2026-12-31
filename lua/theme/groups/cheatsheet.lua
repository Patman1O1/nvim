---@param palette table
return function(palette)
	local colors = palette.base_30
	local groups = {
		CheatsheetTitle = { fg = colors.blue },
		CheatsheetSection = { bg = colors.black2 },
	}

	-- one heading colour per card, cycled by lua/ui/cheatsheet.lua
	local headings = { "blue", "red", "green", "yellow", "orange", "purple", "cyan", "teal" }
	for i, color in ipairs(headings) do
		groups["CheatsheetHeading" .. i] = { fg = colors.black, bg = colors[color] }
	end

	return groups
end
