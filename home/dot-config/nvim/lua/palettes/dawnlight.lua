-- The dawnlight palettes, read by colors/dawnlight*.lua and their lualine
-- themes (see lua/palette_scheme.lua).
--
-- The colours are dawnfox's (nightfox.nvim's palette/dawnfox.lua), with the
-- darker yellow from init.lua. Each slot holds the dawnfox colour of the same
-- hue as tokyonight's.

local function palette(c)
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
    comment = c.comment,
    dark3 = c.fg3,
    dark5 = c.comment,
    -- Faded code (DiagnosticUnnecessary) and inline code's background.
    terminal_black = "#c6beb5",
    blue = "#286983",
    blue0 = "#b8cece", -- search and selection backgrounds
    blue1 = c.blue_bright,
    blue2 = c.cyan,
    blue5 = c.cyan_bright,
    blue6 = c.cyan_bright,
    blue7 = "#d0d8d8", -- diff text background
    cyan = c.cyan,
    green = c.green,
    green1 = c.cyan_dim,
    green2 = "#597668", -- green, dim
    teal = c.cyan_dim,
    magenta = c.magenta,
    magenta2 = c.pink,
    purple = c.pink,
    orange = c.orange,
    red = c.red,
    red1 = "#a5576d", -- red, dim
    yellow = c.yellow,
    git = { add = c.green, change = c.yellow, delete = c.red },
  }
end

return {
  dawnlight = palette({
    comment = "#9893a5",
    fg3 = "#a8a3b3",
    blue_bright = "#2d81a3",
    cyan = "#56949f",
    cyan_bright = "#5ca7b4",
    cyan_dim = "#50848c",
    green = "#618774",
    magenta = "#907aa9",
    pink = "#d685af",
    orange = "#d7827e",
    red = "#b4637a",
    yellow = "#b07627",
  }),

  -- Each colour darkened, hue kept, to 4.5:1 against the background, and fg3
  -- (non-text characters) to 2.8:1. The colours that already read at 4.5:1,
  -- dawnfox's text, blue and dim shades, are the same.
  contrast = palette({
    comment = "#726c83",
    fg3 = "#9690a3",
    blue_bright = "#297696",
    cyan = "#44767f",
    cyan_bright = "#417882",
    cyan_dim = "#47777e",
    green = "#557766",
    magenta = "#7d6499",
    pink = "#aa5182",
    orange = "#b2534d",
    red = "#a2596e",
    yellow = "#956420",
  }),
}
