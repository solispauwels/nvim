return {
  {
    "nanozuki/tabby.nvim",
    event = "VeryLazy",
    config = function()
   
    -- nvim-tree/nvim-web-devicons
    local devicons = require("nvim-web-devicons")
    local SEP = "▎"
    local theme = {
      -- fill = 'Wombat',
      fill = { fg='#e3e0d7', bg='#2e2e2e' },
      -- current_tab = 'TabLineSel',
      current_tab = { fg='#e3e0d7', bg='#242424' },
      current_sep = { fg='#e3e0d7', bg='#8cf8f7' },
      --tab = 'TabLine',
      tab = { fg='#626262', bg='#2e2e2e' },
      tab_sep = { fg='#2e2e2e', bg='#3d3d3d' },
      win = 'TabLine',
      tail = 'TabLine',
      modified = { fg = "#ff4d4f" },
    }

    local function get_main_buf_in_tab(tabid)
      -- look at all windows in this tab
      local wins = vim.api.nvim_tabpage_list_wins(tabid)
      for _, win in ipairs(wins) do
        local buf = vim.api.nvim_win_get_buf(win)
        local ft = vim.bo[buf].filetype
        if ft ~= "neo-tree" and ft ~= "neo-tree-popup" then
          return buf
        end
      end

      -- fallback: current window in tab (if all are neo-tree)
      local ok, win = pcall(vim.api.nvim_tabpage_get_win, tabid)
      if ok then
        return vim.api.nvim_win_get_buf(win)
      end
      return vim.api.nvim_get_current_buf()
    end

    local function buf_icon(tab)
      local buf = get_main_buf_in_tab(tab.id)
      local full_name = vim.api.nvim_buf_get_name(buf)
      local name = full_name ~= "" and full_name or "[No Name]"
      local filename = vim.fn.fnamemodify(name, ":t")
      local ext = vim.fn.fnamemodify(filename, ":e")
      
      local icon, icon_hl = devicons.get_icon(filename, ext, { default = true })

      local hl_def = vim.api.nvim_get_hl(0, { name = icon_hl, link = false })
      local fg = hl_def.fg and string.format("#%06x", hl_def.fg) or nil
      local bg = tab.is_current() and "#242424" or "#2e2e2e"

      return icon or "", { fg = fg, bg = bg }
    end

    local function tab_modified(tab)
      local ok_win, win = pcall(vim.api.nvim_tabpage_get_win, tab.id)
      if not ok_win then return false end
      local buf = vim.api.nvim_win_get_buf(win)
      return vim.bo[buf].modified
    end
      
    require('tabby').setup({
      line = function(line)
        return {
          line.tabs().foreach(function(tab)
            local hl = tab.is_current() and theme.current_tab or theme.tab
            local hls = tab.is_current() and theme.current_sep or theme.tab_sep
            local icon, icon_hl = buf_icon(tab)
            
            return {
              line.sep(SEP, hls, hl),
              { icon .. " ", hl = icon_hl },
              tab.name(),
              tab_modified(tab) and { " ●", hl = { fg = theme.modified.fg, bg = icon_hl.bg }  } or "",
              " ",
              hl = hl,
            }
          end),
          line.spacer(),
          hl = theme.fill,
        }
      end,
      option = {
        tab_name = {
          override = function(tabid)
            local buf = get_main_buf_in_tab(tabid)
            local name = vim.api.nvim_buf_get_name(buf)
            if name == "" then return "[No Name]" end
            return vim.fn.fnamemodify(name, ":t:r") -- tail, then remove extension
          end,
          name_fallback = function(_) return "[No Name]" end,
        },

        -- (Optional) how window/buffer names are shown by win.buf_name()/buf.name()
        buf_name = {
          mode = "unique", -- or 'relative' | 'tail' | 'shorten'
        },
      },
    }) 
    end,
  },
  {
    "nvim-lualine/lualine.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    config = function()
      require("lualine").setup({
        options = {
          disabled_filetypes = {
            statusline = { "neo-tree" },
            winbar = { "neo-tree" },
          },
        },
        sections = {
          lualine_c = {
          {
              'filename',
              path = 2  -- Show full absolute path
            }
          }
        }
      })
    end
  },
}
