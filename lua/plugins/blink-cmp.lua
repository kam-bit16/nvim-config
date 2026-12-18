return {
    {
        "saghen/blink.cmp",
        lazy = false,
        version = "1.*",

        dependencies = {
            "L3MON4D3/LuaSnip",
        },

        opts = {
            keymap = {
                preset = "super-tab",
            },
            snippets = {
                preset = "luasnip",
            },
            sources = {
                default = {
                    "lsp",
                    "path",
                    "snippets",
                    "buffer",
                },
            },
            fuzzy = {
                implementation = "prefer_rust_with_warning",
            },
            completion = {
                documentation = {
                    auto_show = false,
                },
            },
        },
        opts_extend = {
            "sources.default",
        },
    },
}
