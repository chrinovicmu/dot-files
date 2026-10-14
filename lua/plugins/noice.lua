return {
  {
    "folke/noice.nvim",
    event = "VeryLazy",
    dependencies = {
      "MunifTanjim/nui.nvim",
    },
    opts = {
      -- We no longer use noice to display or track the command line at
      -- all — it was rendering its own floating popup in the middle of
      -- the screen, which is exactly what we're trying to avoid. The
      -- lualine component now reads Neovim's native cmdline state
      -- directly (see lualine.lua), so noice's cmdline view is just off.
      cmdline = {
        enabled = false,
      },
      presets = {
        command_palette = false,
      },
    },
  },
}
