return {
  {
    "stevearc/conform.nvim",
    event = { "BufReadPre", "BufNewFile" },
    config = function()
      require("conform").setup({
        format_after_save = {
          -- lsp_format = "fallback"
          lsp_fallback = true,
          timeout_ms = 5000,
        },
        formatters_by_ft = {
          typescript = { "eslint_d", "prettier" },
          typescriptreact = { "eslint_d", "prettier" },
          javascript = { "eslint_d", "prettier" },
          javascriptreact = { "eslint_d", "prettier" },
        },
      })
    end,
  },
}
