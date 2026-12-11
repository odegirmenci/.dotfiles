vim.pack.add({
  "https://github.com/neovim/nvim-lspconfig",
})

local capabilities = require("cmp_nvim_lsp").default_capabilities()

vim.lsp.config("*", {
  capabilities = capabilities,
})

vim.lsp.config("lua_ls", {
  settings = {
    Lua = {
      diagnostics = {
        globals = { "vim" },
      },
      workspace = {
        checkThirdParty = false,
      },
      telemetry = {
        enable = false,
      },
    },
  },
})

vim.lsp.config("rust_analyzer", {
  settings = {
    ["rust-analyzer"] = {
      check = {
        command = "clippy",
      },
      cargo = {
        allFeatures = true,
      },
      procMacro = {
        enable = true,
      },
    },
  },
})

vim.diagnostic.config({
  underline = true,
  virtual_text = { spacing = 2, source = "if_many" },
  signs = true,
  severity_sort = true,
  update_in_insert = false,
})

vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("user-lsp-keymaps", { clear = true }),
  callback = function(event)
    local opts = { buffer = event.buf, silent = true }
    vim.keymap.set("n", "gd", function()
      vim.lsp.buf.definition({
        on_list = function(options)
          local item = options.items and options.items[1]
          if not item then
            return
          end

          vim.cmd("tabnew")
          vim.cmd("edit " .. vim.fn.fnameescape(item.filename))
          vim.api.nvim_win_set_cursor(0, { item.lnum, item.col - 1 })
        end,
      })
    end, opts)
    vim.keymap.set("n", "gD", vim.lsp.buf.declaration, opts)
    vim.keymap.set("n", "gr", vim.lsp.buf.references, opts)
    vim.keymap.set("n", "gi", vim.lsp.buf.implementation, opts)
    vim.keymap.set("n", "K", vim.lsp.buf.hover, opts)
    vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, opts)
    vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, opts)
    vim.keymap.set("n", "[d", vim.diagnostic.goto_prev, opts)
    vim.keymap.set("n", "]d", vim.diagnostic.goto_next, opts)
    vim.keymap.set("n", "<leader>e", vim.diagnostic.open_float, opts)
    vim.keymap.set("n", "<leader>q", vim.diagnostic.setloclist, opts)

    if vim.bo[event.buf].filetype == "rust" then
      vim.lsp.inlay_hint.enable(true, { bufnr = event.buf })
    end
  end,
})

vim.api.nvim_create_autocmd("BufWritePre", {
  group = vim.api.nvim_create_augroup("rust-format-on-save", { clear = true }),
  pattern = "*.rs",
  callback = function(event)
    vim.lsp.buf.format({
      bufnr = event.buf,
      timeout_ms = 3000,
      filter = function(client)
        return client.name == "rust_analyzer"
      end,
    })
  end,
})

-- Neovim 0.12 uses the built-in LSP client. Install the rust-analyzer
-- executable separately (for example: rustup component add rust-analyzer).
vim.lsp.enable({
  "intelephense",
  "rust_analyzer",
  "ts_ls",
  "svelte",
  "html",
  "cssls",
  "jsonls",
  "lua_ls",
  "bashls",
})
