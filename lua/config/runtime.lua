-- nvim was not finding lua and markdown parsers.
-- This adds them manually. Obviously for linux
vim.opt.runtimepath:append("/usr/lib/nvim")

vim.cmd("colorscheme tokyonight")
