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
