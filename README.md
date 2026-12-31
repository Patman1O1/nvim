# nvim
My personal Neovim configuration. Needs Neovim 0.11 or newer, a Nerd Font, and the
[tree-sitter CLI](https://github.com/tree-sitter/tree-sitter/tree/master/crates/cli) to build syntax parsers.

| Path | What it holds |
| --- | --- |
| `lua/settings.lua` | Theme and other appearance settings |
| `lua/options.lua`, `lua/mappings.lua`, `lua/autocmds.lua` | Editor behaviour |
| `lua/plugins/`, `lua/configs/` | Plugin specs and their configuration |
| `lua/configs/lsp/` | One file per language server |
| `lua/ui/` | Statusline, tabline, terminals, cheatsheet, rename prompt |
| `lua/theme/` | Colour palettes and highlight groups |

The palettes and highlight groups in `lua/theme/` are adapted from base46 (MIT, see `lua/theme/LICENSE`).
