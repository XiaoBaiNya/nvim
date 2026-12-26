-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
--
-- Add any additional autocmds here
-- with `vim.api.nvim_create_autocmd`
--
-- Or remove existing autocmds by their group name (which is prefixed with `lazyvim_` for the defaults)
-- e.g. vim.api.nvim_del_augroup_by_name("lazyvim_wrap_spell")
-- ~/.config/nvim/lua/config/autocmds.lua
vim.api.nvim_create_autocmd("BufNewFile", {
  pattern = { "*.c", "*.cpp", "*.py", "*.hpp", "*.h", "*.sh" },
  callback = function(args)
    local create_time = os.date("%Y-%m-%d %H:%M:%S")
    local ext = vim.fn.fnamemodify(args.file, ":e")
    local encoding = vim.bo.fileencoding ~= "" and vim.bo.fileencoding or vim.o.encoding
    local sw = vim.bo.shiftwidth
    if sw == 0 then
      sw = vim.o.shiftwidth
    end
    local indent = ""
    if vim.bo.expandtab then
      indent = sw .. " spaces"
    else
      indent = "tab (" .. vim.bo.tabstop .. ")"
    end

    local templates = {
      c = {
        "/**",
        " * @Author: XiaoBaiNya",
        " * @Created: " .. create_time,
        " * @Encoding: " .. encoding,
        " * @Indent: " .. indent,
        " */",
        "",
      },
      cpp = {
        "/**",
        " * @Author: XiaoBaiNya",
        " * @Created: " .. create_time,
        " * @Encoding: " .. encoding,
        " * @Indent: " .. indent,
        " */",
        "",
      },
      py = {
        "# @Author: XiaoBaiNya",
        "# @Created: " .. create_time,
        "# @Encoding: " .. encoding,
        "# @Indent: " .. indent,
        "",
      },
      hpp = {
        "/**",
        " * @Author: XiaoBaiNya",
        " * @Created: " .. create_time,
        " * @Encoding: " .. encoding,
        " * @Indent: " .. indent,
        " */",
        "",
        "#pragma once",
        "",
      },
      h = {
        "/**",
        " * @Author: XiaoBaiNya",
        " * @Created: " .. create_time,
        " * @Encoding: " .. encoding,
        " * @Indent: " .. indent,
        " */",
        "",
        "#pragma once",
        "",
      },
      sh = {
        "#!/bin/bash",
        "",
        "# @Author: XiaoBaiNya",
        "# @Created: " .. create_time,
        "# @Encoding: " .. encoding,
        "# @Indent: " .. indent,
        "",
      },
    }

    local lines = templates[ext]
    if not lines then
      return
    end
    vim.api.nvim_buf_set_lines(0, 0, 0, false, lines)
  end,
})
