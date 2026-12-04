return { 
    {
        "nvim-tree/nvim-tree.lua",
        lazy = false,
        config = function()
            local api = require("nvim-tree.api")
            require("nvim-tree").setup({
                on_attach = function(bufnr)
                    api.map.on_attach.default(bufnr)

                    -- Remove local mappings so that global H/L work for changing windows
                    vim.keymap.del("n", "H", { buffer = bufnr })
                    vim.keymap.del("n", "L", { buffer = bufnr })

                    -- Make new keymaps for the deleted ones
                    vim.keymap.set("n", "<C-h>", api.tree.toggle_hidden_filter, { buffer = bufnr })
                    vim.keymap.set("n", "<C-l>", api.node.open.toggle_group_empty, { buffer = bufnr })
                end,
            })
            vim.keymap.set("n", "<leader>e", "<cmd>NvimTreeToggle<CR>", { desc = "Open or close directory tree" })
            vim.keymap.set("n", "<leader>pa", api.fs.copy.absolute_path, { desc = "Copy absolute path" })
        end,
    },
}
