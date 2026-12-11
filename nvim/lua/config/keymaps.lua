vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

local map = vim.keymap.set
map("i", "jk", "<Esc>", { noremap = true })
map("n", "<Tab>", "gt")
map("n", "<S-Tab>", "gT")
map("n", "<Esc>", "<cmd>nohlsearch<CR>")
map("n", "<leader>f", function()
    vim.cmd.packadd("snacks.nvim")
    require("snacks").picker.files({ confirm = "edit_tab" })
end, { desc = "Find files in new tab" })
