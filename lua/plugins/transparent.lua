-- Global transparent UI styling for the existing TokyoNight colorscheme.
-- This file intentionally changes highlight groups only; it does not patch
-- Snacks internals, Explorer sorting, icons, or unrelated plugin behaviour.

local palette = {
  bg = "#1a1b26",
  fg = "#c0caf5",
  fg_dim = "#a9b1d6",
  comment = "#565f89",
  border = "#3b4261",
  selection = "#292e42",
  blue = "#7aa2f7",
  cyan = "#7dcfff",
  purple = "#bb9af7",
  green = "#9ece6a",
  yellow = "#e0af68",
  orange = "#ff9e64",
  red = "#f7768e",
}

local transparent_groups = {
  "Normal",
  "NormalNC",
  "NormalSB",
  "CursorLine",
  "SignColumn",
  "SignColumnSB",
  "EndOfBuffer",
  "MsgArea",
  "Folded",
  "FoldColumn",
  "NormalFloat",
  "FloatBorder",
  "FloatTitle",
  "StatusLine",
  "StatusLineNC",
  "TabLine",
  "TabLineFill",
  "TabLineSel",
  "WinBar",
  "WinBarNC",
  "WhichKeyNormal",
  "WhichKeyFloat",
  "TroubleNormal",
  "TroubleNormalNC",
  "MasonNormal",
  "LazyNormal",
  "NoicePopup",
  "NoiceCmdlinePopup",
  "NoiceCmdlinePopupBorder",
  "SnacksPicker",
  "SnacksPickerInput",
  "SnacksPickerList",
  "SnacksPickerPreview",
  "SnacksPickerBox",
  "SnacksPickerBorder",
  "SnacksPickerInputBorder",
  "SnacksPickerListBorder",
  "SnacksPickerPreviewBorder",
  "SnacksPickerBoxBorder",
  "SnacksPickerTitle",
  "SnacksPickerInputTitle",
  "SnacksPickerListTitle",
  "SnacksPickerPreviewTitle",
  "SnacksPickerBoxTitle",
  "SnacksPickerFooter",
  "SnacksPickerInputFooter",
  "SnacksPickerListFooter",
  "SnacksPickerPreviewFooter",
  "SnacksPickerBoxFooter",
  "SnacksNotifierError",
  "SnacksNotifierWarn",
  "SnacksNotifierInfo",
  "SnacksNotifierDebug",
  "SnacksNotifierTrace",
  "SnacksNotifierMinimal",
  "SnacksNotifierHistory",
  "DiagnosticVirtualTextError",
  "DiagnosticVirtualTextWarn",
  "DiagnosticVirtualTextInfo",
  "DiagnosticVirtualTextHint",
  "DiagnosticVirtualTextOk",
  "LspInlayHint",
}

local border_groups = {
  "FloatBorder",
  "PmenuBorder",
  "WhichKeyBorder",
  "LazyBorder",
  "NoicePopupBorder",
  "SnacksPickerBorder",
  "SnacksPickerInputBorder",
  "SnacksPickerListBorder",
  "SnacksPickerPreviewBorder",
  "SnacksPickerBoxBorder",
}

local selection_groups = {
  "SnacksPickerInputCursorLine",
  "SnacksPickerListCursorLine",
  "SnacksPickerPreviewCursorLine",
  "SnacksPickerBoxCursorLine",
}

local function merge_highlight(group, attrs)
  local current = vim.api.nvim_get_hl(0, { name = group, link = false })
  for key, value in pairs(attrs) do
    current[key] = value
  end
  vim.api.nvim_set_hl(0, group, current)
end

local function clear_background(group)
  -- :highlight modifies only the background fields and preserves the theme's
  -- current foreground, bold, italic, underline, and other attributes.
  vim.cmd("highlight " .. group .. " guibg=NONE ctermbg=NONE")
end

local function clear_lualine_backgrounds()
  local groups = vim.fn.getcompletion("lualine_", "highlight")
  for _, group in ipairs(groups) do
    clear_background(group)
    local current = vim.api.nvim_get_hl(0, { name = group, link = false })
    -- Some automatically generated segments use the theme's darkest colour
    -- as foreground. Once their background is transparent, lighten only those
    -- near-black foregrounds so their text remains readable.
    if current.fg == tonumber("1a1b26", 16) or current.fg == tonumber("16161e", 16) then
      vim.cmd("highlight " .. group .. " guifg=" .. palette.fg_dim)
    end
  end
  clear_background("StatusLine")
  clear_background("StatusLineNC")
end

local function set_markdown_highlights()
  local heading_colors = {
    palette.red,
    palette.orange,
    palette.yellow,
    palette.green,
    palette.cyan,
    palette.purple,
  }

  for level, color in ipairs(heading_colors) do
    merge_highlight("RenderMarkdownH" .. level, { fg = color })
    merge_highlight("RenderMarkdownH" .. level .. "Bg", { bg = "NONE" })
    merge_highlight("@markup.heading." .. level .. ".markdown", { fg = color, bg = "NONE" })
    merge_highlight("markdownH" .. level, { fg = color, bg = "NONE" })
  end

  merge_highlight("RenderMarkdownCode", { bg = "NONE" })
  merge_highlight("RenderMarkdownCodeInline", { bg = "NONE" })
  merge_highlight("RenderMarkdownIndent", { fg = palette.border, bg = "NONE" })
  merge_highlight("RenderMarkdownBullet", { fg = palette.blue })
  merge_highlight("RenderMarkdownCheckboxChecked", { fg = palette.green })
  merge_highlight("RenderMarkdownCheckboxUnchecked", { fg = palette.comment })
end

local function apply_transparency()
  for _, group in ipairs(transparent_groups) do
    clear_background(group)
  end

  for _, group in ipairs(border_groups) do
    merge_highlight(group, { fg = palette.border, bg = "NONE", blend = 30 })
  end

  for _, group in ipairs(selection_groups) do
    merge_highlight(group, { bg = palette.selection, blend = 45 })
  end

  -- Keep Neovim's native popup menu readable.
  vim.o.pumblend = 0
  vim.api.nvim_set_hl(0, "Pmenu", { fg = palette.fg, bg = palette.bg })
  vim.api.nvim_set_hl(0, "PmenuBorder", { fg = palette.border, bg = palette.bg })
  vim.api.nvim_set_hl(0, "PmenuSel", { fg = palette.fg, bg = palette.selection, bold = true })
  vim.api.nvim_set_hl(0, "PmenuSbar", { bg = palette.border })
  vim.api.nvim_set_hl(0, "PmenuThumb", { bg = palette.comment })

  -- Give transparent picker panes a consistent TokyoNight separator and
  -- maintain readable relative line numbers.
  merge_highlight("WinSeparator", { fg = palette.border, bg = "NONE" })
  merge_highlight("SnacksWinSeparator", { fg = palette.border, bg = "NONE" })
  merge_highlight("LineNr", { fg = palette.comment, bg = "NONE" })
  merge_highlight("LineNrAbove", { fg = palette.comment, bg = "NONE" })
  merge_highlight("LineNrBelow", { fg = palette.comment, bg = "NONE" })

  set_markdown_highlights()
  clear_lualine_backgrounds()
end

local group = vim.api.nvim_create_augroup("myvim_transparent_ui", { clear = true })

vim.api.nvim_create_autocmd({ "ColorScheme", "VimEnter" }, {
  group = group,
  callback = apply_transparency,
})

vim.api.nvim_create_autocmd("User", {
  group = group,
  pattern = "VeryLazy",
  callback = function()
    apply_transparency()
    vim.defer_fn(apply_transparency, 50)
  end,
})

vim.api.nvim_create_autocmd("FileType", {
  group = group,
  pattern = { "markdown", "markdown.mdx" },
  callback = function()
    vim.defer_fn(apply_transparency, 50)
  end,
})

local pending_lualine_refresh = false
vim.api.nvim_create_autocmd({ "ModeChanged", "BufEnter", "WinEnter", "VimResized" }, {
  group = group,
  callback = function()
    if pending_lualine_refresh then
      return
    end
    pending_lualine_refresh = true
    vim.defer_fn(function()
      pending_lualine_refresh = false
      clear_lualine_backgrounds()
    end, 80)
  end,
})

-- Also apply once when this module is sourced after the theme.
apply_transparency()

return {}
