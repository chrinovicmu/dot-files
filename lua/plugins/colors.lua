return {
  -- Gruvbox Material (sainnhe, Vimscript plugin, HARD contrast)
  {
    -- Replaces "ellisonleao/gruvbox.nvim". Unlike that plugin, this one has no
    -- Lua setup() function. It is configured through vim.g.gruvbox_material_*
    -- globals, which must be set BEFORE :colorscheme runs, because the
    -- colorscheme reads them at load time.
    "sainnhe/gruvbox-material",
    lazy = false,
    priority = 1000,
    config = function()
      -- Background contrast: "hard" | "medium" | "soft"
      vim.g.gruvbox_material_background = "hard"

      -- Palette: "material" (default, softest), "mix", or "original"
      vim.g.gruvbox_material_foreground = "material"

      -- Italics. Your old config had italic comments on, and strings and
      -- operators off. Comments are italic by default here, so this just
      -- keeps that behavior. enable_italic = 0 (default) keeps every other
      -- group upright.
      vim.g.gruvbox_material_enable_italic = 0
      vim.g.gruvbox_material_disable_italic_comment = 0

      -- Matches your old transparent_mode = false
      vim.g.gruvbox_material_transparent_background = 0

      vim.g.gruvbox_material_colors_override = {
        bg_dim = { "#000000", "232" }, -- inactive windows, sidebars
        bg0 = { "#000000", "232" }, -- main editor background (Normal)
        bg1 = { "#0c0c0c", "233" }, -- cursorline, statusline base
        bg2 = { "#0c0c0c", "233" }, -- same role family as bg1 in this palette
        bg3 = { "#181818", "234" }, -- popup menus, subtle surfaces
        bg4 = { "#181818", "234" }, -- same role family as bg3
        bg5 = { "#262626", "235" }, -- visual selection, strongest bg step
      }
      vim.o.background = "dark"
      vim.cmd.colorscheme("gruvbox-material")
    end,
  },

  -- VSCode theme
  {
    "Mofiqul/vscode.nvim",
    lazy = true,
    config = function()
      require("vscode").setup({
        transparent = false,
        italic_comments = true,
      })
    end,
  },

  -- Habamax
  {
    "ntk148v/habamax.nvim",
    dependencies = { "rktjmp/lush.nvim" },
    lazy = true,
  },

  -- Kanagawa Paper
  {
    "thesimonho/kanagawa-paper.nvim",
    lazy = true,
    priority = 1000,
    opts = {},
  },

  -- Theme toggle
  {
    "nvim-lua/plenary.nvim",
    config = function()
      -- "gruvbox" became "gruvbox-material": this must be the real
      -- colorscheme name, because it is passed to vim.cmd.colorscheme below.
      local themes = { "gruvbox-material", "vscode", "habamax", "kanagawa-paper" }
      local index = 1

      vim.keymap.set("n", "<leader>tt", function()
        index = index + 1
        if index > #themes then
          index = 1
        end

        -- reconfigure gruvbox-material when switching back.
        -- The globals persist, but they are re-set here in case another
        -- theme changed the background, and to mirror your original branch.
        if themes[index] == "gruvbox-material" then
          vim.g.gruvbox_material_background = "hard"
          vim.o.background = "dark"
        end

        vim.cmd.colorscheme(themes[index])
        print("Switched to " .. themes[index])
      end, { desc = "Toggle between installed colorschemes" })
    end,
  },
}
