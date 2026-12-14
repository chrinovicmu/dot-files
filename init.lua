vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- bootstrap lazy.nvim, LazyVim and your plugins
require("config.lazy")

vim.opt.guicursor = "n-v-c:block-,i-ci-ve:block-blockwait700-blinkoff400-blinkon250,r-cr:hor20,o:hor50"
vim.opt.clipboard = "unnamedplus"
vim.opt.clipboard = "unnamedplus"
vim.opt.mouse = ""
vim.opt.expandtab = true
vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.softtabstop = 4
vim.opt.list = false
vim.opt.cursorline = true
vim.opt.termguicolors = true

-- Collapse the native command-line row to zero height. noice.nvim (set up in
-- lua/plugins/noice.lua) intercepts cmdline/message rendering, and a lualine
-- component displays the live command text inside the statusline instead, so
-- this row is no longer needed to show ":", "/", or command output.
vim.opt.cmdheight = 0
-- Load the habamax colorscheme first
vim.cmd("colorscheme habamax.nvim")

-- Force every .S file to use the generic 'asm' filetype, so the syntax
-- file in after/syntax/asm.vim is the one Neovim loads for it.
-- BufRead fires when opening an existing file, BufNewFile when creating
-- a new one. 'vim.bo.filetype' sets the filetype of the current buffer.
vim.api.nvim_create_autocmd({ "BufRead", "BufNewFile" }, {
  pattern = "*.S",
  callback = function()
    vim.bo.filetype = "asm"
  end,
})
vim.g.filetype_v = "verilog"

-- Neovim already maps '.sv' and '.svh' to 'systemverilog', so they need no
-- override. The explicit registration below only makes that visible in your
-- config and protects against a plugin claiming those extensions.
-- vim.filetype.add() extends the built-in table; entries here take
-- precedence over the defaults.
vim.filetype.add({
  extension = {
    sv = "systemverilog",
    svh = "systemverilog",
  },
})
require("config.indent_style") -- loads the commands and the autocmd
-- Defer the highlight overrides to ensure they apply AFTER the colorscheme loads
-- vim.defer_fn schedules a function to run after a delay (0ms = next event loop)
-- This ensures our custom highlights are applied AFTER habamax sets its defaults
vim.defer_fn(function()
  -- Set Normal background to black
  vim.cmd([[hi Normal guibg=#000000]])

  -- Set StatusLine background to black (this is what you need!)
  vim.cmd([[hi StatusLine guifg=#EEEEEE guibg=#000000]])

  -- Also set StatusLineNC (non-current window) to black
  vim.cmd([[hi StatusLineNC guifg=#EEEEEE guibg=#000000]])
end, 0)

vim.api.nvim_set_hl(0, "CursorLine", { bg = "NONE", underline = false }) -- No line highlight
vim.api.nvim_set_hl(0, "CursorLineNr", { fg = "#87CEEB", bold = true }) -- Light blue line number

vim.lsp.handlers["textDocument/inlayHint"] = function() end

vim.api.nvim_create_autocmd({ "BufRead", "BufNewFile" }, {
  pattern = { "*.cu", "*.cuh" },
  callback = function()
    vim.bo.filetype = "cuda" -- clangd will now treat it as a CUDA file
  end,
})

require("lazy").setup("plugins")
-- Create a new autocommand group to avoid conflicts
local group = vim.api.nvim_create_augroup("CFileAutocommands", { clear = true })

-- Automatically insert standard headers when a new C file is created
vim.api.nvim_create_autocmd("BufNewFile", {
  group = group,
  pattern = "*.c",
  callback = function()
    -- Ensure we are at the beginning of the file and it's empty
    local line_count = vim.api.nvim_buf_line_count(0)
    if line_count == 1 and vim.api.nvim_buf_get_lines(0, 0, 1, false)[1] == "" then
      vim.api.nvim_buf_set_lines(0, 0, 0, false, {
        "#include <stdio.h>",
        "#include <stdlib.h>",
        "",
      })
    end
  end,
})

--require("lspconfig").clangd.setup({})

-- Set in normal mode ('n'), map <leader>d to go to definition
vim.keymap.set("n", "gd", vim.lsp.buf.definition, { desc = "Go to Definition" })

-- Map <leader>D to go to declaration
vim.keymap.set("n", "dg", vim.lsp.buf.declaration, { desc = "Go to Declaration" })

-- Autocommand for opening existing .c files (e.g., created by touch)
vim.api.nvim_create_autocmd("BufRead", {
  group = group,
  pattern = "*.c",
  callback = function()
    -- Check if the buffer is empty (line count is 1 and first line is empty)
    local line_count = vim.api.nvim_buf_line_count(0)
    local first_line = vim.api.nvim_buf_get_lines(0, 0, 1, false)[1]
    if line_count == 1 and first_line == "" then
      -- Insert the includes
      vim.api.nvim_buf_set_lines(0, 0, 0, false, {
        "#include <stdio.h>",
        "#include <stdlib.h>",
        "",
      })
      vim.api.nvim_win_set_cursor(0, { 3, 0 })
    end
  end,
})

-- Automatically insert header when needed
vim.api.nvim_create_autocmd("BufWritePre", {
  group = group,
  pattern = "*.c",
  callback = function()
    -- Trigger clangd's header insertion functionality if necessary
    vim.lsp.buf.code_action({
      context = {
        diagnostics = vim.diagnostic.get(0), -- Use vim.diagnostic.get() instead
      },
      only = { "source.organizeImports" }, -- Trigger organizeImports if available
    })
  end,
})
vim.api.nvim_set_keymap("n", "<C-v>", '"+p', { noremap = true, silent = true })

vim.opt.guicursor = "n-v-c:block,i-ci-ve:block-blinkwait700-blinkoff400-blinkon250"

vim.cmd("highlight Visual guibg=#0000FF guifg=NONE")

--vim.cmd([[
--  highlight Function guifg=#A9A9A9 ctermfg=2
--]])

--vim.cmd([[
--  highlight Comment guifg=#505050 ctermfg=235
--]])
require("go").setup()

--vim.cmd([[
--  highlight Type guifg=#707070 ctermfg=246
--]])

require("go").setup()

--[[ 
require("lualine").setup({
  options = {
    theme = {
      normal = { c = { fg = "#ffffff", bg = "#000000" } },
      insert = { c = { fg = "#ffffff", bg = "#000000" } }, -- Gray for insert mode
      visual = { c = { fg = "#ffffff", bg = "#ADD8E6" } },
      replace = { c = { fg = "#ffffff", bg = "#ff0000" } },
    },
  },
})]]

local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable",
    lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
  -- Add plugins here
})

vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(args)
    local client = vim.lsp.get_client_by_id(args.data.client_id)
    if client.name == "clangd" then
      client.server_capabilities.documentFormattingProvider = false
    end
  end,
})

require("lspconfig").clangd.setup({
  cmd = { "/home/chrinovic/llvm-build/bin/clangd", "--background-index" },
})
