return {
    {
        "stevearc/conform.nvim",
        lazy = false,
        opts = {
            -- User must ensure these formatters are installed, of course
            formatters_by_ft = {
                lua = {"stylua"},
                python = {"ruff_organize_imports", "ruff_format"},
            },
            format_on_save = {
                timeout_ms = 500,
            },
        },
    },
}
