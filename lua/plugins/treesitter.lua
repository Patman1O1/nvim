return {
  "nvim-treesitter/nvim-treesitter",
  event = { "BufReadPost", "BufNewFile" },
  cmd = { "TSInstall", "TSUpdate", "TSUninstall", "TSLog" },
  build = function()
    require("nvim-treesitter").update()
    require("configs.treesitter").install()
  end,
  opts = {},
}
