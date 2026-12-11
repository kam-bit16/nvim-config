return {
    {
        "ray-x/lsp_signature.nvim",
        event = "InsertEnter",
        opts = {
            hint_enable = false,
            bind = true,
            floating_window = true,
            -- fix_pos = true,
            -- Pin floating window to bottom of editor window
            -- floating_window_off_y = function()
            --    return vim.fn.winheight(0) - vim.fn.winline() - 3
            -- end,

            -- toggle_key = "<C-k>",
        },
    },
}
