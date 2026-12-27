-- The teranight palette, read by colors/teranight.lua and its lualine theme
-- (see lua/palette_scheme.lua).
--
-- The colours are terafox's (nightfox.nvim's palette/terafox.lua). Each slot
-- holds the terafox colour that plays the same part as tokyonight's, the
-- base shade or the brighter one as tokyonight's is.

return {
  bg = "#152528",
  bg_dark = "#0f1c1e", -- status line, popups
  bg_dark1 = "#0f1c1e",
  bg_highlight = "#254147", -- cursor line
  fg = "#e6eaea",
  fg_dark = "#cbd9d8",
  -- Line numbers, but also the background of folds, LSP references, the
  -- selected menu item and neogit's selected hunk, so it stays close to bg.
  fg_gutter = "#2d4f56",
  comment = "#6d7f8b",
  dark3 = "#587b7b",
  dark5 = "#6d7f8b",
  -- Bright black, faded code and inline code's background.
  terminal_black = "#4e5157",
  blue = "#5a93aa",
  blue0 = "#425e5e", -- search and selection backgrounds
  blue1 = "#73a3b7",
  blue2 = "#a1cdd8",
  blue5 = "#afd4de",
  blue6 = "#afd4de",
  blue7 = "#466066", -- diff text background: cyan, 35%
  cyan = "#a1cdd8",
  green = "#7aa4a1",
  green1 = "#8eb2af",
  green2 = "#7aa4a1",
  teal = "#7aa4a1",
  magenta = "#b97490",
  magenta2 = "#ad5c7c",
  purple = "#cb7985", -- pink
  orange = "#ff8349",
  red = "#eb746b",
  red1 = "#e85c51",
  yellow = "#fda47f",
  git = { add = "#7aa4a1", change = "#fda47f", delete = "#e85c51" },
}
