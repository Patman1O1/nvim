-- Appearance settings. The theme picker (<leader>th) and the tabline's toggle button rewrite the
-- `theme` line below, so keep it on a line of its own.

return {
	-- Any file name in lua/theme/palettes/
	theme = "tokyonight",

	-- The two themes the toggle button in the tabline switches between
	theme_toggle = { "onedark", "one_light" },

	transparency = false,

	-- Extra highlight groups, applied last: { Comment = { italic = true } }
	highlights = {},
}
