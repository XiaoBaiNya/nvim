-- Shared floating terminal action used by the two terminal shortcuts.
local M = {}

function M.open_float()
  Snacks.terminal.focus(nil, {
    cwd = LazyVim.root(),
    -- Keep the floating terminal separate from LazyVim's built-in split one.
    count = 2,
    win = {
      position = "float",
      border = "rounded",
      width = 0.85,
      height = 0.85,
    },
  })
end

return M
