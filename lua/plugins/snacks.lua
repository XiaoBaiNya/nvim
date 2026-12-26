-- =========================================================
-- Dashboard Animation
-- =========================================================

local animation_path = vim.fn.stdpath("config") .. "/lua/plugins/animation/dashboard.txt"

local animation_interval = 120
local animation_frames = {}

-- 读取动画帧
do
  local file = io.open(animation_path, "r")
  local current_frame = nil

  for line in file:lines() do
    if line:match("^=== 帧 %d+/%d+ ===$") then
      if current_frame then
        table.insert(animation_frames, current_frame)
      end
      current_frame = {}
    elseif current_frame then
      table.insert(current_frame, line)
    end
  end

  if current_frame then
    table.insert(animation_frames, current_frame)
  end

  file:close()
end

-- 统一帧宽度和高度
local max_width = 0
local max_height = 0

for _, frame in ipairs(animation_frames) do
  max_height = math.max(max_height, #frame)

  for _, line in ipairs(frame) do
    max_width = math.max(max_width, vim.fn.strdisplaywidth(line))
  end
end

for _, frame in ipairs(animation_frames) do
  for i = 1, max_height do
    frame[i] = frame[i] or ""

    local width = vim.fn.strdisplaywidth(frame[i])
    frame[i] = frame[i] .. string.rep(" ", max_width - width)
  end
end

local animation_ns = vim.api.nvim_create_namespace("myvim_dashboard_animation")

local animation_timer
local animation_index = 1
local animation_active

-- 绘制动画
local function draw_frame()
  local active = animation_active
  local frame = animation_frames[animation_index]

  vim.api.nvim_buf_clear_namespace(active.buf, animation_ns, 0, -1)

  for i, line in ipairs(frame) do
    vim.api.nvim_buf_set_extmark(active.buf, animation_ns, active.rows[i], active.cols[i], {
      virt_text = {
        { line, "SnacksDashboardHeader" },
      },
      virt_text_pos = "overlay",
      hl_mode = "replace",
      priority = 200,
    })
  end

  animation_index = animation_index % #animation_frames + 1
end

-- 启动动画
local function start_animation()
  if animation_timer then
    return
  end

  animation_timer = vim.uv.new_timer()

  animation_timer:start(animation_interval, animation_interval, vim.schedule_wrap(draw_frame))
end

-- 停止动画
local function stop_animation()
  if animation_timer then
    animation_timer:stop()
    animation_timer:close()
    animation_timer = nil
  end

  if animation_active then
    vim.api.nvim_buf_clear_namespace(animation_active.buf, animation_ns, 0, -1)
  end

  animation_active = nil
  animation_index = 1
end

-- 自定义 Dashboard Header
local function dashboard_header()
  return {
    header = table.concat(animation_frames[1], "\n"),
    align = "center",
    padding = 2,

    render = function(d, position)
      local rows = {}
      local cols = {}

      for i, line in ipairs(animation_frames[1]) do
        local row = position[1] + i - 1
        local start_col = d.lines[row]:find(line, 1, true)

        rows[i] = row - 1
        cols[i] = start_col - 1
      end

      animation_active = {
        buf = d.buf,
        rows = rows,
        cols = cols,
      }

      vim.schedule(start_animation)
    end,
  }
end

-- Dashboard 关闭时停止动画
vim.api.nvim_create_autocmd("User", {
  pattern = "SnacksDashboardClosed",
  callback = stop_animation,
})

vim.api.nvim_create_autocmd("VimLeavePre", {
  callback = stop_animation,
})

-- =========================================================
-- Snacks.nvim
-- =========================================================

return {
  "folke/snacks.nvim",
  priority = 1000,
  lazy = false,

  opts = {
    picker = {
      sources = {
        files = {
          hidden = true, -- 显示隐藏文件
        },
      },
    },

    dashboard = {
      enabled = true,

      preset = {},

      sections = {
        --{
        --icon = " ",
        --key = "e",
        --desc = "Explorer",
        --action = ":lua Snacks.explorer({ cwd = LazyVim.root() })",
        --},

        dashboard_header,

        { pane = 2, icon = " ", title = "Keymaps", section = "keys", indent = 2, padding = 1 },
        { pane = 2, icon = " ", title = "Recent Files", section = "recent_files", indent = 2, padding = 1 },
        { pane = 2, icon = " ", title = "Projects", section = "projects", indent = 2, padding = 1 },

        {
          pane = 2,
          icon = " ",
          title = "Git Status",
          section = "terminal",
          enabled = function()
            return require("snacks.git").get_root() ~= nil
          end,
          cmd = "git status --short --branch --renames",
          height = 5,
          padding = 1,
          ttl = 5 * 60,
          indent = 3,
        },

        { pane = 2, section = "startup" },
      },
    },

    image = {
      enabled = true,
      formats = {
        "png",
        "jpg",
        "jpeg",
        "gif",
        "bmp",
        "webp",
        "svg",
        "ico",
        "avif",
        "cur",
        "tiff",
        "tif",
        "ppm",
        "pgm",
        "pbm",
        "apng",
        "pdf",
      },
      convert = {
        magick = {
          pdf = {
            "-density",
            "192",
            "{src}[{page}]",
            "-background",
            "white",
            "-alpha",
            "remove",
            "-trim",
          },
        },
      },
      doc = {
        enabled = true,
        inline = true,
        float = true,
      },
    },

    terminal = {
      enabled = true,
      win = { style = "terminal" },
    },
  },

  -- 设置 Dashboard 自定义颜色
  config = function(_, opts)
    require("snacks").setup(opts)

    vim.api.nvim_set_hl(0, "SnacksDashboardHeader", {
      fg = "#f2b3ff",
      bold = true,
    })

    vim.api.nvim_set_hl(0, "SnacksDashboardIcon", {
      fg = "#8EB8F2",
      bold = true,
    })

    vim.api.nvim_set_hl(0, "SnacksDashboardDesc", {
      fg = "#d7c6ff",
      bold = true,
    })

    vim.api.nvim_set_hl(0, "SnacksDashboardKey", {
      fg = "#fe9550",
      bold = true,
    })
  end,
}
