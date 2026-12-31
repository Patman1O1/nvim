local autocmd = vim.api.nvim_create_autocmd
local augroup = vim.api.nvim_create_augroup
local command = vim.api.nvim_create_user_command

-- "User FilePost" fires once, when the UI is up and a real file is open. Plugins that only matter
-- inside files load on it, which keeps them from delaying the first paint.
local ui_ready = false
local file_post = augroup("FilePost", {})

autocmd({ "UIEnter", "BufReadPost", "BufNewFile" }, {
  group = file_post,
  callback = function(args)
    ui_ready = ui_ready or args.event == "UIEnter"

    local buf = vim.api.nvim_buf_is_valid(args.buf) and args.buf or vim.api.nvim_get_current_buf()
    if not ui_ready or vim.api.nvim_buf_get_name(buf) == "" or vim.bo[buf].buftype == "nofile" then
      return
    end

    vim.api.nvim_del_augroup_by_id(file_post)
    vim.api.nvim_exec_autocmds("User", { pattern = "FilePost", modeline = false })

    -- The plugins that just loaded missed these for the current buffer
    vim.schedule(function()
      vim.api.nvim_exec_autocmds("FileType", {})
      if vim.g.editorconfig and vim.api.nvim_buf_is_valid(buf) then
        require("editorconfig").config(buf)
      end
    end)
  end,
})

autocmd("FileType", {
  group = augroup("TreesitterStart", {}),
  callback = function()
    pcall(vim.treesitter.start) -- no parser for this filetype
  end,
})

autocmd("LspAttach", {
  group = augroup("LspSignature", {}),
  callback = function(args)
    local client = vim.lsp.get_client_by_id(args.data.client_id)
    if client then
      require("ui.signature").attach(client, args.buf)
    end
  end,
})

-- Apply edits to the settings or the theme as soon as they are saved
autocmd("BufWritePost", {
  group = augroup("ReloadTheme", {}),
  pattern = "*.lua",
  callback = function(args)
    local config = vim.uv.fs_realpath(vim.fn.stdpath "config")
    local path = vim.uv.fs_realpath(args.file)
    local file = config and path and vim.fs.relpath(config .. "/lua", path)
    if not file or not (file == "settings.lua" or vim.startswith(file, "theme/")) then
      return
    end

    local ok, err = pcall(require("theme").reload)
    if not ok then
      vim.notify("Could not reload the theme: " .. err, vim.log.levels.ERROR)
    end
  end,
})

command("TSInstallAll", function()
  require("configs.treesitter").install()
end, { desc = "Install every configured treesitter parser" })

command("MasonInstallAll", function()
  require("configs.mason").install_all()
end, { desc = "Install every configured language server and formatter" })
