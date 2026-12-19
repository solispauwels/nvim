return {
  {
    "prisma/vim-prisma",
    ft = "prisma",
  },
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "master",
    build = ":TSUpdate",
    config = function()
      require("nvim-treesitter.install").prefer_git = false -- force downloading binaries

      require("nvim-treesitter.configs").setup {
        ensure_installed = { "typescript", "tsx", "javascript", "lua", "vim" },
        highlight = {
          enable = true,
          additional_vim_regex_highlighting = false,
        },
        indent = { 
          enable = true 
        },
      }
    end,
  },
}
