-- Make <Space> the leader key. Used for short cuts and such.
vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

-- Displays numbers on left side of editor, and enables colour support.
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.termguicolors = true
vim.opt.statuscolumn = "%s %{v:relnum} %{v:lnum}"

-- Use spaces instead of tabs (4 spaces ~ 1 tab)
vim.opt.expandtab = true
vim.opt.shiftwidth = 4
vim.opt.tabstop = 4

-- Detect language and enable syntax highlighting
vim.cmd("filetype plugin indent on")
vim.cmd("syntax enable")

-- Bootstrap lazy.nvim
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
	local lazyrepo = "https://github.com/folke/lazy.nvim.git"
	local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
	if vim.v.shell_error ~= 0 then
		vim.api.nvim_echo({
			{ "Failed to clone lazy.nvim:\n", "ErrorMsg" },
			{ out, "WarningMsg" },
			{ "\nPress any key to exit..." },
		}, true, {})
		vim.fn.getchar()
		os.exit(1)
	end
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
	{
		"Mofiqul/vscode.nvim",
		lazy = false,
		priority = 1000,
		config = function()
			vim.o.background = "dark"
			require("vscode").setup({
				transparent = false,
				italic_comments = true,
				italic_inlayhints = true,
				terminal_colors = true,
				disabled_nvimtree_bg = false,
			})
			vim.cmd.colorscheme("vscode")
		end,
	},
	{
		"nvim-tree/nvim-tree.lua",
		lazy = false,
		config = function()
			local api = require("nvim-tree.api")
			require("nvim-tree").setup({})

			vim.keymap.set("n", "<leader>e", "<cmd>NvimTreeToggle<CR>", { desc = "Open or close directory tree" })
			vim.keymap.set("n", "<leader>pa", api.fs.copy.absolute_path, { desc = "Copy absolute path" })
		end,
	},

	{
		"L3MON4D3/LuaSnip",
		version = "v2.*",
		lazy = false,
		config = function()
			local ls = require("luasnip")

			ls.add_snippets("python", {
				ls.snippet("def", {
					ls.text_node("def "),
					ls.insert_node(1, "function_name"),
					ls.text_node("("),
					ls.insert_node(2),
					ls.text_node(")"),
					ls.insert_node(0),
				}),
			})

			vim.keymap.set({ "i", "s" }, "<C-k>", function()
				if ls.expand_or_jumpable() then
					ls.expand_or_jump()
				end
			end, { desc = "Expand snippet or move forward" })

			vim.keymap.set({ "i", "s" }, "<C-j>", function()
				if ls.jumpable(-1) then
					ls.jump(-1)
				end
			end, { desc = "Move backward in snippet" })
		end,
	},

	{
		"saghen/blink.cmp",
		lazy = false,
		version = "1.*",

		dependencies = {
			"L3MON4D3/LuaSnip",
		},
		-- preset = "enter" is sometimes annoying, as you
		-- must use shift + enter to not use the selection at EOL
		opts = {
			keymap = {
				preset = "default",
			},
			snippets = {
				preset = "luasnip",
			},
			sources = {
				default = {
					"lsp",
					"path",
					"snippets",
					"buffer",
				},
			},
			fuzzy = {
				implementation = "prefer_rust_with_warning",
			},
			completion = {
				documentation = {
					auto_show = false,
				},
			},
		},

		opts_extend = {
			"sources.default",
		},
	},
	install = { colorscheme = { "habamax" } },
	checker = { enabled = true },
})
-- For some reason nvim was not finding lua and markdown parsers
-- This adds the path with them manually.
vim.opt.runtimepath:append("/usr/lib/nvim")

local function find_python_root(filename)
	local marker = vim.fs.find({
		"pyrefly.toml",
		"pyproject.toml",
		"setup.py",
		"setup.cfg",
		"requirements.txt",
		".git",
	}, {
		path = filename,
		upward = true,
	})[1]

	if marker then
		return vim.fs.dirname(marker)
	end

	return vim.fs.dirname(marker)
end

-- For showing LSP errors/warnings while in insert mode
-- Kind of annoying sometimes...
-- vim.diagnostic.config({update_in_insert = true})

vim.api.nvim_create_autocmd("FileType", {
	pattern = "python",

	callback = function(args)
		local filename = vim.api.nvim_buf_get_name(args.buf)

		if filename == "" then
			filename = vim.fn.getcwd()
		end

		vim.lsp.start({
			name = "pyrefly",
			cmd = { "pyrefly", "lsp" },
			root_dir = find_python_root(filename),
			capabilities = require("blink.cmp").get_lsp_capabilities(),
		})
	end,
})

-- LSP shortcuts
vim.keymap.set("n", "gd", vim.lsp.buf.definition, { desc = "Go to definition" })

vim.keymap.set("n", "gr", vim.lsp.buf.references, { desc = "Find references" })

vim.keymap.set("n", "K", vim.lsp.buf.hover, { desc = "Show documentation" })

-- Attempting to have persistent LSP signature panel

local signature_panel = {
	buf = nil,
	win = nil,
	source_buf = nil,
	timer = nil,
	ns = vim.api.nvim_create_namespace("signature_panel"),
}

local function signature_documentation(doc)
	if type(doc) == "string" then
		return doc
	end

	if type(doc) == "table" and doc.value then
		return doc.value
	end

	return nil
end

local function update_signature_panel()
	-- Don't do anything if the panel isn't open.
	if not signature_panel.win or not vim.api.nvim_win_is_valid(signature_panel.win) then
		return
	end

	local buf = signature_panel.source_buf

	if not buf or not vim.api.nvim_buf_is_valid(buf) then
		return
	end

	local clients = vim.lsp.get_clients({
		bufnr = buf,
		method = "textDocument/signatureHelp",
	})

	if #clients == 0 then
		return
	end

	local client = clients[1]

	local params = vim.lsp.util.make_position_params(0, client.offset_encoding)

	client.request("textDocument/signatureHelp", params, function(err, result)
		if err or not result or not result.signatures then
			return
		end

		local signature = result.signatures[(result.activeSignature or 0) + 1]

		if not signature then
			return
		end

		vim.schedule(function()
			if not vim.api.nvim_buf_is_valid(signature_panel.buf) then
				return
			end

			local lines = {
				signature.label,
				"",
			}

			local active = signature.activeParameter or result.activeParameter or 0

			local parameter = signature.parameters and signature.parameters[active + 1]

			local parameter_line = nil

			if parameter then
				local label = parameter.label

				if type(label) == "string" then
					parameter_line = label
				elseif type(label) == "table" then
					parameter_line = signature.label:sub(label[1] + 1, label[2])
				end

				if parameter_line then
					table.insert(lines, parameter_line)
				end

				local doc = signature_documentation(parameter.documentation)

				if doc then
					vim.list_extend(lines, vim.split(doc, "\n", { plain = true }))
				end
			end

			-- Function documentation
			local function_doc = signature_documentation(signature.documentation)

			if function_doc then
				table.insert(lines, "")
				vim.list_extend(lines, vim.split(function_doc, "\n", { plain = true }))
			end

			vim.bo[signature_panel.buf].modifiable = true
			vim.api.nvim_buf_set_lines(signature_panel.buf, 0, -1, false, lines)
			vim.bo[signature_panel.buf].modifiable = false

			-- Highlight the current parameter inside the signature.
			vim.api.nvim_buf_clear_namespace(signature_panel.buf, signature_panel.ns, 0, -1)

			if parameter then
				local start_col
				local end_col

				if type(parameter.label) == "table" then
					start_col = parameter.label[1]
					end_col = parameter.label[2]
				elseif type(parameter.label) == "string" then
					local start_pos, end_pos = signature.label:find(parameter.label, 1, true)

					if start_pos then
						start_col = start_pos - 1
						end_col = end_pos
					end
				end

				if start_col and end_col then
					vim.api.nvim_buf_add_highlight(
						signature_panel.buf,
						signature_panel.ns,
						"Search",
						0,
						start_col,
						end_col
					)
				end
			end
		end)
	end, buf)
end

local function toggle_signature_panel()
	-- Close it if it already exists.
	if signature_panel.win and vim.api.nvim_win_is_valid(signature_panel.win) then
		vim.api.nvim_win_close(signature_panel.win, true)
		signature_panel.win = nil
		return
	end

	-- Remember the buffer we're actually editing.
	signature_panel.source_buf = vim.api.nvim_get_current_buf()

	-- Create the scratch buffer once.
	if not signature_panel.buf or not vim.api.nvim_buf_is_valid(signature_panel.buf) then
		signature_panel.buf = vim.api.nvim_create_buf(false, true)

		vim.bo[signature_panel.buf].bufhidden = "hide"
		vim.bo[signature_panel.buf].filetype = "markdown"
	end

	-- Open a small horizontal split.
	vim.cmd("botright 6split")

	signature_panel.win = vim.api.nvim_get_current_win()

	vim.api.nvim_win_set_buf(signature_panel.win, signature_panel.buf)

	vim.wo[signature_panel.win].number = false
	vim.wo[signature_panel.win].relativenumber = false
	vim.wo[signature_panel.win].signcolumn = "no"
	vim.wo[signature_panel.win].wrap = true

	-- Return to the source window.
	vim.cmd("wincmd p")

	update_signature_panel()
end

vim.keymap.set("n", "<leader>s", toggle_signature_panel, { desc = "Toggle signature panel" })

vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI", "TextChangedI" }, {
	callback = function()
		if not signature_panel.win or not vim.api.nvim_win_is_valid(signature_panel.win) then
			return
		end

		signature_panel.source_buf = vim.api.nvim_get_current_buf()

		-- Debounce the LSP request slightly.
		if signature_panel.timer then
			signature_panel.timer:stop()
		end

		signature_panel.timer = vim.defer_fn(function()
			update_signature_panel()
		end, 100)
	end,
})

