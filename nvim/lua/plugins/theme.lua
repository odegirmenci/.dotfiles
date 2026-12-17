vim.pack.add({
  "https://github.com/ellisonleao/gruvbox.nvim"
})

require("gruvbox").setup()

local tabline = vim.api.nvim_create_augroup("user-tabline", { clear = true })
vim.api.nvim_create_autocmd("ColorScheme", {
    group = tabline,
    pattern = "gruvbox",
    callback = function()
        local function hl(name)
            return vim.api.nvim_get_hl(0, { name = name, link = false })
        end

        local editor = hl("Normal")
        local bar = hl("TabLineFill")
        vim.api.nvim_set_hl(0, "TabLineSel", { fg = editor.fg, bg = editor.bg, bold = true })
        vim.api.nvim_set_hl(0, "TabLine", { fg = hl("GruvboxFg4").fg, bg = bar.bg })
        for group, colors in pairs({ TabLineSel = editor, TabLine = bar }) do
            vim.api.nvim_set_hl(0, group .. "Clean", { fg = hl("GruvboxGreen").fg, bg = colors.bg })
            vim.api.nvim_set_hl(0, group .. "Modified", { fg = hl("GruvboxOrange").fg, bg = colors.bg })
        end
    end,
})
vim.cmd.colorscheme("gruvbox")

vim.api.nvim_create_autocmd("OptionSet", {
    group = tabline,
    pattern = "modified",
    command = "redrawtabline",
})

vim.o.showtabline = 2
vim.o.tabline = "%!v:lua.TabLineWithSeparators()"

function _G.TabLineWithSeparators()
    local tabs = {}
    local current = vim.api.nvim_get_current_tabpage()
    for number, tab in ipairs(vim.api.nvim_list_tabpages()) do
        local win = vim.api.nvim_tabpage_get_win(tab)
        local buffer = vim.api.nvim_win_get_buf(win)
        local name = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(buffer), ":t")
        local group = tab == current and "TabLineSel" or "TabLine"
        local status = ""
        if vim.bo[buffer].buftype == "" then
            if vim.bo[buffer].modified then
                status = "%#" .. group .. "Modified# ●"
            elseif name ~= "" then
                status = "%#" .. group .. "Clean# ✓"
            end
        end
        if name == "" then name = "Tab " .. number end
        tabs[#tabs + 1] = "%#" .. group .. "# " .. number .. " " .. name:gsub("%%", "%%%%") .. status .. " "
    end
    return table.concat(tabs, "%#TabLineFill#│") .. "%#TabLineFill#%T"
end
