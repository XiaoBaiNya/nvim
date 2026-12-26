-- Keep LazyVim's original Lualine layout.
-- Only brighten the mode component and the clock with TokyoNight colors.
local function set_component_color(opts, section_name, index, color)
  local section = opts.sections and opts.sections[section_name]
  if not section or section[index] == nil then
    return
  end

  local component = section[index]
  if type(component) ~= "table" then
    component = { component }
    section[index] = component
  end

  component.color = color
end

return {
  {
    "lualine.nvim",
    opts = function(_, opts)
      opts.sections = opts.sections or {}

      -- NORMAL / INSERT / VISUAL / COMMAND / TERMINAL: bright TokyoNight blue.
      -- This changes the color only; it does not replace or reorder the component.
      set_component_color(opts, "lualine_a", 1, {
        fg = "#c0caf5",
        gui = "bold",
      })

      -- Keep LazyVim's original clock component and format; only change its color.
      set_component_color(opts, "lualine_z", 1, {
        fg = "#c0caf5",
        gui = "bold",
      })

      -- Preserve the user's original right-side components exactly.
      opts.sections.lualine_y = {
        {
          function()
            local clients = vim.lsp.get_clients({ bufnr = 0 })

            if #clients == 0 then
              return ""
            end

            local names = {}

            for _, client in ipairs(clients) do
              table.insert(names, client.name)
            end

            return table.concat(names, ", ")
          end,

          icon = "",
          separator = "",
          padding = { left = 1, right = 1 },
        },

        {
          "fileformat",
          separator = "",
          padding = { left = 1, right = 1 },
        },

        {
          "encoding",
          separator = "",
          padding = { left = 1, right = 1 },
        },

        {
          "progress",
          separator = "",
          padding = { left = 1, right = 1 },
        },

        {
          "location",
          separator = "",
          padding = { left = 1, right = 1 },
        },
      }

      return opts
    end,
  },
}
