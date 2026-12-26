-- Bufferline styling adapted from WindVim, using TokyoNight colours only.
return {
  {
    "akinsho/bufferline.nvim",
    opts = function(_, opts)
      opts.options = opts.options or {}
      local options = opts.options

      options.always_show_bufferline = true
      options.close_command = function(bufnr)
        Snacks.bufdelete(bufnr)
      end
      options.right_mouse_command = function(bufnr)
        Snacks.bufdelete(bufnr)
      end
      options.tab_size = 20
      options.separator_style = "thin"
      options.indicator = { style = "none" }
      options.show_buffer_icons = true
      options.show_tab_indicators = true
      options.show_buffer_close_icons = true
      options.diagnostics = "nvim_lsp"
      options.diagnostics_indicator = function(count)
        return count > 0 and ("(" .. count .. ")") or ""
      end
      options.max_name_length = 20
      options.max_prefix_length = 13

      local base_highlights = opts.highlights
      opts.highlights = function()
        local base = {}
        if type(base_highlights) == "function" then
          local ok, result = pcall(base_highlights)
          if ok and type(result) == "table" then
            base = result
          end
        elseif type(base_highlights) == "table" then
          base = base_highlights
        end

        return vim.tbl_deep_extend("force", base, {
          fill = { bg = "NONE" },
          background = { fg = "#565f89", bg = "NONE" },
          buffer = { fg = "#a9b1d6", bg = "NONE" },
          buffer_visible = { fg = "#565f89", bg = "NONE" },
          buffer_selected = { fg = "#c0caf5", bg = "NONE", bold = true, italic = true },
          separator = { fg = "#3b4261", bg = "NONE" },
          separator_visible = { fg = "#3b4261", bg = "NONE" },
          separator_selected = { fg = "#3b4261", bg = "NONE" },
          offset_separator = { fg = "#3b4261", bg = "NONE" },
          close_button = { fg = "#565f89", bg = "NONE" },
          close_button_visible = { fg = "#565f89", bg = "NONE" },
          close_button_selected = { fg = "#f7768e", bg = "NONE" },
          modified = { fg = "#ff9e64", bg = "NONE" },
          modified_visible = { fg = "#ff9e64", bg = "NONE" },
          modified_selected = { fg = "#ff9e64", bg = "NONE" },
          indicator_visible = { bg = "NONE" },
          indicator_selected = { fg = "#7aa2f7", bg = "NONE", bold = true, italic = true },
        })
      end

      return opts
    end,
  },
}
