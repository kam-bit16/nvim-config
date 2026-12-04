local is_legacy_nvim = vim.fn.has("nvim-0.12") == 0

local languages = {
    "bash",
    "c",
    "css",
    "cpp",
    "fortran",
    "html",
    "javascript",
    "json",
    "lua",
    "markdown",
    "matlab",
    "python",
    "rust",
    "scss",
    "vim",
    "yaml",
}

if is_legacy_nvim then
    return {
        "nvim-treesitter/nvim-treesitter",
        -- Must use backwards compatible branch when using Neovim from apt on Debian
        branch = "master",
        lazy = false,
        build = ":TSUpdate",
        main = "nvim-treesitter.configs",
        opts = {
            ensure_installed = languages,
            auto_install = false,
            highlight = { enable = true },
        },
    }
end

-- Make sure tree-sitter-cli is installed! Otherwise this won't work.
-- Best to install/compile using `cargo`, rust's package manager.
return {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
    config = function()
        require("nvim-treesitter").install(languages)
        vim.api.nvim_create_autocmd("FileType", {
            callback = function()
                pcall(vim.treesitter.start)
            end,
        })
    end,
}
