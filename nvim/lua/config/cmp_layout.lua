-- nvim-cmp only places documentation to the left or right. Keep its
-- renderer and scrolling, but lay out the two bordered windows as a stack.
return function(cmp)
  local view = cmp.core.view
  local menu = view.custom_entries_view.entries_win
  local docs = view.docs_view
  local api = require("cmp.utils.api")
  local window = require("cmp.utils.window")
  local docs_view = require("cmp.view.docs_view")
  local border = 2 -- top and bottom, or left and right
  local doc_space = 0

  function menu:set_style(style)
    local cursor = api.get_screen_cursor()[1]
    local above = cursor - 1
    local below = vim.o.lines - math.max(1, vim.o.cmdheight) - cursor
    local max_docs = cmp.get_config().window.documentation.max_height
    local needed = style.height + border + max_docs
    local use_above = below < needed and above > below
    local space = use_above and above or below

    -- Leave room for at least one line of text in each window when possible.
    local min_docs = space >= 2 * (border + 1) and border + 1 or 0
    style.height = math.max(1, math.min(style.height, space - border - min_docs))
    local menu_height = style.height + border
    doc_space = math.max(0, math.min(max_docs, space - menu_height))
    style.row = use_above and math.max(0, above - menu_height - doc_space) or cursor
    style.width = math.min(style.width, vim.o.columns - border)
    style.col = math.max(0, math.min(style.col, vim.o.columns - style.width - border))
    -- Don't leave the previous documentation behind while the LSP resolves.
    if docs:visible() and (style.row ~= self.style.row or style.col ~= self.style.col
        or style.height ~= self.style.height) then
      docs:close()
    end
    window.set_style(self, style)
  end

  function docs:open(entry, info)
    if not info or doc_space <= border then
      return self:close()
    end
    -- A zero-width anchor gives cmp the full screen width for Markdown.
    docs_view.open(self, entry, { row = info.row + info.height, col = 0, width = 0 })
  end

  function docs.window:set_style(style)
    style.col = math.min(menu.style.col, vim.o.columns - style.width - border)
    style.height = math.min(style.height, doc_space - border)
    window.set_style(self, style)
  end
end
