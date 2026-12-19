return {
  {
    "sheerun/vim-wombat-scheme",
    lazy = false, -- make sure we load this during startup if it is your main colorscheme
    priority = 1000, -- make sure to load this before all the other start plugins
    config = function()
      --vim.cmd([[colorscheme tokyonight]])
      vim.cmd([[colorscheme wombat]])

      -- Line number highlight
      vim.api.nvim_set_hl(0, "LineNr", { fg = "#857b6f", bg = "#242424" })

      -- Popup menu selection highlight
      vim.api.nvim_set_hl(0, "PmenuSel", { fg = "#242424", bg = "#cae982" })
      
      vim.api.nvim_set_hl(0, "WinSeparator", { fg = "#444444", bg = "NONE" })

      -- Tab background and separators
      vim.api.nvim_set_hl(0, "BufferTabpageFill", { bg = "#333333" })
      vim.api.nvim_set_hl(0, "BufferOffset", { bg = "#333333" })

      -- Active tab
      --[[vim.api.nvim_set_hl(0, "BufferCurrent", { fg = "#cae965", bg = "#242424", bold = true })
      vim.api.nvim_set_hl(0, "BufferVisible", { fg = "#cae965", bg = "#242424", bold = true })
      vim.api.nvim_set_hl(0, "BufferCurrentSign", { fg = "#cae965", bg = "#242424" })
      vim.api.nvim_set_hl(0, "BufferVisibleSign", { fg = "#cae965", bg = "#242424" })
      
      vim.api.nvim_set_hl(0, "BufferInactive", { fg = "#aaaaaa", bg = "#333333" })
      vim.api.nvim_set_hl(0, "BufferInactiveSign", { fg = "#444444", bg = "#333333" })
      
      vim.api.nvim_set_hl(0, "BufferCurrentMod", { fg = "#c85032", bg = "#242424", bold = true })
      vim.api.nvim_set_hl(0, "BufferInactiveMod", { fg = "#da826c", bg = "#333333" })
      vim.api.nvim_set_hl(0, "BufferVisibleMod", { fg = "#c85032", bg = "#242424" })
      --]]

      -- vim.api.nvim_set_hl(0, "Todo", { fg = "#8f8f8f", bg = "#ffff00" })
    end,
  },
}
