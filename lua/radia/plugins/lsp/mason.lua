return {
	"williamboman/mason.nvim",
	dependencies = {
		"williamboman/mason-lspconfig.nvim",
		"WhoIsSethDaniel/mason-tool-installer.nvim",
	},
	config = function()
		-- import mason
		local mason = require("mason")

		-- import mason-lspconfig local mason_lspconfig = require("mason-lspconfig")

		local mason_tool_installer = require("mason-tool-installer")
		local mason_lspconfig = require("mason-lspconfig")

		-- enable mason and configure icons
		mason.setup({
			PATH = "prepend",
			ui = {
				icons = {
					package_installed = "✓",
					package_pending = "➜",
					package_uninstalled = "✗",
				},
			},
		})

		mason_lspconfig.setup({
			-- list of servers for mason to install
			ensure_installed = {
				"html",
				"cssls",
				"lua_ls",
				"jsonls",
				"gopls",
				-- "tsserver",
				-- "ts_ls",
				"vtsls",
				"tailwindcss",
				-- "jedi_language_server",
				"basedpyright",
				-- "pyright",
				-- "pylsp",
				"intelephense",
				"emmet_ls",
				"clangd",
			},
			-- Servers are configured and enabled explicitly in lspconfig.lua
			-- using Neovim's native `vim.lsp.config` / `vim.lsp.enable` API.
			automatic_enable = false,
		})

		mason_tool_installer.setup({
			ensure_installed = {
				"prettier", -- prettier formatter
				"stylua", -- lua formatter
				"clang-format", -- c/c++ formatter
				"isort", -- python formatter
				"black", -- python formatter
				"pylint", -- python linter
				-- "flake8", -- python linter
				"eslint_d", -- js linter
			},
		})
	end,
}
