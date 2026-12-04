return {
    {
        "stevearc/conform.nvim",
        lazy = false,
        opts = {
            -- User must ensure these formatters are installed, of course
            formatters_by_ft = {
                lua = { "stylua" },
                python = { "ruff_organize_imports", "ruff_format" },
            },
            formatters = {
                stylua = {
                    prepend_args = { "--indent-type", "Spaces", "--indent-width", "4" },
                },
            },
            format_on_save = {
                timeout_ms = 500,
            },
        },
    },
}
