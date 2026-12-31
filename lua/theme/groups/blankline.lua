---@param palette table
---@param opts table
return function(palette, opts)
	local colors = palette.base_30

	local hl = {
		IblIndent = { fg = colors.line },
		IblScope = { fg = colors.grey },
	}

	local scopehl = opts.transparency and { underline = true } or { bg = colors.black2 }

	for i = 1, 7, 1 do
		hl["@ibl.scope.underline." .. i] = scopehl
	end

	return hl
end
