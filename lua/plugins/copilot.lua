return {
  --[[
  {
    "github/copilot.vim",
    event = "BufReadPost", -- Lazy load on insert
    opts = {
    },
    config = function(_, opts)
      vim.g.copilot_no_tab_map = true
      vim.g.copilot_idle_delay = 1000  -- Delay suggestions by 800ms of inactivity
      vim.cmd([
        imap <silent><script><nowait><expr> <S-Tab> copilot#Accept("\<CR>")
      ])
    end,
  },
  --]]
}
