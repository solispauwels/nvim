return {
  --[[
  {
    "neovim/nvim-lspconfig",
    dependencies = {
      "williamboman/mason.nvim",
      "williamboman/mason-lspconfig.nvim",
    },
    event = { "BufReadPre", "BufNewFile" },
    config = function()
      require("mason").setup()
      require("mason-lspconfig").setup({
        ensure_installed = {
          "eslint",
        },
      })

      local lspconfig = require("lspconfig")
      local util = require("lspconfig.util")

      lspconfig.ts_ls.setup({
        on_attach = function(client)
          client.server_capabilities.documentFormattingProvider = false
          client.server_capabilities.definitionProvider = false
        end,
        root_dir = util.root_pattern("tsconfig.json", "package.json", ".git"),
      })

      lspconfig.eslint.setup({
        on_attach = function(client, bufnr)
          client.handlers["textDocument/publishDiagnostics"] = function() end

          vim.api.nvim_create_autocmd("BufWritePost", {
            buffer = bufnr,
            callback = function()
              -- manually request diagnostics from ESLint
              vim.lsp.buf.notify(bufnr, "textDocument/didSave", {
                textDocument = { uri = vim.uri_from_bufnr(bufnr) }
              })
            end,
          })
        end,
        settings = {
          format = false,
        },
      })
    end,
  },--]]
  {
    "dense-analysis/ale",
    -- tag = "v3.3.0",
    init = function()
      vim.g.ale_linters_explicit = 1

      vim.g.ale_linters = {
        javascript        = { "eslint" },
        typescript        = { "tsserver", "eslint" },
        javascriptreact   = { "eslint" },
        typescriptreact   = { "eslint" },
      }

      vim.g.ale_lint_on_save = 1
      vim.g.ale_completion_autoimport = 1
      vim.g.ale_lint_on_text_changed = "never"
      vim.g.ale_lint_on_insert_leave = 0
      vim.g.ale_lint_on_enter = 0
      vim.g.ale_echo_cursor = 1
      vim.g.ale_jump_on_error = 0
      vim.g.ale_use_neovim_diagnostics_api = 1
      vim.g.ale_sign_error = '>>'
      vim.g.ale_sign_warning = '--'

      vim.g.ale_javascript_eslint_executable = "eslint"
      vim.g.ale_typescript_eslint_executable = "eslint"

      vim.g.ale_fix_on_save = 0

      -- Debugging ALE:
      vim.g.ale_verbose = 1
      vim.g.ale_echo_msg_format = '[ALE] %s'
      vim.g.ale_statusline_format = {'%s'}
      vim.g.ale_set_highlights = 1
      vim.g.ale_sign_offset = 1000 -- To avoid conflicts with LSP signs
    end,
    config = function()
      -- --- Lua version of ALELSPMappings
      local function ALELSPMappings()
        local ft = vim.bo.filetype
        local linters = vim.fn["ale#linter#Get"](ft) or {}
        local lsp_found = false

        for _, l in ipairs(linters) do
          local v = l.lsp
          if v ~= nil and ((type(v) == "table" and next(v) ~= nil) or v == 1 or v == true or (type(v) == "string" and v ~= "")) then
            lsp_found = true
            break
          end
        end

        if not lsp_found then return end

        -- Context menu entries
        vim.cmd("noremenu PopUp.Documentation :ALEDocumentation<CR>")
        vim.cmd("noremenu PopUp.Find\\ references :ALEFindReferences<CR>")
        vim.cmd("noremenu PopUp.Go\\ to\\ definition :ALEGoToDefinition -split<CR>")
        vim.cmd("noremenu PopUp.Go\\ to\\ type\\ definition :ALEGoToTypeDefinition -split<CR>")
        vim.cmd("noremenu PopUp.ALE\\ Hover :ALEHover<CR>")

        -- Mouse mappings (normal + insert) — needs :set mouse=a if you want clicks
        vim.keymap.set("n", "<MiddleMouse>", function() vim.cmd("ALEGoToDefinition -split") end, { silent = true, desc = "ALE Go to definition (split)" })
        vim.keymap.set("i", "<MiddleMouse>", function() vim.cmd("stopinsert | ALEGoToDefinition -split | startinsert") end, { silent = true, desc = "ALE Go to definition (split)" })

        vim.keymap.set("n", "<2-MiddleMouse>", function() vim.cmd("ALEGoToTypeDefinition -split") end, { silent = true, desc = "ALE Go to type definition (split)" })
        vim.keymap.set("i", "<2-MiddleMouse>", function() vim.cmd("stopinsert | ALEGoToTypeDefinition -split | startinsert") end, { silent = true, desc = "ALE Go to type definition (split)" })
      end

      -- Autocmds to wire it up
      local grp = vim.api.nvim_create_augroup("ALE_LSP_MAPPINGS", { clear = true })
      vim.api.nvim_create_autocmd("FileType", {
        group = grp,
        pattern = { "javascript", "typescript", "javascriptreact", "typescriptreact" },
        callback = ALELSPMappings,
        desc = "Setup ALE LSP mappings for JS/TS buffers",
      })
      vim.api.nvim_create_autocmd("User", {
        group = grp,
        pattern = "ALELintPost",
        callback = ALELSPMappings,
        desc = "Re-run mapping setup when ALE finishes linting",
      })
    end,
  },
}
