return {
    "lervag/vimtex",
    lazy = false,
    tag = "v2.15",
    -- Need `zathura` pdf viewer installed
    init = function()
        if vim.fn.executable("zathura") == 1 then
            vim.g.vimtex_view_method = "zathura"
        end
    end,
}
