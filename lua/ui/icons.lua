-- Nerd Font glyphs, written as escapes so they survive any editor or font.

local M = {}

M.file = "\u{f021a}"
M.folder = "\u{f024b}"
M.swatch = "\u{f14fb}"
M.search = "\u{f002}"

M.mode = "\u{e7c5}"
M.cursor = "\u{e612}"
M.lsp = "\u{f085}"

M.git = {
	branch = "\u{ea68}",
	added = "\u{f055}",
	changed = "\u{f459}",
	removed = "\u{f146}",
	-- sign column
	delete = "\u{f0375}",
	changedelete = "\u{f1556}",
}

M.diagnostics = {
	error = "\u{f057}",
	warn = "\u{f071}",
	hint = "\u{f06e9}",
	info = "\u{f02fc}",
}

M.diagnostic_signs = {
	error = "\u{f0159}",
	warn = "\u{f071}",
	hint = "\u{f0335}",
	info = "\u{f02fc}",
	virtual_text = "\u{f445}",
}

M.separators = { left = "\u{e0b6}", right = "\u{e0bc}" }

M.spinner = {
	"\u{f10c}",
	"\u{f0a9e}",
	"\u{f0a9f}",
	"\u{f0aa0}",
	"\u{f0aa1}",
	"\u{f0aa2}",
	"\u{f0aa3}",
	"\u{f0aa4}",
	"\u{f0aa5}",
	"\u{f058}",
}

M.tabline = {
	close = "\u{f0156}",
	modified = "\u{f444}",
	new_tab = "\u{f0415}",
	collapse = "\u{f0141}",
	toggle_off = "\u{f204}",
	toggle_on = "\u{f205}",
}

M.devicons = {
	default_icon = { icon = M.file, name = "Default" },
	js = { icon = "\u{f031e}", name = "js" },
	ts = { icon = "\u{f06e6}", name = "ts" },
	lock = { icon = "\u{f033e}", name = "lock" },
	["robots.txt"] = { icon = "\u{f06a9}", name = "robots" },
}

-- Completion item kinds
M.kinds = {
	Class = "\u{f0831}",
	Color = M.swatch,
	Constant = "\u{f03ff}",
	Constructor = "\u{f423}",
	Enum = "\u{f15d}",
	EnumMember = "\u{f15d}",
	Event = "\u{f0e7}",
	Field = "\u{f0722}",
	File = M.file,
	Folder = M.folder,
	Function = "\u{f01a7}",
	Interface = "\u{f0e8}",
	Keyword = "\u{f030b}",
	Method = "\u{f01a7}",
	Module = "\u{f487}",
	Operator = "\u{f0195}",
	Property = "\u{f0722}",
	Reference = "\u{f0207}",
	Snippet = "\u{f44f}",
	Struct = "\u{f0645}",
	Text = "\u{f027f}",
	TypeParameter = "\u{f0284}",
	Unit = "\u{f046d}",
	Value = "\u{f03a0}",
	Variable = "\u{f002b}",
}

return M
