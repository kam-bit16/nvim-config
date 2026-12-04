return {
    {
        "L3MON4D3/LuaSnip",
        version = "v2.*",
        lazy = false,
        config = function()
            local ls = require("luasnip")
            local extras = require("luasnip.extras")

            ls.config.setup({
                enable_autosnippets = true,
                update_events = "TextChanged,TextChangedI",
            })

            ls.add_snippets("python", {
                ls.snippet({
                    trig = "#def ",
                    snippetType = "autosnippet",
                }, {
                    ls.text_node("def "),
                    ls.insert_node(1, "function_name"),
                    ls.text_node("("),
                    ls.insert_node(2),
                    ls.text_node(")"),
                    ls.insert_node(0),
                }),
            })

            ls.add_snippets("tex", {
                ls.snippet({
                    trig = "\\beg ",
                    snippetType = "autosnippet",
                }, {
                    ls.text_node("\\begin{"),
                    ls.insert_node(1, "environment_name"),
                    ls.text_node({ "}", "" }), -- { "", "" } makes a new line
                    ls.text_node("\t"),
                    ls.insert_node(0),
                    ls.text_node({ "", "\\end{" }),
                    extras.rep(1),
                    ls.text_node("}"),
                }),
            })

            vim.keymap.set({ "i", "s" }, "<C-k>", function()
                if ls.expand_or_jumpable() then
                    ls.expand_or_jump()
                end
            end, { desc = "Expand snippet or move forward " })

            vim.keymap.set({ "i", "s" }, "<C-j>", function()
                if ls.jumpable(-1) then
                    ls.jump(-1)
                end
            end, { desc = "Move backward in snippet" })
        end,
    },
}
