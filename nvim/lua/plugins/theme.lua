vim.pack.add({
  "https://github.com/ellisonleao/gruvbox.nvim"
})

require("gruvbox").setup()
vim.cmd.colorscheme("gruvbox")

-- Make tab pages easier to distinguish in the tabline.
vim.o.showtabline = 2
vim.api.nvim_set_hl(0, "TabLineSel", { fg = "#ebdbb2", bg = "#3c3836", bold = true })
vim.api.nvim_set_hl(0, "TabLine", { fg = "#a89984", bg = "#282828" })
vim.api.nvim_set_hl(0, "TabLineSep", { fg = "#665c54", bg = "#282828" })
vim.o.tabline = "%!v:lua.TabLineWithSeparators()"

function _G.TabLineWithSeparators()
    local tabs = {}
    local current = vim.api.nvim_get_current_tabpage()
    for number, tab in ipairs(vim.api.nvim_list_tabpages()) do
        local win = vim.api.nvim_tabpage_get_win(tab)
        local buffer = vim.api.nvim_win_get_buf(win)
        local name = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(buffer), ":t")
        if name == "" then name = "Tab " .. number end
        tabs[#tabs + 1] = (tab == current and "%#TabLineSel#" or "%#TabLine#") .. " " .. number .. " " .. name .. " "
    end
    return table.concat(tabs, "%#TabLineSep#│") .. "%#TabLineFill#%T"
end
