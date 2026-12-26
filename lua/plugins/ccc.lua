return {
  "uga-rosa/ccc.nvim",
  cmd = { "CccPick", "CccConvert" },
  keys = {
    { "<leader>cp", "<cmd>CccPick<cr>", desc = "Pick color" },
    { "<leader>co", "<cmd>CccConvert<cr>", desc = "Convert color" },
  },
  config = function()
    require("ccc").setup({
      highlighter = {
        auto_enable = true, -- 自动高亮颜色
        lsp = true, -- 使用 LSP 的颜色信息
      },
    })
  end,
}
