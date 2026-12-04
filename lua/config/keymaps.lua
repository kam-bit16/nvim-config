-- Shorter keymap for navigating between windows
-- This conflicts with vimtex Table of Contents due to toggle switch for labels though...
-- Still, I think worth it.
vim.keymap.set("n", "H", "<C-w>h", { silent = true })
vim.keymap.set("n", "L", "<C-w>l", { silent = true })

-- Custom function for handling closing chars
-- Decides when to skip or write them, depending on context.
local function close_or_skip(char)
    return function()
        local cursor = vim.api.nvim_win_get_cursor(0)
        local col = cursor[2]
        local line = vim.api.nvim_get_current_line()
        local next_char = line:sub(col + 1, col + 1)

        if next_char == char then
            return "<Right>"
        end

        return char
    end
end

for _, char in ipairs({ ")", "]", "}", ">" }) do
    vim.keymap.set("i", char, close_or_skip(char), {
        expr = true,
        replace_keycodes = true,
        noremap = true,
        silent = true,
        desc = "Insert or skip " .. char,
    })
end
