-- The dawnlight palette, read by colors/dawnlight.lua and its lualine theme
-- (see lua/palette_scheme.lua).
--
-- The colours are dawnfox's (nightfox.nvim's palette/dawnfox.lua), with the
-- darker yellow from init.lua. Each slot holds the dawnfox colour of the same
-- hue as tokyonight's.

return {
  bg = "#faf4ed",
  bg_dark = "#ebe5df", -- status line, popups
  bg_dark1 = "#ebe0df",
  bg_highlight = "#ebdfe4", -- cursor line
  fg = "#575279",
  fg_dark = "#625c87",
  -- Line numbers, but also the background of folds, LSP references, the
  -- selected menu item and neogit's selected hunk, so it stays close to bg:
  -- a grey in the background's own hue, as dawnfox's greys are blue.
  fg_gutter = "#c6beb5",
  comment = "#9893a5",
  dark3 = "#a8a3b3",
  dark5 = "#9893a5",
  -- Faded code (DiagnosticUnnecessary) and inline code's background.
  terminal_black = "#c6beb5",
  blue = "#286983",
  blue0 = "#b8cece", -- search and selection backgrounds
  blue1 = "#2d81a3",
  blue2 = "#56949f",
  blue5 = "#5ca7b4",
  blue6 = "#5ca7b4",
  blue7 = "#d0d8d8", -- diff text background
  cyan = "#56949f",
  green = "#618774",
  green1 = "#50848c",
  green2 = "#597668",
  teal = "#50848c",
  magenta = "#907aa9",
  magenta2 = "#d685af",
  purple = "#d685af",
  orange = "#d7827e",
  red = "#b4637a",
  red1 = "#a5576d",
  yellow = "#b07627",
  git = { add = "#618774", change = "#b07627", delete = "#b4637a" },
}
