vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

local map = vim.keymap.set
map("i", "jk", "<Esc>", { noremap = true })
map("n", "<Tab>", "gt")
map("n", "<S-Tab>", "gT")
map("n", "<Esc>", "<cmd>nohlsearch<CR>")
map("n", "<leader>f", function()
    vim.cmd.packadd("snacks.nvim")
    local actions = require("snacks.picker.actions")
    require("snacks").picker.files({
        confirm = function(picker, item)
            local path = require("snacks.picker.util").path(item)
            if path then
                path = vim.fn.fnamemodify(path, ":p")
                local buf = vim.fn.bufnr(path)
                if buf > 0 then
                    for _, win in ipairs(vim.fn.win_findbuf(buf)) do
                        if vim.api.nvim_win_is_valid(win)
                            and vim.api.nvim_win_get_config(win).relative == "" then
                            picker:close()
                            vim.api.nvim_set_current_tabpage(vim.api.nvim_win_get_tabpage(win))
                            vim.api.nvim_set_current_win(win)
                            if item.pos and item.pos[1] > 0 then
                                vim.api.nvim_win_set_cursor(win, { item.pos[1], item.pos[2] })
                            end
                            return
                        end
                    end
                end
            end
            actions.jump(picker, item, { cmd = "tab" })
        end,
    })
end, { desc = "Find files in new tab" })
