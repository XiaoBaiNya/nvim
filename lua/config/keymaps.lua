-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

-- Visual 模式下 x 不复制
vim.keymap.set("v", "x", '"_x', { silent = true })
vim.keymap.set("n", "x", '"_x', { silent = true })

-- Use the same floating terminal for the two requested shortcuts.
local open_floating_terminal = require("config.terminal").open_float
vim.keymap.set("n", "<leader>t", open_floating_terminal, { desc = "Terminal (Float)" })
vim.keymap.set("n", "<leader>ft", open_floating_terminal, { desc = "Terminal (Root Dir, Float)" })
