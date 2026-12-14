-- Colorschemes that are only a palette: each hands its palette (from
-- lua/palettes/) to tokyonight, which is maintained, covers far more plugins
-- than most themes, and builds every highlight from it. A scheme is a
-- one-line colors/<name>.lua and lua/lualine/themes/<name>.lua.

local M = {}

-- The palette is registered as a tokyonight style rather than set in
-- on_colors, because tokyonight derives the diff, selection and border
-- colours from the palette before on_colors runs. It gets a copy, because it
-- writes into the palette it is given.
--
-- background is "light" or "dark".
function M.colorscheme(name, palette, background)
  require("tokyonight.colors").styles[name] = function()
    return vim.deepcopy(palette)
  end

  local opts = require("tokyonight.config").extend()
  opts.style = name
  require("tokyonight.theme").setup(opts)
  vim.g.colors_name = name
  -- Plugins that derive colours, like codediff, read 'background' to tell
  -- light from dark. Setting it reloads the current scheme, which is this one
  -- once colors_name is set, as nightfox does; follow_background in init.lua
  -- ignores it.
  vim.o.background = background
end

-- Dawnfox's lualine design (nightfox.nvim's lua/nightfox/util/lualine.lua):
-- each mode's colour fills section a, and section b has it faded into the
-- status line background.
function M.lualine(c)
  local blend = require("tokyonight.util").blend

  local function mode(color)
    return {
      a = { bg = color, fg = c.bg_dark, gui = "bold" },
      b = { bg = blend(color, 0.3, c.bg_dark), fg = c.fg },
    }
  end

  local theme = {
    normal = mode(c.blue),
    insert = mode(c.green),
    command = mode(c.yellow),
    visual = mode(c.magenta),
    replace = mode(c.red),
    terminal = mode(c.orange),
    inactive = {
      a = { bg = c.bg_dark, fg = c.blue },
      b = { bg = c.bg_dark, fg = c.fg_gutter, gui = "bold" },
      c = { bg = c.bg_dark, fg = c.comment },
    },
  }
  theme.normal.c = { bg = c.bg_dark, fg = c.fg_dark }
  return theme
end

return M
