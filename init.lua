-- Make <Space> the leader key. Local leader key is `\`
vim.g.mapleader = " "
vim.g.maplocalleader = "\\"
vim.g.python_indent = { open_paren = "shiftwidth()" }

-- Load configurations
require("config.options")
require("config.keymaps")
require("config.autocmds")

-- Bootstrap lazy.nvim and load plugins
require("config.lazy")
require("config.runtime")

require("lsp.pyrefly")
require("lsp.keymaps")
