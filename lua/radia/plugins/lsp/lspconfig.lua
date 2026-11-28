local blink_ok, blink = pcall(require, "blink.cmp")
return {
	"neovim/nvim-lspconfig",
	event = { "BufReadPre", "BufNewFile" },
	dependencies = {
		(not blink_ok) and "hrsh7th/cmp-nvim-lsp" or nil,
		-- "williamboman/mason-lspconfig.nvim",
		-- { "antosha417/nvim-lsp-file-operations", config = true },
		-- { "folke/neodev.nvim", opts = {} },
		-- { "folke/lazydev.nvim", opts = {} },
	},

	config = function()
		-- import lspconfig plugin
		local lspconfig = require("lspconfig")
		local util = require("lspconfig/util")

		-- Skip LSP attach for buffers whose file was deleted outside nvim, and
		-- defer attach for non-focused buffers during bulk open / session
		-- restore so large codebases don't start N servers at once.
		-- pcall so a guard failure can never abort the rest of LSP setup.
		local guard_ok, guard_err = pcall(function()
			require("radia.plugins.lsp.lib.guard").setup()
		end)
		if not guard_ok then
			vim.notify("LSP guard failed to load: " .. tostring(guard_err), vim.log.levels.WARN)
		end

		local mason_lspconfig = require("mason-lspconfig")

		local capabilities
		-- capabilities = require("blink.cmp").get_lsp_capabilities()
		-- capabilities = require("cmp_nvim_lsp").default_capabilities()
		-- capabilities = require("blink.cmp").get_lsp_capabilities(vim.lsp.protocol.make_client_capabilities())

		if blink_ok then
			capabilities = blink.get_lsp_capabilities()
		else
			local cmp_ok, cmp_nvim_lsp = pcall(require, "cmp_nvim_lsp")
			if cmp_ok then
				capabilities = cmp_nvim_lsp.default_capabilities()
			else
				error("Neither 'blink.cmp' nor 'cmp_nvim_lsp' could be loaded.")
			end
		end

		local signs = { Error = " ", Warn = " ", Hint = "󰠠 ", Info = " " }
		for type, icon in pairs(signs) do
			local hl = "DiagnosticSign" .. type
			vim.fn.sign_define(hl, { text = icon, texthl = hl, numhl = "" })
		end

		-- Common on_attach function for all LSPs
		local on_attach = function(client, bufnr)
			-- Disable automatic diagnostics on insert
			client.server_capabilities.documentFormattingProvider = false
			client.server_capabilities.documentRangeFormattingProvider = false

			-- Format on save (skip if file is too large and LSP is disabled)
			vim.api.nvim_create_autocmd("BufWritePre", {
				buffer = bufnr,
				callback = function()
					local has_formatting_client = false
					for _, attached_client in ipairs(vim.lsp.get_active_clients({ bufnr = bufnr })) do
						if attached_client.server_capabilities.documentFormattingProvider then
							has_formatting_client = true
							break
						end
					end
					
					if has_formatting_client then
						vim.lsp.buf.format({ async = false })
					end
				end,
			})
		end

		mason_lspconfig.setup_handlers({
			function(server_name)
				-- https://github.com/neovim/nvim-lspconfig/pull/3232
				-- server_name = server_name == "tsserver" and "ts_ls" or server_name

				lspconfig[server_name].setup({
					capabilities = capabilities,
					on_attach = on_attach,
					flags = {
						debounce_text_changes = 350,
					},
				})
			end,

			-- ["gdscript"] = function()
			-- end,

			["basedpyright"] = function()
				local python_root_files = {
					"WORKSPACE", -- added for Bazel; items below are from default config
					"pyproject.toml",
					"setup.py",
					"setup.cfg",
					"requirements.txt",
					"Pipfile",
				}

				local site_packages_path = ""
				local python_install_path = ""
				if vim.fn.has("win32") == 1 then
					python_install_path = vim.fn.exepath("python")
					local python_directory = python_install_path:match("(.*)\\[^\\]*$")
					site_packages_path = python_directory .. "\\lib\\site-packages"
				else
					python_install_path = vim.fn.exepath("python3")
				end

				lspconfig["basedpyright"].setup({
					filetypes = { "python", ".py" },

					root_dir = function(fname)
						table.unpack = table.unpack or unpack
						return util.root_pattern(table.unpack(python_root_files))(fname)
							or util.find_git_ancestor(fname)
							or util.path.dirname(fname)
					end,
					settings = {

						basedpyright = {
							analysis = {
								diagnosticMode = "openFilesOnly",
								typeCheckingMode = "basic",
								autoSearchPaths = true,
								extraPaths = { site_packages_path },
								useLibraryCodeForTypes = true,
								diagnosticSeverityOverrides = {
									["reportOperatorIssue"] = "none",
									["reportOptionalSubscript"] = "none",
									["reportOptionalIterable"] = "none",
									["reportArgumentType"] = "none",
									["reportIndexIssue"] = "none",
									["reportGeneralTypeIssues"] = "none",
									["reportAssignmentType"] = "none",
									["reportOptionalOperand"] = "none",
									["reportAttributeAccessIssue"] = "none",
									["reportOptionalMemberAccess"] = "none",
									["reportCallIssue"] = "none",
									["reportUnusedImport"] = "none",
									["reportUnusedParameter"] = "none",
									["reportUnusedFunction"] = "none",
									["reportUnusedVariable"] = "none",
									["reportPrivateImportUsage"] = "none",
								},
							},
						},
					},
				})
			end,

			["mesonlsp"] = function()
				lspconfig["mesonlsp"].setup({
					filetypes = {
						".swift",
						"swift",
					},
					capabilities = capabilities,
					root_dir = util.root_pattern("meson.build", "meson_options.txt", "meson.options", ".git"),
					-- cmd = { bin_path .. "typescript-language-server.cmd" },
				})
			end,

			["vtsls"] = function()
				lspconfig["vtsls"].setup({
					-- capabilities = capabilities,
					root_dir = util.root_pattern("package.json", ".git") or vim.fn.getcwd(),
					-- cmd = { bin_path .. "typescript-language-server.cmd" },
				})
			end,

			["omnisharp"] = function()
				lspconfig["omnisharp"].setup({
					filetypes = {
						"cs",
						"csharp",
						"c_sharp",
					},
					-- capabilities = capabilities,
					root_dir = util.root_pattern("package.json")
						or ".git"
						or util.root_pattern("csproj")
						or vim.fn.getcwd(),
					autoformat = false,
				})
			end,

			["tailwindcss"] = function()
				lspconfig["tailwindcss"].setup({
					filetypes = {
						"css",
						"typescriptreact",
						"typescript",
						"javascriptreact",
						"javascript",
						"sass",
						"templ",
						"scss",
						"less",
						"liquid",
						"svelte",
					},
					-- capabilities = capabilities,
					root_dir = util.root_pattern("tailwind.config.js", "package.json") or vim.fn.getcwd(),
					autoformat = false,
					settings = {
						tailwindCSS = {
							includeLanguages = {
								templ = "html",
							},
							experimental = {
								classRegex = {
									[[class= "([^"]*)]],
									[[class: "([^"]*)]],
								},
							},
						},
					},
					-- cmd = { bin_path .. "tailwindcss-language-server.cmd" },
				})
			end,

			["gopls"] = function()
				lspconfig["gopls"].setup({
					filetypes = { "go" },
					settings = {
						gopls = {
							analyses = {
								modernize = false,
								unusedparams = false,
								unusedwrite = false,
								errcheck = false,
								unusedfunc = false,
								unused = false,
							},
						},
					},
					-- capabilities = capabilities,
				})
			end,

			["clangd"] = function()
				lspconfig["clangd"].setup({
					capabilities = capabilities,
					on_attach = on_attach,
					flags = {
						debounce_text_changes = 350,
					},
					cmd = {
						"clangd",
						"--clang-tidy=false",
						-- Mason's universal macOS build defaults to an arm64 target, even on
						-- Intel, which breaks x86 intrinsics and #ifdefs. Querying the system
						-- compiler gets the real target. Apple toolchain paths only, since
						-- compile_commands.json picks which matching binary gets executed.
						"--query-driver=/usr/bin/clang*,/usr/bin/c++,/usr/bin/cc,/Library/Developer/CommandLineTools/usr/bin/*,/Applications/Xcode*.app/Contents/Developer/Toolchains/*/usr/bin/*",
					},
				})
			end,

			-- ["phpactor"] = function()
			-- 	lspconfig["phpactor"].setup({
			-- 		filetypes = { "php" },
			-- 		root_dir = function(pattern)
			-- 			local cwd = vim.loop.cwd()
			-- 			local root =
			-- 				util.root_pattern("composer.json", ".git", ".phpactor.json", ".phpactor.yml")(pattern)
			--
			-- 			-- prefer cwd if root is a descendant
			-- 			return util.path.is_descendant(cwd, root) and cwd or root
			-- 		end,
			-- 	})
			-- end,

			["intelephense"] = function()
				lspconfig["intelephense"].setup({
					-- capabilities = capabilities,
					cmd = { "intelephense", "--stdio" },
					priority = 10,
					filetypes = { "php" },
					root_dir = function(pattern)
						local cwd = vim.fn.getcwd()
						local root = util.root_pattern("composer.json", ".git")(pattern)
						return util.path.is_descendant(cwd, root) and cwd or root
					end,
					settings = {
						intelephense = {
							diagnostics = {
								-- undefinedProperties = false,
								unusedSymbols = false,
								undefinedSymbols = false,
								undefinedMethods = false,
								undefinedProperties = false,
								undefinedTypes = false,
							},
							telemetry = {
								enabled = false,
							},
							completion = {
								fullyQualifyGlobalConstantsAndFunctions = false,
							},
							phpdoc = {
								returnVoid = false,
							},
						},
					},
				})
			end,

			["html"] = function()
				lspconfig["html"].setup({
					filetypes = {
						"html",
						"*.tmpl",
						"gotexttmpl",
					},
					-- capabilities = capabilities,
					init_options = {
						embeddedLanguages = {
							css = true,
							javascript = true,
						},
						provideFormatter = true,
					},

					root_dir = util.root_pattern("package.json") or vim.fn.getcwd(),
					autoformat = false,
					priority = 1,
					-- cmd = { bin_path .. "vscode-html-language-server.cmd" },
				})
			end,

			["emmet_ls"] = function()
				-- configure emmet language server
				lspconfig["emmet_ls"].setup({
					-- capabilities = capabilities,
					filetypes = {
						"html",
						"templ",
						"typescriptreact",
						"typescript",
						"javascriptreact",
						"javascript",
						"css",
						"sass",
						"scss",
						"less",
						"svelte",
						"liquid",
					},
				})
			end,

			["lua_ls"] = function()
				-- configure lua server (with special settings)
				lspconfig["lua_ls"].setup({
					-- capabilities = capabilities,
					settings = {
						Lua = {
							-- make the language server recognize "vim" global
							diagnostics = {
								globals = { "vim", "MiniMap" },
								disable = { "incomplete-signature-doc", "missing-fields" },
							},
							workspace = {
								-- Make the server aware of Neovim runtime files
								library = {
									"${3rd}/luv/library",
									vim.env.VIMRUNTIME,
									vim.api.nvim_get_runtime_file("", true),
									vim.fn.expand("$VIMRUNTIME/lua"),
									vim.fn.expand("$VIMRUNTIME/lua/vim/lsp"),
									vim.fn.stdpath("data") .. "/lazy/ui/nvchad_types",
									vim.fn.stdpath("data") .. "/lazy/lazy.nvim/lua/lazy",
								},
							},
							-- Do not send telemetry data containing a randomized but unique identifier
							telemetry = {
								enable = false,
							},
							-- completion = {
							-- 	callSnippet = "Replace",
							-- },
						},
					},
				})
			end,
		})

		-- Kotlin: JetBrains' kotlin-lsp (Mason package `kotlin-lsp`, linked as
		-- `intellij-server`). Replaces fwcd's kotlin-language-server, which is
		-- unmaintained, bundles an old Kotlin compiler and breaks on Gradle's
		-- configuration cache. This nvim-lspconfig predates a built-in
		-- kotlin_lsp config and mason-lspconfig has no mapping for it, so it's
		-- registered here. settings.gradle* comes first so a module's own
		-- build.gradle.kts doesn't become the root.
		local configs = require("lspconfig.configs")
		if not configs.kotlin_lsp then
			configs.kotlin_lsp = {
				default_config = {
					cmd = { "intellij-server", "--stdio" },
					filetypes = { "kotlin" },
					root_dir = util.root_pattern(
						"settings.gradle.kts",
						"settings.gradle",
						"build.gradle.kts",
						"build.gradle",
						"pom.xml",
						".git"
					),
					single_file_support = true,
				},
			}
		end
		-- kotlin-lsp warns "Couldn't resolve some dependencies" for each Android
		-- library module's build/intermediates/full_jar/.../full.jar until
		-- `createFullJarDebug` has run. Those jars aren't needed: its Gradle
		-- import maps each one to the module's own sources too (a module
		-- dependency), so code from other modules resolves from source, and a
		-- built jar only adds a copy that goes stale. Drop those entries and
		-- show whatever else the warning names.
		local function drop_full_jar_warnings(err, result, ctx, config)
			local prefix = "Couldn't resolve some dependencies: "
			local message = result and result.message
			if type(message) == "string" and message:sub(1, #prefix) == prefix then
				local kept = {}
				for entry in (message:sub(#prefix + 1) .. ", "):gmatch("(.-), ") do
					if not entry:find("/build/intermediates/full_jar/", 1, true) then
						table.insert(kept, entry)
					end
				end
				if #kept == 0 then
					return
				end
				result = vim.tbl_extend("force", result, { message = prefix .. table.concat(kept, ", ") })
			end
			return vim.lsp.handlers["window/showMessage"](err, result, ctx, config)
		end
		-- kotlin-lsp points definitions in libraries at URIs like
		-- jar:///…/kotlinx-coroutines-core-jvm-1.9.0.jar!/kotlinx/coroutines/Dispatchers.class.
		-- Neovim can't read those, so `gd` opened an empty buffer and the jump
		-- failed with "Cursor position outside buffer". Fill the buffer from the
		-- server's `decompile` command (URI in, { code, language } out); its
		-- lines match the ranges the server sends. nofile goes before filetype
		-- so lspconfig doesn't try to attach to the decompiled view.
		vim.api.nvim_create_autocmd("BufReadCmd", {
			group = vim.api.nvim_create_augroup("RadiaKotlinJarUri", { clear = true }),
			pattern = "jar:///*",
			callback = function(args)
				local uri = vim.api.nvim_buf_get_name(args.buf)
				local client = vim.lsp.get_clients({ name = "kotlin_lsp" })[1]
				if not client then
					vim.notify("kotlin_lsp isn't running, can't open " .. uri, vim.log.levels.WARN)
					return
				end
				local resp, err = client.request_sync(
					"workspace/executeCommand",
					{ command = "decompile", arguments = { uri } },
					10000,
					args.buf
				)
				local result = resp and resp.result
				if type(result) ~= "table" or type(result.code) ~= "string" then
					local reason = err or (resp and resp.err and resp.err.message) or "no code returned"
					vim.notify("kotlin-lsp couldn't decompile " .. uri .. ": " .. tostring(reason), vim.log.levels.WARN)
					return
				end
				local lines = vim.split(result.code:gsub("\r?\n$", ""), "\r?\n")
				vim.bo[args.buf].buftype = "nofile"
				vim.bo[args.buf].swapfile = false
				vim.api.nvim_buf_set_lines(args.buf, 0, -1, false, lines)
				vim.bo[args.buf].modifiable = false
				vim.bo[args.buf].readonly = true
				vim.bo[args.buf].filetype = result.language or "kotlin"
			end,
		})
		lspconfig["kotlin_lsp"].setup({
			capabilities = capabilities,
			handlers = { ["window/showMessage"] = drop_full_jar_warnings },
			on_attach = function(client, bufnr)
				on_attach(client, bufnr)
				-- kotlin-lsp uses pull diagnostics, and nvim 0.10 only pulls on
				-- open/change. The server never asks for a refresh, so diagnostics
				-- pulled while it is still importing Gradle stay empty, and
				-- edits in other files don't show here. Re-pull when the
				-- buffer is entered or goes idle. pcall: _refresh is private API.
				vim.api.nvim_create_autocmd({ "BufEnter", "CursorHold" }, {
					group = vim.api.nvim_create_augroup("RadiaKotlinLspPull" .. bufnr, { clear = true }),
					buffer = bufnr,
					callback = function()
						pcall(vim.lsp.util._refresh, "textDocument/diagnostic", {
							bufnr = bufnr,
							client_id = client.id,
						})
					end,
				})
			end,
		})

		-- this is for godot, cause we use another server
		local port = os.getenv("GDScript_Port") or "6005"
		local cmd = vim.lsp.rpc.connect("127.0.0.1", tonumber(port))
		lspconfig["gdscript"].setup({
			root_dir = util.root_pattern("project.godot", ".git"),
			filetypes = { "gd", "gdscript", "gdscript3" },
			-- name = "godot",
			cmd = cmd,
		})
	end,
}
