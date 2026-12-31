local M = {}

-- Servers not installed through Mason (no prebuilt binary for this platform).
M.external = {
    clangd = true, -- Mason has no aarch64-linux build; use the system package
}

-- Treesitter parsers wanted per server.
M.parsers = {
    -- C/C++
    clangd = { "c", "cpp" },

    -- CSS
    cssls = { "css", "scss" },

    -- HTML
    html = { "html" },

    -- Java
    jdtls = { "java" },

    -- Lua
    lua_ls = { "lua", "luadoc" },

    -- Python
    pyright = { "python" },

    -- Rust
    rust_analyzer = { "rust", "toml" },

    -- TypeScript/JavaScript
    ts_ls = { "javascript", "typescript", "tsx", "jsdoc" },
}
--- Every lua/configs/lsp/*.lua is one server's config table.
---@return string[] lspconfig server names, sorted
function M.servers()
    local names, seen = {}, { init = true }
    for _, path in ipairs(vim.api.nvim_get_runtime_file("lua/configs/lsp/*.lua", true)) do
        local name = vim.fn.fnamemodify(path, ":t:r")
        if not seen[name] then
            seen[name] = true
            names[#names + 1] = name
        end
    end
    table.sort(names)
    return names
end

--- lspconfig names for mason-lspconfig's ensure_installed.
function M.mason_servers()
    return vim.tbl_filter(function(server)
        return not M.external[server]
    end, M.servers())
end

--- Parsers for nvim-treesitter's ensure_installed.
function M.ts_parsers()
    local out, seen = {}, {}
    for _, server in ipairs(M.servers()) do
        for _, lang in ipairs(M.parsers[server] or {}) do
            if not seen[lang] then
                seen[lang] = true
                out[#out + 1] = lang
            end
        end
    end
    return out
end

local function on_attach(args)
    local function map(lhs, rhs, desc)
        vim.keymap.set("n", lhs, rhs, { buffer = args.buf, desc = "LSP " .. desc })
    end

    map("gD", vim.lsp.buf.declaration, "Go to declaration")
    map("gd", vim.lsp.buf.definition, "Go to definition")
    map("<leader>D", vim.lsp.buf.type_definition, "Go to type definition")
    map("<leader>wa", vim.lsp.buf.add_workspace_folder, "Add workspace folder")
    map("<leader>wr", vim.lsp.buf.remove_workspace_folder, "Remove workspace folder")
    map("<leader>wl", function()
        print(vim.inspect(vim.lsp.buf.list_workspace_folders()))
    end, "List workspace folders")
    map("<leader>ra", function()
        require("ui.rename").rename()
    end, "Rename")
end

local function setup_diagnostics()
    local signs = require("ui.icons").diagnostic_signs
    local severity = vim.diagnostic.severity
    vim.diagnostic.config({
        virtual_text = { prefix = signs.virtual_text },
        signs = {
            text = {
                [severity.ERROR] = signs.error,
                [severity.WARN] = signs.warn,
                [severity.INFO] = signs.info,
                [severity.HINT] = signs.hint,
            },
        },
        underline = true,
        float = { border = "single" },
    })
end

--- What blink.cmp can handle on top of Neovim's defaults. Written out here because blink only
--- loads on the first insert, after servers have started.
local function capabilities()
    local caps = vim.lsp.protocol.make_client_capabilities()
    caps.textDocument.completion.completionItem = {
        documentationFormat = { "markdown", "plaintext" },
        snippetSupport = true,
        preselectSupport = true,
        insertReplaceSupport = true,
        labelDetailsSupport = true,
        deprecatedSupport = true,
        commitCharactersSupport = true,
        tagSupport = { valueSet = { 1 } },
        resolveSupport = {
            properties = { "documentation", "detail", "additionalTextEdits" },
        },
    }
    return caps
end

function M.setup()
    setup_diagnostics()
    vim.api.nvim_create_autocmd("LspAttach", {
        group = vim.api.nvim_create_augroup("LspMappings", {}),
        callback = on_attach,
    })

    vim.lsp.config("*", {
        capabilities = capabilities(),
        on_init = function(client)
            -- Treesitter does the highlighting
            client.server_capabilities.semanticTokensProvider = nil
        end,
    })

    local servers = M.servers()
    for _, server in ipairs(servers) do
        vim.lsp.config(server, require("configs.lsp." .. server))
    end
    vim.lsp.enable(servers)
end

return M
