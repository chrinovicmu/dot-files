return {
  "nvim-lualine/lualine.nvim",
  dependencies = { "SmiteshP/nvim-navic" },
  config = function()
    local navic_ok, navic = pcall(require, "nvim-navic")

    -- =========================
    -- Track the native command-line text ourselves
    -- =========================
    -- Rather than depending on noice.nvim's internal status API (which
    -- was tied to its popup rendering), we read Neovim's own cmdline
    -- state directly. getcmdline() returns exactly what's currently
    -- typed after ":" or "/", and getcmdtype() tells us the prefix
    -- character (":", "/", "?", etc.) so we can reconstruct it visually.
    -- This variable is module-local: it lives only in this file's scope
    -- and is updated by the autocmd below, then read by the lualine
    -- component further down.
    local cmdline_text = ""

    local cmdline_group = vim.api.nvim_create_augroup("LualineCmdlineCapture", { clear = true })

    vim.api.nvim_create_autocmd({ "CmdlineEnter", "CmdlineChanged" }, {
      group = cmdline_group,
      callback = function()
        local cmdtype = vim.fn.getcmdtype() -- ":" for commands, "/" or "?" for search
        local text = vim.fn.getcmdline()
        cmdline_text = cmdtype .. text
        require("lualine").refresh({ place = { "statusline" } })
      end,
    })

    vim.api.nvim_create_autocmd("CmdlineLeave", {
      group = cmdline_group,
      callback = function()
        cmdline_text = "" -- clear once the command is submitted or cancelled
        require("lualine").refresh({ place = { "statusline" } })
      end,
    })

    -- =========================
    -- Setup lualine
    -- =========================
    require("lualine").setup({
      options = {
        theme = {
          normal = { a = { bg = "#87CEFA", fg = "#000000", gui = "bold" } },
          insert = { a = { bg = "#90EE90", fg = "#000000", gui = "bold" } },
          visual = { a = { bg = "#FFB6C1", fg = "#000000", gui = "bold" } },
          replace = { a = { bg = "#FFA07A", fg = "#000000", gui = "bold" } },
          command = { a = { bg = "#FFD700", fg = "#000000", gui = "bold" } },
        },
      },
      sections = {
        lualine_a = { "mode" },
        lualine_b = { "branch" },
        lualine_c = {
          "filename",
          {
            function()
              if navic_ok and navic.is_available() then
                return navic.get_location()
              else
                return ""
              end
            end,
            cond = function()
              return navic_ok and navic.is_available()
            end,
            color = { fg = "#444444" },
          },
        },
        lualine_x = {
          -- Displays the live command-line text captured by the autocmd
          -- above. Returns "" when no command is active (cmdline_text was
          -- cleared on CmdlineLeave), so it's invisible the rest of the
          -- time and only appears while actively typing a command/search.
          function()
            return cmdline_text
          end,
          "encoding",
          "fileformat",
          "filetype",
        },
        lualine_y = { "progress" },
        lualine_z = { "location" },
      },
      -- =========================
      -- Enable winbar for breadcrumbs
      -- =========================
      winbar = {
        lualine_c = {
          {
            function()
              if navic_ok and navic.is_available() then
                return navic.get_location()
              else
                return ""
              end
            end,
            cond = function()
              return navic_ok and navic.is_available()
            end,
            color = { fg = "#FFD700", gui = "bold" }, -- gold breadcrumbs
          },
        },
        lualine_x = {},
      },
    })

    -- Optional: highlight winbar text
    vim.api.nvim_set_hl(0, "WinBar", { fg = "#FFD700", bg = "#1e222a", bold = true })
  end,
}
