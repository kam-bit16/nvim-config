return {

    "quarto-dev/quarto-nvim",
    dependencies = { "jmbuhr/otter.nvim", "nvim-treesitter/nvim-treesitter" },
    -- Tell it where to find .venv for Python
    config = function()
        vim.api.nvim_create_autocmd("FileType", {
            pattern = "quarto",
            callback = function(args)
                local venv = vim.fs.find(
                    ".venv",
                    { path = vim.api.nvim_buf_get_name(args.buf), upward = true, type = "directory" }
                )[1]
                -- QUARTO_PYTHON is used by quarto for the python path.
                if venv then
                    local is_windows = vim.fn.has("win32") == 1
                    local python_bin = is_windows and "Scripts/python.exe" or "bin/python"
                    vim.env.QUARTO_PYTHON = vim.fs.joinpath(venv, python_bin)
                end

                require("otter").activate()
            end,
        })
    end,
}
