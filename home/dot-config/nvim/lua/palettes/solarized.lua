-- Solarized (https://ethanschoonover.com/solarized/) as tokyonight palettes,
-- read by colors/solarized-*.lua and their lualine themes.
--
-- Solarized has eight accents and tokyonight about twenty slots, so slots
-- share them, each taking the accent of its own hue. Nothing new is added:
-- the background slots are Solarized's base2 or base02, or a colour mixed
-- into the background, as tokyonight makes its own tints.

-- Backgrounds, the same in a scheme's own and contrast versions.
local light = {
  bg = "#fdf6e3", -- base3
  highlight = "#eee8d5", -- base2
  -- base1 mixed 60% into the background, 1.7:1. Line numbers, but also the
  -- background of folds, LSP references, the selected menu item and neogit's
  -- selected hunk, and of inline code in Markdown, so it stays close to bg.
  gutter = "#bdc3bb",
  selection = "#bdd6de", -- blue, 30%
  diff_text = "#d2e1e0", -- blue, 20%
}

local dark = {
  bg = "#002b36", -- base03
  highlight = "#073642", -- base02
  gutter = "#2c4d56", -- base01, 50%: 1.7:1
  selection = "#0b4865", -- blue, 30%
  diff_text = "#083e55", -- blue, 20%
}

local function palette(b, c)
  return {
    bg = b.bg,
    bg_dark = b.highlight, -- status line, popups
    bg_dark1 = b.highlight,
    bg_highlight = b.highlight, -- cursor line
    fg = c.fg,
    fg_dark = c.fg_dark,
    fg_gutter = b.gutter,
    comment = c.comment,
    dark3 = c.comment,
    dark5 = c.comment,
    -- Faded code (DiagnosticUnnecessary) and inline code's background.
    terminal_black = b.gutter,
    blue = c.blue,
    blue0 = b.selection, -- search and selection backgrounds
    blue1 = c.blue,
    blue2 = c.cyan,
    blue5 = c.cyan,
    blue6 = c.cyan,
    blue7 = b.diff_text,
    cyan = c.cyan,
    green = c.green,
    green1 = c.cyan,
    green2 = c.green,
    teal = c.cyan,
    magenta = c.violet,
    magenta2 = c.magenta,
    purple = c.magenta,
    orange = c.orange,
    red = c.red,
    red1 = c.red,
    yellow = c.yellow,
    git = { add = c.green, change = c.yellow, delete = c.red },
  }
end

-- Solarized's own accents, the same in light and dark.
local accents = {
  yellow = "#b58900",
  orange = "#cb4b16",
  red = "#dc322f",
  magenta = "#d33682",
  violet = "#6c71c4",
  blue = "#268bd2",
  cyan = "#2aa198",
  green = "#859900",
}

return {
  -- Solarized's own colours. Its accents read at 2.9:1 to 4.3:1 against the
  -- background, and its body text at 4.1:1.
  light = palette(
    light,
    vim.tbl_extend("error", accents, {
      fg = "#657b83", -- base00
      fg_dark = "#657b83",
      comment = "#93a1a1", -- base1
    })
  ),

  -- Each colour darkened, hue kept, to 4.5:1, and body text to 7:1 so that
  -- it stays apart from the comments.
  light_contrast = palette(light, {
    fg = "#46575c", -- base00
    fg_dark = "#586e75", -- base01, 5:1 as it is
    comment = "#697373", -- base1
    yellow = "#8f6c00",
    orange = "#c54815",
    red = "#d5302d",
    magenta = "#ca337d",
    violet = "#6369c0",
    blue = "#1f76b3",
    cyan = "#1f7e77",
    green = "#687900",
  }),

  -- Solarized's own colours. Its comments read at 2.8:1 against the
  -- background, orange, red, magenta and violet at 3.3:1 to 3.4:1, blue at
  -- 4.1:1, and body text at 4.75:1.
  dark = palette(
    dark,
    vim.tbl_extend("error", accents, {
      fg = "#839496", -- base0
      fg_dark = "#839496",
      comment = "#586e75", -- base01
    })
  ),

  -- Each colour below 4.5:1 lightened, hue kept, to 4.5:1, and body text to
  -- 7:1. Yellow, green and cyan read at 4.7:1 as they are.
  dark_contrast = palette(dark, {
    fg = "#a1b6b8", -- base0
    fg_dark = "#93a1a1", -- base1, 5.6:1 as it is
    comment = "#76939c", -- base01
    yellow = "#b58900",
    orange = "#f35b1d",
    red = "#f15a58",
    magenta = "#ee5399",
    violet = "#8387cf",
    blue = "#2993de",
    cyan = "#2aa198",
    green = "#859900",
  }),
}
