return {
  {
    "petertriho/nvim-scrollbar",
    branch = "refactor/v2",
    event = "VeryLazy",
    opts = {
      exclude = {
        filetypes = {
          ["neo-tree"] = true,
          ["neo-tree-popup"] = true,
          NvimTree = true,
        },
      },
      scrollbar = {
        thumb = {
          highlight = {
            bg = "#555555",
          },
        },
      },
    },
  },
  {
    "echasnovski/mini.indentscope",
    version = false, -- latest version from Git
    event = { "BufReadPre", "BufNewFile" },
    config = function()
      -- Highlight color (adjust as needed)
      vim.api.nvim_set_hl(0, "MiniIndentscopeSymbol", { fg = "#333333", nocombine = true })

      require("mini.indentscope").setup({
        draw = {
          delay = 0,
          animation = require("mini.indentscope").gen_animation.none(), -- disable animation
        },
        symbol = "│", -- You can also use "▏", "┆", etc.
        options = {
          border = "both", -- default: only draw inside the scope
          try_as_border = true,
        },
      })
    end,
  },
  {
    "folke/todo-comments.nvim",
    dependencies = { "nvim-lua/plenary.nvim" },
    opts = {
      keywords = {
        TODO = { icon = "", color = "warning" },
      },
      highlight = {
        keyword = "bg",
        pattern = [[.*<(TODO)>]],
      },
      search = {
        pattern = [[\b(TODO)\b]],
      },
    }
  }
}
