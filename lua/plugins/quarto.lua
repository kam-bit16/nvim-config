return {

    "quarto-dev/quarto-nvim",
    dependencies = { "jmbuhr/otter.nvim", "nvim-treesitter/nvim-treesitter" },
    config = function()
        -- Work around an Otter bug where is crashes when pyrefly returns string
        local handlers = require("otter.lsp.handlers")
        local method = vim.lsp.protocol.Methods.completionItem_resolve
        local original = handlers[method]

        handlers[method] = function(err, response, ctx)
            if ctx.params and type(ctx.params.data) == "string" then
                ctx.params.data = nil
            end
            return original(err, response, ctx)
        end

        vim.keymap.set("n", "<leader>qp", "<cmd>QuartoPreview<CR>")
        vim.keymap.set("n", "<leader>qcp", "<cmd>QuartoClosePreview<CR>")
        vim.keymap.set("n", "<leader>qr", "<cmd>!quarto render %<CR>")

        -- Tell it where to find .venv dir for Python env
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
