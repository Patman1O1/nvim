return {
  snippets = { preset = "luasnip" },
  cmdline = { enabled = true },
  appearance = { nerd_font_variant = "normal" },
  fuzzy = { implementation = "prefer_rust" },
  sources = { default = { "lsp", "snippets", "buffer", "path" } },

  keymap = {
    preset = "default",
    ["<CR>"] = { "accept", "fallback" },
    ["<Tab>"] = { "select_next", "snippet_forward", "fallback" },
    ["<S-Tab>"] = { "select_prev", "snippet_backward", "fallback" },
  },

  completion = {
    documentation = {
      auto_show = true,
      auto_show_delay_ms = 200,
      window = { border = "single" },
    },

    menu = {
      scrollbar = false,
      border = "single",
      draw = {
        padding = { 1, 1 },
        columns = { { "label" }, { "kind_icon" }, { "kind" } },
        components = {
          label = { width = { fill = true, max = 60 } },
          kind_icon = {
            text = function(ctx)
              local icons = require "ui.icons"
              return icons.kinds[ctx.kind] or icons.file
            end,
          },
        },
      },
    },
  },
}
