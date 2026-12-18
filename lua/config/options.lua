-- Display numbers on left side of editor and add colour support
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.termguicolors = true
vim.opt.statuscolumn = "%s %{v:relnum} %{v:lnum}"

-- Use spaces instead of tabs always!
vim.opt.expandtab = true
vim.opt.shiftwidth = 4
vim.opt.tabstop = 4
vim.opt.softtabstop = 4

-- Keep cursor centered
vim.opt.scrolloff = 999

-- Sync to system clipboard (`+` register)
-- If `wayland` display protocol, make sure `wl-clipboard` is installed
vim.opt.clipboard = "unnamedplus"

-- Detect language and enable syntax highlighting
vim.cmd("filetype plugin indent on")
vim.cmd("syntax enable")
