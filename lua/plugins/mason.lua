return {
  {
    "mason-org/mason.nvim",
    cmd = { "Mason", "MasonInstall", "MasonUpdate" },
    keys = { { "<leader>cm", "<cmd>Mason<cr>", desc = "Mason" } },
    opts = {
      PATH = "skip", -- options.lua adds Mason's bin directory, so it is there before Mason loads
      max_concurrent_installers = 10,
      ui = {
        icons = {
          package_installed = "✓",
          package_pending = "➜",
          package_uninstalled = "✗",
        },
      },
    },
  },
  {
    "mason-org/mason-lspconfig.nvim",
    event = "User FilePost",
    dependencies = { "mason-org/mason.nvim", "neovim/nvim-lspconfig" },
    config = function(_, opts)
      require("mason-lspconfig").setup(opts)
      require("configs.lspconfig").setup()
    end,
    opts = function()
      return {
        ensure_installed = require("configs.lspconfig").mason_servers(),
        automatic_enable = false,
      }
    end,
  },
}
