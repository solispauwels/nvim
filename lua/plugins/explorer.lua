return {
  {
    "nvim-neo-tree/neo-tree.nvim",
    branch = "v3.x",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "nvim-tree/nvim-web-devicons",
      "MunifTanjim/nui.nvim",
    },
    lazy = false, -- neo-tree will lazily load itself
    config = function()
      local resize_timer = nil
      local resize_retries = 0
      local max_retries = 6

      local function set_tmux_pane_width()
        if not (vim.env.TMUX and vim.env.TMUX ~= "") then
          return
        end
  
        vim.fn.system({ "tmux", "resize-pane", "-t", "0", "-x", "40" })
      end

      vim.api.nvim_create_autocmd("VimResized", {
        callback = function()
          if resize_timer then
            resize_timer:stop()
            resize_timer:close()
            resize_timer = nil
          end

          resize_retries = 0
          resize_timer = vim.loop.new_timer()

          resize_timer:start(
            200, -- initial wait
            100, -- retry interval
            vim.schedule_wrap(function()
              resize_retries = resize_retries + 1
              set_tmux_pane_width()

              if resize_retries >= max_retries then
                if resize_timer then
                  resize_timer:stop()
                  resize_timer:close()
                  resize_timer = nil
                end
              end
            end)
          )
        end,
      })

      local function open_in_new_terminal(state)
        local node = state.tree:get_node()
        local path = node.path or node.id
    
        local cmd = {
          "wt.exe",
          "new-tab",
          "ubuntu",
          "run",
          "nvim", path,
        }

        vim.system(cmd, { detach = true })
      end
      local function open_tabnew_tmux(state)
        local node = state.tree:get_node()
        if not node or node.type ~= "file" then
          return
        end

        local path = node.path or node:get_id()
        if not path then
          return
        end

        if vim.env.TMUX then
          local vim_cmd = ":tabe " .. vim.fn.fnameescape(path)
          -- vim.fn.jobstart({ "tmux", "send-keys", "-t", "1", "Escape", vim_cmd, "Enter", "i", ";", "select-pane", "-t", "1" }, {
          vim.fn.jobstart({ "tmux", "send-keys", "-t", "1", "Escape", vim_cmd, "Enter", ";", "select-pane", "-t", "1" }, {
            detach = true,
          })
          return
        end

        vim.cmd("tabnew " .. vim.fn.fnameescape(path))

        vim.schedule(function()
          require("neo-tree.command").execute({
            action = "show",
            source = "filesystem",
            position = "left",
            reveal_file = path,
          })
        end)
      end
      local function open_edit_tmux(state)
        local node = state.tree:get_node()
        if not node then
          return
        end

        -- Keep default folder behavior on <CR>
        if node.type == "directory" then
          state.commands.toggle_node(state)
          return
        end

        if node.type ~= "file" then
          return
        end

        local path = node.path or node:get_id()
        if not path then
          return
        end

        -- If inside tmux, open file in the other pane with :e
        if vim.env.TMUX then
          local vim_cmd = ":e " .. vim.fn.fnameescape(path)

          --vim.fn.jobstart({ "tmux", "send-keys", "-t", "1", "Escape", vim_cmd, "Enter", "i", ";", "select-pane", "-t", "1"  }, {
          vim.fn.jobstart({ "tmux", "send-keys", "-t", "1", "Escape", vim_cmd, "Enter", ";", "select-pane", "-t", "1"  }, {
            detach = true,
          })

          return
        end

        -- Normal behavior outside tmux
        vim.cmd("edit " .. vim.fn.fnameescape(path))

        vim.schedule(function()
          require("neo-tree.command").execute({
            action = "show",
            source = "filesystem",
            position = "left",
            reveal_file = path,
          })
        end)
      end
      require("neo-tree").setup({
        close_if_last_window = true,
        commands = {
          open_tabnew_tmux = open_tabnew_tmux,
          open_edit_tmux = open_edit_tmux,
          open_in_new_terminal = open_in_new_terminal,
        },
        filesystem = {
          follow_current_file = {
            enabled = true,
            leave_dirs_open = false,
          },
          filtered_items = {
            visible = true,  -- Show hidden files (dotfiles)
            -- hide_dotfiles = false,  -- Do not hide dotfiles
            -- hide_gitignored = false,  -- Optional: also show gitignored files
          }
        },
        window = {
          position = "left",
          width = 40,
          mappings = {
            --["<CR>"] = "open_replace",
            ["q"] = "none",
            ["/"] = "none",
            ["<cr>"] = "open_edit_tmux",
            ["t"] = "open_tabnew_tmux",
            ["w"] = "open_in_new_terminal"
          },
        },
      })
      --[[
      vim.api.nvim_create_autocmd("VimEnter", {
        callback = function()
          require("neo-tree.command").execute({
            action = "show",
            source = "filesystem",
            position = "left",
            reveal = true,  -- reveal current file
          })
        end,
      })
      --]]
      --[[
      function CloseSmart()
        local buffers = vim.fn.getbufinfo({ buflisted = 1 })
        if #buffers > 1 then
          vim.cmd("BufferClose")  -- or ":bdelete"
        else
          vim.cmd("quit")
        end
      end
      vim.cmd(--[[
        cnoreabbrev <expr> q getcmdtype() == ':' && getcmdline() == 'q' ? 'lua CloseSmart()' : 'q'
      ]]--)
      --]]
      --[[
      vim.api.nvim_create_autocmd("TabEnter", {
        callback = function()
          vim.schedule(function()
            -- Only show if Neo-tree isn't already open in this tab
            local found = false
            for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
              local buf = vim.api.nvim_win_get_buf(win)
              local bufname = vim.api.nvim_buf_get_name(buf)
              if bufname:match("neo%-tree") then
                found = true
                break
              end
            end
            if not found then
              require("neo-tree.command").execute({
                action = "show",
                source = "filesystem",
                position = "left",
                reveal = true,  -- reveal current file
              })
            end
          end)
        end,
      })
      --]]
      -- Close neo-tree iff it's the only remaining window in the *current tab*
      local function close_neotree_if_last_in_tab()
        local tab  = vim.api.nvim_get_current_tabpage()
        local wins = vim.api.nvim_tabpage_list_wins(tab)

        local non_neotree = 0
        local neotree_wins = {}

        for _, w in ipairs(wins) do
          local cfg = vim.api.nvim_win_get_config(w)
          if cfg.relative == "" then               -- ignore floating windows
            local buf = vim.api.nvim_win_get_buf(w)
            local ft  = vim.bo[buf].filetype
            if ft == "neo-tree" then
              table.insert(neotree_wins, w)
            else
              non_neotree = non_neotree + 1
            end
          end
        end

        -- Only neo-tree left in *this* tab
        if non_neotree == 0 and #neotree_wins > 0 then
          if vim.fn.tabpagenr("$") == 1 then
            -- Last tab: don't try to close the last window; just quit cleanly
            pcall(vim.cmd, "quit")
            return
          end
          -- Otherwise, close neotree windows in this tab
          for _, w in ipairs(neotree_wins) do
            if vim.api.nvim_win_is_valid(w) then
              pcall(vim.api.nvim_win_close, w, true) -- force close just in case
            end
          end
        end
      end

      -- Trigger only when windows/buffers actually close; defer to let layout settle
      vim.api.nvim_create_autocmd({ "WinClosed", "BufWipeout" }, {
        callback = function()
          vim.defer_fn(close_neotree_if_last_in_tab, 0)
        end,
      })

      vim.cmd([[
        highlight NeoTreeGitModified guifg=#e6db74
      ]])
    end,
  },
}
