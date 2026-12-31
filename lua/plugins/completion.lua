return {
  {
    "saghen/blink.cmp",
    version = "1.*",
    event = { "InsertEnter", "CmdlineEnter" },
    dependencies = {
      {
        "L3MON4D3/LuaSnip",
        dependencies = "rafamadriz/friendly-snippets",
        opts = { history = true, updateevents = "TextChanged,TextChangedI" },
        config = function(_, opts)
          local luasnip = require "luasnip"
          luasnip.config.set_config(opts)

          require("luasnip.loaders.from_vscode").lazy_load()
          require("luasnip.loaders.from_snipmate").lazy_load()
          require("luasnip.loaders.from_lua").lazy_load()

          -- Forget the snippet once insert mode ends, so <Tab> doesn't jump back into it later
          -- (https://github.com/L3MON4D3/LuaSnip/issues/258)
          vim.api.nvim_create_autocmd("InsertLeave", {
            group = vim.api.nvim_create_augroup("LuasnipUnlink", {}),
            callback = function(args)
              if luasnip.session.current_nodes[args.buf] and not luasnip.session.jump_active then
                luasnip.unlink_current()
              end
            end,
          })
        end,
      },

      {
        "windwp/nvim-autopairs",
        opts = {
          fast_wrap = {},
          disable_filetype = { "TelescopePrompt", "vim" },
        },
      },
    },
    opts_extend = { "sources.default" },
    opts = function()
      return require "configs.blink"
    end,
  },
}
