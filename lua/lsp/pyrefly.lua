local function find_python_root(filename)
    local marker = vim.fs.find({
        "pyrefly.toml",
        "pyproject.toml",
        "setup.py",
        "setup.cfg",
        "requirements.txt",
        ".git",
    }, {
        path = filename,
        upward = true,
    })[1]

    if marker then
        return vim.fs.dirname(marker)
    end

    return vim.fs.dirname(marker)
end

-- Activate pyrefly for python files
vim.api.nvim_create_autocmd("FileType", {
    pattern = "python",
    callback = function(args)
        local filename = vim.api.nvim_buf_get_name(args.buf)
        if filename == "" then
            filename = vim.fn.getcwd()
        end

        vim.lsp.start({
            name = "pyrefly",
            cmd = { "pyrefly", "lsp" },
            root_dir = find_python_root(filename),
            capabilities = require("blink.cmp").get_lsp_capabilities(),
        })
    end,
})

vim.diagnostic.config({ virtual_text = true })
