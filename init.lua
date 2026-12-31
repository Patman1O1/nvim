vim.g.mapleader = " "

-- bootstrap lazy and all plugins
local lazypath = vim.fn.stdpath "data" .. "/lazy/lazy.nvim"

if not vim.uv.fs_stat(lazypath) then
  local repo = "https://github.com/folke/lazy.nvim.git"
  vim.fn.system { "git", "clone", "--filter=blob:none", repo, "--branch=stable", lazypath }
end

vim.opt.rtp:prepend(lazypath)

-- load the theme first so plugins see its highlights when they set up
local ok, err = pcall(require("theme").load)
if not ok then
  vim.notify("Could not load the theme: " .. err, vim.log.levels.ERROR)
end

require("lazy").setup({ { import = "plugins" } }, require "configs.lazy")

require("ui").setup()

require "options"
require "autocmds"

vim.schedule(function()
  require "mappings"
end)
