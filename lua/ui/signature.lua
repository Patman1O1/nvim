-- Shows signature help while typing the arguments of a call.

local M = {}
local api = vim.api

---@param triggers string[]
local function at_trigger(triggers)
	local before = api.nvim_get_current_line():sub(1, api.nvim_win_get_cursor(0)[2])
	-- The trigger may also be one character back, as in "f(a, |"
	return vim.list_contains(triggers, before:sub(-1)) or vim.list_contains(triggers, before:sub(-2, -2))
end

---@param client vim.lsp.Client
---@param buf integer
function M.attach(client, buf)
	local provider = client.server_capabilities.signatureHelpProvider
	local triggers = provider and provider.triggerCharacters
	if not triggers then
		return
	end

	api.nvim_create_autocmd("TextChangedI", {
		group = api.nvim_create_augroup("UiSignature" .. buf, {}),
		buffer = buf,
		callback = function()
			if at_trigger(triggers) then
				vim.lsp.buf.signature_help { focus = false, silent = true, max_height = 7, border = "single" }
			end
		end,
	})
end

return M
