local icons = require "ui.icons"

return {
  {
    "nvim-tree/nvim-web-devicons",
    opts = { override = icons.devicons },
  },

  {
    "lukas-reineke/indent-blankline.nvim",
    event = "User FilePost",
    opts = {
      indent = { char = "│", highlight = "IblIndent" },
      scope = { char = "│", highlight = "IblScope" },
    },
    config = function(_, opts)
      local hooks = require "ibl.hooks"
      hooks.register(hooks.type.WHITESPACE, hooks.builtin.hide_first_space_indent_level)
      require("ibl").setup(opts)
      require("theme").apply "blankline" -- setup() replaces some of these groups
    end,
  },

  {
    "folke/which-key.nvim",
    keys = { "<leader>", "<c-w>", '"', "'", "`", "c", "v", "g" },
    cmd = "WhichKey",
    opts = {},
  },

  {
    "lewis6991/gitsigns.nvim",
    event = "User FilePost",
    opts = {
      signs = {
        delete = { text = icons.git.delete },
        changedelete = { text = icons.git.changedelete },
      },
    },
  },
}
