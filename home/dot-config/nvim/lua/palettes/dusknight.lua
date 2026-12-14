-- The dusknight palette, read by colors/dusknight.lua and its lualine theme
-- (see lua/palette_scheme.lua).
--
-- The colours are duskfox's (nightfox.nvim's palette/duskfox.lua). Each slot
-- holds the duskfox colour that plays the same part as tokyonight's, the
-- base shade or the brighter one as tokyonight's is.

return {
  bg = "#232136",
  bg_dark = "#191726", -- status line, popups
  bg_dark1 = "#191726",
  bg_highlight = "#373354", -- cursor line
  fg = "#e0def4",
  fg_dark = "#cdcbe0",
  -- Line numbers, but also the background of folds, LSP references, the
  -- selected menu item and neogit's selected hunk, so it stays close to bg.
  fg_gutter = "#4b4673",
  comment = "#817c9c",
  dark3 = "#6e6a86",
  dark5 = "#817c9c",
  -- Bright black, faded code and inline code's background.
  terminal_black = "#47407d",
  blue = "#569fba",
  blue0 = "#63577d", -- search and selection backgrounds
  blue1 = "#65b1cd",
  blue2 = "#9ccfd8",
  blue5 = "#a6dae3",
  blue6 = "#a6dae3",
  blue7 = "#37536b", -- diff text background: blue, 40%
  cyan = "#9ccfd8",
  green = "#a3be8c",
  green1 = "#b1d196",
  green2 = "#a3be8c",
  teal = "#a3be8c",
  magenta = "#ccb1ed",
  magenta2 = "#c4a7e7",
  purple = "#eb98c3", -- pink
  orange = "#ea9a97",
  red = "#f083a2",
  red1 = "#eb6f92",
  yellow = "#f6c177",
  git = { add = "#a3be8c", change = "#f6c177", delete = "#eb6f92" },
}
