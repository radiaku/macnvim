-- nvim-treesitter `main` branch: it only installs parsers and queries. Highlighting,
-- indentation and textobject keymaps are enabled per buffer in attach() below.
-- Needs the `tree-sitter` CLI (brew install tree-sitter-cli) to build parsers.

-- installed on startup when missing
local parsers = {
	"json",
	"javascript",
	"html",
	"go",
	"php",
	"python",
	"css",
	"bash",
	"lua",
	"vim",
	"gitignore",
	"query",
	"cpp",
}

local textobjects = {
	["ab"] = { capture = "block.outer", desc = "Select outer part of a block" },
	["ib"] = { capture = "block.inner", desc = "Select inner part of a block" },

	["al"] = { capture = "loop.outer", desc = "Select outer part of a loop" },
	["il"] = { capture = "loop.inner", desc = "Select inner part of a loop" },

	["ac"] = { capture = "conditional.outer", desc = "Select outer part of a conditional definition" },
	["ic"] = { capture = "conditional.inner", desc = "Select inner part of a conditional definition" },

	["af"] = { capture = "function.outer", desc = "Select outer part of a method/function definition" },
	["if"] = { capture = "function.inner", desc = "Select inner part of a method/function definition" },
}

local MAX_BYTES = 500000

local function is_too_big(buf)
	-- set by bigfile.nvim
	if vim.b[buf].bigfile_disable_treesitter then
		return true
	end
	return vim.api.nvim_buf_get_offset(buf, vim.api.nvim_buf_line_count(buf)) > MAX_BYTES
end

local function attach(buf, filetype)
	local lang = vim.treesitter.language.get_lang(filetype)
	if not lang or not vim.treesitter.language.add(lang) then
		return
	end

	if is_too_big(buf) then
		-- nvim's own ftplugins already start it for lua, markdown, help and query
		vim.treesitter.stop(buf)
		return
	end

	if vim.treesitter.query.get(lang, "highlights") then
		vim.treesitter.start(buf, lang)
	end

	if vim.treesitter.query.get(lang, "indents") then
		vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
	end

	-- Only map what the language supports, so the builtin ab/ib keep working elsewhere
	local query = vim.treesitter.query.get(lang, "textobjects")
	for lhs, obj in pairs(query and textobjects or {}) do
		if vim.list_contains(query.captures, obj.capture) then
			vim.keymap.set({ "x", "o" }, lhs, function()
				require("nvim-treesitter-textobjects.select").select_textobject("@" .. obj.capture, "textobjects")
			end, { buffer = buf, desc = obj.desc })
		end
	end
end

return {
	{
		"nvim-treesitter/nvim-treesitter",
		branch = "main",
		lazy = false, -- the main branch does not support lazy-loading
		build = ":TSUpdate",
		dependencies = {
			{ "windwp/nvim-ts-autotag", commit = "a1d526" },
			{ "nvim-treesitter/nvim-treesitter-textobjects", branch = "main" },
		},
		config = function()
			require("nvim-treesitter").install(parsers)

			require("nvim-treesitter-textobjects").setup({
				select = { lookahead = true },
			})

			vim.api.nvim_create_autocmd("FileType", {
				group = vim.api.nvim_create_augroup("radia_treesitter", { clear = true }),
				callback = function(args)
					attach(args.buf, args.match)
				end,
			})
		end,
	},
}
