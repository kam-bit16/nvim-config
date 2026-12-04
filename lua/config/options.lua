-- Display numbers on left side of editor and add colour support
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.termguicolors = true
vim.opt.statuscolumn = "%s %{v:relnum} %{v:lnum}"

