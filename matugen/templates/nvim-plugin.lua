-- Applies the matus colorscheme under lazy.nvim.
-- Not using lazy.nvim? Put colors/matus.lua on your runtimepath and call
-- vim.cmd.colorscheme("matus") yourself.
--
-- vim.g.matus_transparent = false  -- opaque background, default true

-- VimEnter so plugins shipping highlight groups have loaded first
vim.api.nvim_create_autocmd("VimEnter", {
	once = true,
	group = vim.api.nvim_create_augroup("matus_colorscheme", { clear = true }),
	callback = function()
		pcall(vim.cmd.colorscheme, "matus")
	end,
})

-- optional = true so this only applies if LazyVim is already installed
return {
	{ "LazyVim/LazyVim", optional = true, opts = { colorscheme = "matus" } },
}
