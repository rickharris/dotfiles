-- # Core vim

vim.loader.enable()

-- Language servers, formatters and linters are installed by mise, not by a
-- Neovim plugin. Putting its shims first on PATH means each tool is resolved
-- for the directory it is started in: the version a project's mise.toml asks
-- for where there is one, and the global default from
-- ~/.config/mise/config.toml everywhere else. A project that pins a tool has
-- to be trusted and installed (`mise trust && mise install`) for that to work.
vim.env.PATH = vim.env.HOME .. "/.local/share/mise/shims:" .. vim.env.PATH

vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

vim.o.autowrite = true
vim.o.breakindent = true
vim.o.confirm = true
vim.o.cursorline = true
vim.o.expandtab = true
vim.o.ignorecase = true
vim.o.inccommand = "split"
vim.o.incsearch = true
vim.o.laststatus = 3
vim.o.list = true
vim.o.number = true
vim.o.relativenumber = true
vim.o.scrolloff = 10
vim.o.shiftwidth = 2
vim.o.showmode = false
vim.o.signcolumn = "yes"
vim.o.smartcase = true
vim.o.splitbelow = true
vim.o.splitright = true
vim.o.tabstop = 2
vim.o.undofile = true
vim.o.undolevels = 10000
vim.opt.listchars = { tab = "» ", trail = "·", nbsp = "␣" }

vim.filetype.add({
  pattern = { [".*/ghostty/config"] = "conf" },
  filename = {
    ["Brewfile"] = "ruby",
    ["dot-gitconfig"] = "gitconfig",
    ["dot-zshrc"] = "zsh",
  },
})

-- Clear search highlighting and multicursors: Neovim's <C-L> does both, but
-- <C-l> moves between windows here.
local multicursor_ns = vim.api.nvim_create_namespace("nvim.multicursor")
vim.keymap.set("n", "<Esc>", function()
  vim.cmd.nohlsearch()
  vim.api.nvim_buf_clear_namespace(0, multicursor_ns, 0, -1)
end)
vim.keymap.set({ "n", "v" }, "<leader>y", '"+y')
vim.keymap.set({ "n", "v" }, "<leader>p", '"+p')
vim.keymap.set({ "n", "v" }, "<leader>P", '"+P')

-- # Build hooks

-- Registered before vim.pack.add so the install events fired during a fresh
-- setup are caught, not just later updates.
vim.api.nvim_create_autocmd("PackChanged", {
  callback = function(ev)
    local name, kind = ev.data.spec.name, ev.data.kind
    if kind ~= "install" and kind ~= "update" then
      return
    end
    if name == "fff.nvim" then
      if not ev.data.active then
        vim.cmd.packadd("fff.nvim")
      end
      require("fff.download").download_or_build_binary()
    elseif name == "nvim-treesitter" then
      if not ev.data.active then
        vim.cmd.packadd("nvim-treesitter")
      end
      -- This is what :TSUpdate runs. Without a UI (`dot install`), block until
      -- the parsers are rebuilt, or quitting kills the builds mid-flight.
      local ts_update =
        require("nvim-treesitter").update(nil, { summary = true })
      if #vim.api.nvim_list_uis() == 0 then
        ts_update:wait(300000)
      end
    end
  end,
})

vim.pack.add({
  "https://github.com/akinsho/bufferline.nvim",
  "https://github.com/b0o/SchemaStore.nvim",
  "https://github.com/brenoprata10/nvim-highlight-colors",
  "https://github.com/cajames/copy-reference.nvim",
  "https://github.com/dmtrKovalenko/fff.nvim",
  "https://github.com/EdenEast/nightfox.nvim",
  "https://github.com/esmuellert/codediff.nvim",
  "https://github.com/femiagbabiaka/fff-snacks.nvim",
  "https://github.com/folke/lazydev.nvim",
  "https://github.com/folke/noice.nvim",
  "https://github.com/folke/sidekick.nvim",
  "https://github.com/folke/snacks.nvim",
  "https://github.com/folke/tokyonight.nvim",
  "https://github.com/folke/which-key.nvim",
  "https://github.com/gbprod/yanky.nvim",
  "https://github.com/georgeguimaraes/review.nvim",
  "https://github.com/kylechui/nvim-surround",
  "https://github.com/ldelossa/gh.nvim",
  "https://github.com/ldelossa/litee.nvim",
  "https://github.com/lewis6991/gitsigns.nvim",
  "https://github.com/MagicDuck/grug-far.nvim",
  "https://github.com/marilari88/neotest-vitest",
  "https://github.com/MeanderingProgrammer/render-markdown.nvim",
  "https://github.com/MunifTanjim/nui.nvim",
  "https://github.com/NeogitOrg/neogit",
  "https://github.com/neovim/nvim-lspconfig",
  "https://github.com/nvim-lualine/lualine.nvim",
  "https://github.com/nvim-lua/plenary.nvim",
  "https://github.com/nvim-mini/mini.files",
  "https://github.com/nvim-mini/mini.icons",
  "https://github.com/nvim-neotest/neotest",
  "https://github.com/nvim-neotest/neotest-jest",
  "https://github.com/nvim-neotest/nvim-nio",
  "https://github.com/nvim-treesitter/nvim-treesitter",
  "https://github.com/pwntester/octo.nvim",
  "https://github.com/rafamadriz/friendly-snippets",
  -- These two follow releases, not a branch. The tag is exact, not a range,
  -- so that Renovate can read which release is in use and propose the next;
  -- it changes the tag here and the commit in the lockfile together.
  {
    src = "https://github.com/saghen/blink.cmp",
    version = "v1.10.2",
  },
  "https://github.com/smart-splits-nvim/backend-ghostty",
  {
    src = "https://github.com/smart-splits-nvim/smart-splits.nvim",
    version = "v3.0.0",
  },
  "https://github.com/stevearc/conform.nvim",
  "https://github.com/stevearc/overseer.nvim",
  "https://github.com/windwp/nvim-autopairs",
})

-- vim.pack keeps the lockfile in sync with what is on disk, so a plugin
-- dropped from the list above stays locked until it is deleted. Prune anything
-- not added above; this must stay after the only vim.pack.add() call.
do
  local stale = {} ---@type string[]
  for _, p in ipairs(vim.pack.get(nil, { info = false })) do
    if not p.active then
      stale[#stale + 1] = p.spec.name
    end
  end
  if #stale > 0 then
    vim.pack.del(stale)
  end
end

-- Shared, config-agnostic local modules (see ~/.config/nvim-shared).
vim.opt.runtimepath:append(vim.fn.expand("~/.config/nvim-shared"))

-- # LSP & diagnostics

vim.diagnostic.config({
  virtual_text = { prefix = "●" },
  signs = {
    text = {
      [vim.diagnostic.severity.ERROR] = "󰅚 ",
      [vim.diagnostic.severity.WARN] = "󰀪 ",
      [vim.diagnostic.severity.INFO] = "󰋽 ",
      [vim.diagnostic.severity.HINT] = "󰌶 ",
    },
  },
  jump = {
    on_jump = function(_, bufnr)
      vim.diagnostic.open_float({
        bufnr = bufnr,
        scope = "cursor",
        focus = false,
      })
    end,
  },
})

vim.api.nvim_create_autocmd("FileType", {
  pattern = "lua",
  once = true,
  callback = function()
    require("lazydev").setup({
      library = {
        { path = "${3rd}/luv/library", words = { "vim%.uv" } },
      },
    })
  end,
})

vim.lsp.config("cssls", {
  init_options = {
    provideFormatter = false,
  },
})

vim.lsp.config("lua_ls", {
  ---@module 'lspconfig'
  ---@type lspconfig.settings.lua_ls
  settings = {
    Lua = {
      semantic = { enable = false },
      diagnostics = { libraryFiles = "Disable" },
      format = { enable = false },
    },
  },
})

vim.lsp.config("jsonls", {
  ---@module 'lspconfig'
  ---@type lspconfig.settings.jsonls
  settings = {
    json = {
      format = { enable = true },
      schemas = require("schemastore").json.schemas(),
      validate = { enable = true },
    },
  },
})

vim.lsp.config("vtsls", {
  on_attach = function(client)
    client.server_capabilities.documentFormattingProvider = false
    client.server_capabilities.documentRangeFormattingProvider = false
  end,
  settings = { vtsls = { autoUseWorkspaceTsdk = true } },
})

vim.lsp.config("cssmodules_ls", {
  settings = { capabilities = { definitionProvider = false } },
})

local oxlint_base_on_attach = vim.lsp.config.oxlint.on_attach
vim.lsp.config("oxlint", {
  cmd = function(dispatchers, config)
    local cmd = "oxlint"
    if (config or {}).root_dir then
      -- Workspace dependencies may be hoisted above the package's LSP root.
      for _, candidate in
        ipairs(vim.fs.find("node_modules/.bin/oxlint", {
          path = config.root_dir,
          upward = true,
          limit = math.huge,
        }))
      do
        if vim.fn.executable(candidate) == 1 then
          cmd = candidate
          break
        end
      end
    end
    return vim.lsp.rpc.start({ cmd, "--lsp" }, dispatchers)
  end,
  on_attach = function(client, bufnr)
    if not oxlint_base_on_attach then
      return
    end

    oxlint_base_on_attach(client, bufnr)
    vim.api.nvim_create_autocmd("BufWritePre", {
      buffer = bufnr,
      command = "LspOxlintFixAll",
    })
  end,
})

local eslint_base_on_attach = vim.lsp.config.eslint.on_attach
vim.lsp.config("eslint", {
  -- Fixes run on save below, so the server need not format as well.
  settings = { format = false },
  on_attach = function(client, bufnr)
    if not eslint_base_on_attach then
      return
    end

    eslint_base_on_attach(client, bufnr)
    vim.api.nvim_create_autocmd("BufWritePre", {
      buffer = bufnr,
      command = "LspEslintFixAll",
    })
  end,
})

local stylelint_base_on_attach = vim.lsp.config.stylelint_lsp.on_attach
vim.lsp.config("stylelint_lsp", {
  on_attach = function(client, bufnr)
    if not stylelint_base_on_attach then
      return
    end

    stylelint_base_on_attach(client, bufnr)
    vim.api.nvim_create_autocmd("BufWritePre", {
      buffer = bufnr,
      command = "LspStylelintFixAll",
    })
  end,
})

vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(event)
    local client = vim.lsp.get_client_by_id(event.data.client_id)
    local bufmap = function(lhs, rhs, desc)
      vim.keymap.set("n", lhs, rhs, { buffer = event.buf, desc = desc })
    end

    if
      client
      and client:supports_method(
        vim.lsp.protocol.Methods.textDocument_definition,
        event.buf
      )
    then
      bufmap("gd", vim.lsp.buf.definition, "Go to definition")
    end

    ---@param jump_opts vim.diagnostic.JumpOpts
    local function jump(jump_opts)
      vim.diagnostic.jump(vim.tbl_extend("force", { float = true }, jump_opts))
    end

    bufmap("]d", function()
      jump({ count = 1 })
    end, "Next diagnostic")
    bufmap("[d", function()
      jump({ count = -1 })
    end, "Previous diagnostic")
    bufmap("]D", function()
      jump({ count = -1, pos = { 0, 0 } })
    end, "Last diagnostic")
    bufmap("[D", function()
      jump({ count = 1, pos = { 0, 0 } })
    end, "First diagnostic")

    local sev = vim.diagnostic.severity
    bufmap("]e", function()
      jump({ count = 1, severity = sev.ERROR })
    end, "Next error")
    bufmap("[e", function()
      jump({ count = -1, severity = sev.ERROR })
    end, "Previous error")
    bufmap("]E", function()
      jump({ count = -1, pos = { 0, 0 }, severity = sev.ERROR })
    end, "Last error")
    bufmap("[E", function()
      jump({ count = 1, pos = { 0, 0 }, severity = sev.ERROR })
    end, "First error")
    bufmap("]w", function()
      jump({ count = 1, severity = sev.WARN })
    end, "Next warning")
    bufmap("[w", function()
      jump({ count = -1, severity = sev.WARN })
    end, "Previous warning")
    bufmap("]W", function()
      jump({ count = -1, pos = { 0, 0 }, severity = sev.WARN })
    end, "Last warning")
    bufmap("[W", function()
      jump({ count = 1, pos = { 0, 0 }, severity = sev.WARN })
    end, "First warning")
  end,
})

-- # Plugin setups

-- ## Language servers

-- mise's own server starts for every TOML file but answers only for mise
-- config files, beside taplo and oxfmt. It leaves formatting to them.
vim.lsp.config("mise", { init_options = { formatting = false } })

-- Every server here needs its executable in ~/.config/mise/config.toml, apart
-- from mise, which is the mise binary itself (2026.10.18 or later).
vim.lsp.enable({
  "bashls",
  "copilot",
  "cssls",
  "cssmodules_ls",
  "eslint",
  "graphql",
  "html",
  "jsonls",
  "lua_ls",
  "marksman",
  "mise",
  "oxfmt",
  "oxlint",
  "rumdl",
  "stylelint_lsp",
  "stylua",
  "taplo",
  "vtsls",
})

-- ## Conform formatting

require("conform").setup({
  default_format_opts = { lsp_format = "fallback" },
  format_on_save = { timeout_ms = 500 },
  formatters = {
    -- Only in projects with a prettier config
    prettier = { require_cwd = true },
  },
  formatters_by_ft = {
    css = { "prettier" },
    graphql = { "prettier" },
    handlebars = { "prettier" },
    html = { "prettier" },
    javascript = { "prettier" },
    javascriptreact = { "prettier" },
    json = { "prettier" },
    json5 = { "prettier" },
    jsonc = { "prettier" },
    less = { "prettier" },
    markdown = { "prettier" },
    scss = { "prettier" },
    sh = { "shfmt", "shellcheck" },
    typescript = { "prettier" },
    typescriptreact = { "prettier" },
    vue = { "prettier" },
    yaml = { "prettier" },
  },
})
vim.o.formatexpr = "v:lua.require'conform'.formatexpr()"

-- ## Icons (must run before any plugin that requires nvim-web-devicons)

require("mini.icons").setup()
require("mini.icons").mock_nvim_web_devicons()

-- ## Colors

require("nightfox").setup({
  options = {
    modules = {
      neogit = false,
    },
    styles = {
      comments = "italic",
    },
  },
  palettes = {
    dawnfox = {
      -- The default dawnfox yellow does not have enough contrast for my eyes.
      -- These values are the colors from the theme, shaded down by 0.25.
      yellow = {
        base = "#b07627",
        bright = "#b37e35",
        dim = "#a66c1b",
      },
    },
  },
  groups = {
    all = {
      -- Nightfox themes set `NormalFloat` to have a darker background color to
      -- contrast it to the standard background color, but float border and
      -- title have the normal background. This results in a weird two-tone
      -- theme for floating windows. I prefer to have NormalFloat, FloatBorder,
      -- and FloatTitle to all have matching styles.
      FloatBorder = {
        link = "NormalFloat",
      },
      FloatTitle = {
        link = "NormalFloat",
      },
    },
  },
})

---@diagnostic disable-next-line: missing-fields
require("tokyonight").setup({ style = "moon" })
-- The colorscheme follows 'background', which Neovim sets from the terminal's
-- background color, at startup and whenever the terminal reports a theme
-- change. So Neovim is light or dark when the terminal is.
--
-- A colorscheme sets 'background' too, while it loads, to say whether it is
-- light or dark: that is not a theme change, and must not load another, or
-- the two fight (dawnfox did: loading another runs `hi clear`, which unsets
-- g:colors_name, so the next colorscheme skipped its own `hi clear` and kept
-- nightfox's groups). Setting 'background' also reloads the current
-- colorscheme, so loads nest, and are counted.
local loading = 0
vim.api.nvim_create_autocmd("ColorSchemePre", {
  callback = function()
    loading = loading + 1
    -- Should a colorscheme fail before ColorScheme, start over next time.
    vim.schedule(function()
      loading = 0
    end)
  end,
})
vim.api.nvim_create_autocmd("ColorScheme", {
  callback = function()
    loading = math.max(loading - 1, 0)
  end,
})

---@param background string 'background' as the terminal or the user set it
local function follow_background(background)
  local name = background == "light" and "dawnlight" or "tokyonight-moon"
  if vim.g.colors_name == name then
    return
  end
  -- A colorscheme only runs `hi clear` itself when g:colors_name is set.
  -- Without it, plugins that define default highlights (bufferline) keep the
  -- old theme's colors.
  vim.cmd("hi clear")
  vim.cmd.colorscheme(name)
end
vim.api.nvim_create_autocmd("OptionSet", {
  pattern = "background",
  -- Nested, so that loading the colorscheme fires ColorScheme for plugins.
  nested = true,
  callback = function()
    -- A report of the same background keeps a colorscheme picked by hand.
    if loading == 0 and vim.v.option_old ~= vim.v.option_new then
      -- 'background' itself may since have been set back by the colorscheme
      -- that Neovim reloaded.
      follow_background(vim.v.option_new)
    end
  end,
})
follow_background(vim.o.background)

-- ## Core UI

require("which-key").setup()

require("snacks").setup({
  dashboard = {
    preset = {
      header = table.concat({
        [[                               __                ]],
        [[  ___     ___    ___   __  __ /\_\    ___ ___    ]],
        [[ / _ `\  / __`\ / __`\/\ \/\ \\/\ \  / __` __`\  ]],
        [[/\ \/\ \/\  __//\ \_\ \ \ \_/ |\ \ \/\ \/\ \/\ \ ]],
        [[\ \_\ \_\ \____\ \____/\ \___/  \ \_\ \_\ \_\ \_\]],
        [[ \/_/\/_/\/____/\/___/  \/__/    \/_/\/_/\/_/\/_/]],
      }, "\n"),
      keys = {
        {
          desc = "Find files",
          icon = " ",
          label = "SPC SPC",
          action = "<leader><leader>",
        },
        {
          desc = "Search and replace",
          icon = " ",
          label = "SPC s",
          action = "<leader>s",
        },
        { desc = "Git", icon = " ", label = "SPC gg", action = "<leader>gg" },
        {
          desc = "Projects",
          icon = " ",
          label = "SPC p",
          action = "<leader>p",
        },
      },
    },
    -- Default sections include a `startup` section that requires lazy.nvim's
    -- lazy.stats module. We're on vim.pack, so omit it.
    sections = {
      { section = "header" },
      { section = "keys", gap = 1, padding = 1 },
    },
  },
  indent = { enabled = true },
  notifier = { enabled = true },
  picker = {
    enabled = true,
    sources = { files = { hidden = true } },
  },
  statuscolumn = { enabled = true },
})

require("lualine").setup({
  options = {
    globalstatus = true,
    disabled_filetypes = { statusline = { "snacks_dashboard" } },
    component_separators = { left = "", right = "" },
    section_separators = { left = "", right = "" },
  },
  sections = {
    lualine_b = { { "branch", icon = "" } },
    lualine_c = { "filename", "diagnostics" },
    lualine_x = {
      {
        function()
          return require("pr_reviews").statusline()
        end,
      },
      "diff",
      "filetype",
    },
  },
})

require("bufferline").setup({
  -- Make background tabs recede, so that only the current tab stands out.
  -- Bufferline calls this at setup and whenever the colorscheme changes.
  highlights = function(defaults)
    -- Give them the bar's own color, which leaves only the current tab with
    -- a shape.
    local hls = vim.deepcopy(defaults.highlights)
    local tab_bg, bar_bg = hls.background.bg, hls.fill.bg
    for _, hl in pairs(hls) do
      if hl.bg == tab_bg then
        hl.bg = bar_bg
      end
    end

    -- Color their file icons like their names. Icon groups are not part of
    -- this table, but bufferline defines them as defaults, named after the
    -- mini.icons group they copy, so a definition here takes precedence.
    local icon_colors = {
      "Azure",
      "Blue",
      "Cyan",
      "Green",
      "Grey",
      "Orange",
      "Purple",
      "Red",
      "Yellow",
    }
    for _, color in ipairs(icon_colors) do
      local group = "BufferLineMiniIcons" .. color
      vim.api.nvim_set_hl(0, group, { link = "BufferLineBackground" })
    end

    return hls
  end,
  options = {
    always_show_bufferline = false,
    diagnostics = "nvim_lsp",
    separator_style = "slant",
    close_command = function(n)
      Snacks.bufdelete(n)
    end,
    groups = {
      items = {
        require("bufferline.groups").builtin.pinned:with({ icon = "󰐃 " }),
      },
    },
  },
})

require("noice").setup({
  lsp = {
    override = {
      ["vim.lsp.util.convert_input_to_markdown_lines"] = true,
      ["vim.lsp.util.stylize_markdown"] = true,
    },
  },
  presets = {
    bottom_search = true,
    command_palette = true,
    long_message_to_split = true,
    inc_rename = false,
    lsp_doc_border = true,
  },
})

-- ## Windows

-- At an editor edge, hand movement and resizing to Ghostty panes. The keys
-- here must match the `nvim/` key table in ~/.config/ghostty/config.
require("smart-splits").setup({
  mux = { backend = "smart-splits-backend-ghostty", warn_if_unusable = true },
  move = { at_edge = "stop", same_row = false },
  resize = { amount = 2, ignored_events = {} },
})

-- The backend looks up its Ghostty terminal asynchronously and starts a
-- long-lived osascript helper when the answer arrives. If Neovim has begun
-- exiting by then (`nvim --headless +q`, as `dot install` runs it, or a very
-- quick `:q`), the backend's own cleanup has already run, nothing stops the
-- helper, and Neovim waits on it forever. So refuse to start it once exit is
-- under way.
do
  local transport = require("smart-splits-backend-ghostty.transport")
  local start = transport.start
  ---@diagnostic disable-next-line: duplicate-set-field
  transport.start = function()
    if vim.v.exiting ~= vim.NIL then
      return false
    end
    return start()
  end
end

-- ## Editing

require("nvim-autopairs").setup({
  disable_filetype = { "snacks_picker_input", "grug-far" },
})
require("nvim-surround").setup({})
require("yanky").setup({})
require("copy-reference").setup({})
require("nvim-highlight-colors").setup({})

-- ## Completion

require("blink.cmp").setup({
  completion = { documentation = { auto_show = true } },
  fuzzy = { implementation = "prefer_rust" },
  cmdline = { enabled = false },
  -- Insert-mode <tab>: snippet jump, else sidekick next-edit, else accept
  -- the Copilot inline suggestion (same chain as LazyVim's ai extras).
  keymap = {
    ["<Tab>"] = {
      "snippet_forward",
      function()
        if require("sidekick").nes_jump_or_apply() then
          return true
        end
        return vim.lsp.inline_completion.get()
      end,
      "fallback",
    },
  },
  sources = {
    default = { "lazydev", "lsp", "path", "snippets", "buffer" },
    providers = {
      lazydev = {
        name = "LazyDev",
        module = "lazydev.integrations.blink",
        score_offset = 100,
      },
    },
  },
})

-- ## Treesitter

local ts_install = require("nvim-treesitter").install({
  "bash",
  "css",
  "git_config",
  "gitattributes",
  "gitcommit",
  "git_rebase",
  "gitignore",
  "graphql",
  "html",
  "javascript",
  "jsdoc",
  "json5",
  "lua",
  "luap",
  "markdown",
  "markdown_inline",
  "regex",
  "tsx",
  "typescript",
  "vim",
  "yaml",
})

-- When bootstrapping headlessly (`dot`), block until parsers finish
-- installing so quitting doesn't kill the downloads mid-flight.
if #vim.api.nvim_list_uis() == 0 then
  ts_install:wait(300000)
end

vim.api.nvim_create_autocmd("FileType", {
  callback = function(args)
    if pcall(vim.treesitter.start, args.buf) then
      vim.bo[args.buf].indentexpr =
        "v:lua.require('nvim-treesitter').indentexpr()"
    end
  end,
})

-- ## Files / search

require("mini.files").setup({
  mappings = { synchronize = "<cr>" },
})

require("grug-far").setup({ transient = true })

-- The PackChanged hook only fires on install/update, so recover here if a
-- previous session was interrupted before the binary landed on disk.
local fff_download = require("fff.download")
if not vim.uv.fs_stat(fff_download.get_binary_path()) then
  fff_download.download_or_build_binary()
end

require("fff").setup({ prompt = " " })
require("fff-snacks").setup()

-- ## Git

require("gitsigns").setup({
  on_attach = function(bufnr)
    local gs = require("gitsigns")
    local function map(mode, l, r, desc)
      vim.keymap.set(mode, l, r, { buffer = bufnr, desc = desc })
    end

    map("n", "]c", function()
      if vim.wo.diff then
        vim.cmd.normal({ "]c", bang = true })
      else
        gs.nav_hunk("next")
      end
    end, "Next Git Hunk")
    map("n", "[c", function()
      if vim.wo.diff then
        vim.cmd.normal({ "[c", bang = true })
      else
        gs.nav_hunk("prev")
      end
    end, "Previous Git Hunk")
    map("n", "]C", function()
      gs.nav_hunk("last")
    end, "Last Git Hunk")
    map("n", "[C", function()
      gs.nav_hunk("first")
    end, "First Git Hunk")

    map("n", "<leader>gb", gs.blame, "Blame")
    map("n", "<leader>gs", gs.stage_hunk, "Stage hunk")
    map("v", "<leader>gs", function()
      gs.stage_hunk({ vim.fn.line("."), vim.fn.line("v") })
    end, "Stage hunk")
    map("n", "<leader>gS", gs.stage_buffer, "Stage buffer")
    map("n", "<leader>gr", gs.reset_hunk, "Reset hunk")
    map("v", "<leader>gr", function()
      gs.reset_hunk({ vim.fn.line("."), vim.fn.line("v") })
    end, "Reset hunk")
    map("n", "<leader>gR", gs.reset_buffer, "Reset buffer")

    map({ "o", "x" }, "ih", gs.select_hunk)
  end,
})

require("neogit").setup({
  signs = {
    hunk = { "", "" },
    item = { "", "" },
    section = { "", "" },
  },
  integrations = { codediff = true },
})

require("octo").setup({ picker = "snacks", enable_builtin = true })

require("litee.lib").setup()
require("litee.gh").setup({})

require("review").setup()

require("pr_reviews").setup({})

-- ## Test / tasks

-- Neotest finds tests by parsing files in a child Neovim started with
-- `-u NONE`, which never learns that typescriptreact and javascriptreact
-- are parsed as tsx and javascript, so it finds no tests in .tsx or .jsx
-- files. Register both mappings in the child before neotest's first call
-- into it. A child that neotest restarts after a crash goes without them
-- until Neovim restarts. Remove this once neotest resolves the language in
-- the parent instead.
do
  local subprocess = require("neotest.lib.subprocess")
  local call = subprocess.call
  local registered = false
  subprocess.call = function(func, args)
    if not registered then
      registered = true
      call("vim.treesitter.language.register", { "tsx", "typescriptreact" })
      call(
        "vim.treesitter.language.register",
        { "javascript", "javascriptreact" }
      )
    end
    return call(func, args)
  end
end

---@diagnostic disable-next-line: missing-fields
require("neotest").setup({
  adapters = {
    require("neotest-jest")({}),
    require("neotest-vitest")({}),
  },
  consumers = {
    overseer = function()
      return require("neotest.consumers.overseer")
    end,
  },
})

require("overseer").setup({})

-- ## AI

-- Copilot autocomplete comes straight from the copilot LSP server
-- (installed by mise); <tab> accepts via the blink keymap.
vim.lsp.inline_completion.enable()

-- sidekick provides Copilot next-edit-suggestions (the <tab> keymaps below
-- and in the blink setup above) plus a generic terminal for AI CLI tools
-- (Copilot CLI, Claude, Gemini, etc. -- see the <leader>a keymaps below).
require("sidekick").setup({
  cli = {
    tools = {
      -- Sidekick's terminal always sets TERM=xterm-256color, but still
      -- inherits COLORTERM=truecolor from the outer shell. Copilot CLI
      -- treats that combo as "render my own truecolor theme" instead of
      -- adapting to the terminal's ANSI palette, hence the neon colors.
      -- Clearing COLORTERM here forces it back to ANSI16 rendering, which
      -- honors nvim's terminal_color_* (set by the tokyonight colorscheme).
      copilot = { env = { COLORTERM = false } },
    },
  },
})

-- ## Misc

require("render-markdown").setup({ code = { border = "thin" } })

-- # Keymaps

vim.keymap.set(
  { "n", "x" },
  "yr",
  "<cmd>CopyReference line<CR>",
  { desc = "Copy file:line reference" }
)
vim.keymap.set(
  { "n", "x" },
  "yR",
  "<cmd>CopyReference file<CR>",
  { desc = "Copy file path" }
)

-- ## Yanky put / cycle
vim.keymap.set({ "n", "x" }, "y", "<Plug>(YankyYank)", { desc = "Yank" })
vim.keymap.set(
  { "n", "x" },
  "p",
  "<Plug>(YankyPutAfter)",
  { desc = "Put after" }
)
vim.keymap.set(
  { "n", "x" },
  "P",
  "<Plug>(YankyPutBefore)",
  { desc = "Put before" }
)
vim.keymap.set(
  { "n", "x" },
  "gp",
  "<Plug>(YankyGPutAfter)",
  { desc = "Put after selection" }
)
vim.keymap.set(
  { "n", "x" },
  "gP",
  "<Plug>(YankyGPutBefore)",
  { desc = "Put before selection" }
)
vim.keymap.set(
  "n",
  "<c-p>",
  "<Plug>(YankyPreviousEntry)",
  { desc = "Previous yank entry" }
)
vim.keymap.set(
  "n",
  "<c-n>",
  "<Plug>(YankyNextEntry)",
  { desc = "Next yank entry" }
)
vim.keymap.set("n", "]p", "<Plug>(YankyPutIndentAfterLinewise)")
vim.keymap.set("n", "[p", "<Plug>(YankyPutIndentBeforeLinewise)")
vim.keymap.set("n", "]P", "<Plug>(YankyPutIndentAfterLinewise)")
vim.keymap.set("n", "[P", "<Plug>(YankyPutIndentBeforeLinewise)")
vim.keymap.set("n", ">p", "<Plug>(YankyPutIndentAfterShiftRight)")
vim.keymap.set("n", "<p", "<Plug>(YankyPutIndentAfterShiftLeft)")
vim.keymap.set("n", ">P", "<Plug>(YankyPutIndentBeforeShiftRight)")
vim.keymap.set("n", "<P", "<Plug>(YankyPutIndentBeforeShiftLeft)")
vim.keymap.set("n", "=p", "<Plug>(YankyPutAfterFilter)")
vim.keymap.set("n", "=P", "<Plug>(YankyPutBeforeFilter)")

-- ## Window navigation and resize
vim.keymap.set({ "n", "t" }, "<C-h>", require("smart-splits").move_cursor_left)
vim.keymap.set({ "n", "t" }, "<C-j>", require("smart-splits").move_cursor_down)
vim.keymap.set({ "n", "t" }, "<C-k>", require("smart-splits").move_cursor_up)
vim.keymap.set({ "n", "t" }, "<C-l>", require("smart-splits").move_cursor_right)

vim.keymap.set({ "n", "t" }, "<A-h>", require("smart-splits").resize_left)
vim.keymap.set({ "n", "t" }, "<A-j>", require("smart-splits").resize_down)
vim.keymap.set({ "n", "t" }, "<A-k>", require("smart-splits").resize_up)
vim.keymap.set({ "n", "t" }, "<A-l>", require("smart-splits").resize_right)

-- ## Terminal
local function toggle_terminal()
  Snacks.terminal.toggle(nil, { win = { position = "right" } })
end
vim.keymap.set(
  { "n", "t" },
  "<c-/>",
  toggle_terminal,
  { desc = "Toggle terminal" }
)
vim.keymap.set(
  { "n", "t" },
  "<c-_>",
  toggle_terminal,
  { desc = "Toggle terminal" }
)

-- ## Sidekick (next edit suggestions)
vim.keymap.set("n", "<tab>", function()
  if not require("sidekick").nes_jump_or_apply() then
    return "<Tab>"
  end
end, { expr = true, desc = "Apply next edit suggestion" })

-- ## Copilot (inline completion)
vim.keymap.set("i", "<M-]>", function()
  vim.lsp.inline_completion.select({ count = 1 })
end, { desc = "Next Copilot suggestion" })
vim.keymap.set("i", "<M-[>", function()
  vim.lsp.inline_completion.select({ count = -1 })
end, { desc = "Previous Copilot suggestion" })

-- ## AI CLI (sidekick)
vim.keymap.set({ "n", "t", "i", "x" }, "<c-.>", function()
  require("sidekick.cli").focus()
end, { desc = "Focus AI CLI" })

-- ## Which-key leader bindings

local function run_latest_task(action)
  local overseer = require("overseer")
  local tasks = overseer.list_tasks({ recent_first = true })
  if vim.tbl_isempty(tasks) then
    vim.notify("No tasks found", vim.log.levels.WARN)
  else
    overseer.run_action(tasks[1], action)
  end
end

require("which-key").add({
  {
    "<leader><leader>",
    "<cmd>FFFSnacks<cr>",
    desc = "Find files",
  },
  {
    "<leader>/",
    function()
      Snacks.picker.grep()
    end,
    desc = "Grep",
  },
  {
    "<leader>e",
    function()
      local mf = require("mini.files")
      if not mf.close() then
        mf.open(vim.api.nvim_buf_get_name(0), false)
      end
    end,
    desc = "Toggle file explorer",
  },
  {
    "<leader>p",
    function()
      Snacks.picker.projects()
    end,
    desc = "Projects",
  },
  {
    "<leader>s",
    function()
      local opts = { visualSelectionUsage = "operate-within-range" }
      if vim.bo.filetype == "snacks_dashboard" then
        opts.windowCreationCommand = ""
      end
      require("grug-far").open(opts)
    end,
    mode = { "n", "v" },
    desc = "Search and Replace",
  },

  { "<leader>a", group = "ai" },
  {
    "<leader>aa",
    function()
      require("sidekick.cli").toggle({ name = "copilot" })
    end,
    desc = "Toggle AI CLI",
  },
  {
    "<leader>as",
    function()
      require("sidekick.cli").select()
    end,
    desc = "Select AI CLI tool",
  },
  {
    "<leader>ad",
    function()
      require("sidekick.cli").close()
    end,
    desc = "Detach AI CLI session",
  },
  {
    "<leader>at",
    function()
      require("sidekick.cli").send({ msg = "{this}", name = "copilot" })
    end,
    mode = { "n", "x" },
    desc = "Send this",
  },
  {
    "<leader>af",
    function()
      require("sidekick.cli").send({ msg = "{file}", name = "copilot" })
    end,
    desc = "Send file",
  },
  {
    "<leader>av",
    function()
      require("sidekick.cli").send({ msg = "{selection}", name = "copilot" })
    end,
    mode = { "x" },
    desc = "Send visual selection",
  },
  {
    "<leader>ap",
    function()
      require("sidekick.cli").prompt()
    end,
    mode = { "n", "x" },
    desc = "Select prompt",
  },
  { "<leader>b", group = "buffer" },
  {
    "<leader>bd",
    function()
      Snacks.bufdelete()
    end,
    desc = "Delete buffer",
  },
  {
    "<leader>be",
    function()
      Snacks.picker.buffers()
    end,
    desc = "Buffer explorer",
  },
  { "<leader>bo", "<cmd>BufferLineCloseOthers<cr>", desc = "Close others" },
  { "<leader>bp", "<cmd>BufferLineTogglePin<cr>", desc = "Pin buffer" },
  {
    "<leader>bu",
    "<cmd>BufferLineGroupClose ungrouped<cr>",
    desc = "Close unpinned",
  },
  -- The built-in ]b and [b follow buffer numbers, not the order in the bar.
  { "]b", "<cmd>BufferLineCycleNext<cr>", desc = "Next buffer" },
  { "[b", "<cmd>BufferLineCyclePrev<cr>", desc = "Previous buffer" },
  { "<leader>c", group = "config" },
  {
    "<leader>cc",
    "<cmd>edit $MYVIMRC<cr>",
    desc = "Edit config",
  },
  {
    "<leader>cp",
    function()
      vim.pack.update()
    end,
    desc = "Plugin status",
  },
  { "<leader>f", group = "find" },
  {
    "<leader>fc",
    function()
      Snacks.picker.colorschemes({
        -- Drop Neovim's built-in colorschemes, which live under $VIMRUNTIME.
        transform = function(item)
          if item.file and item.file:find(vim.env.VIMRUNTIME, 1, true) then
            return false
          end
          return item
        end,
      })
    end,
    desc = "Colorschemes",
  },
  {
    "<leader>fi",
    function()
      Snacks.picker.icons()
    end,
    desc = "Find icon",
  },
  {
    "<leader>fp",
    function()
      local dirs = {}
      for _, dir in ipairs({
        vim.fn.expand("~/.claude/plans"),
        vim.fn.getcwd() .. "/.claude/plans",
      }) do
        if vim.fn.isdirectory(dir) == 1 then
          table.insert(dirs, dir)
        end
      end
      Snacks.picker.files({ dirs = dirs })
    end,
    desc = "Find plan files",
  },
  {
    "<leader>fy",
    "<cmd>YankyRingHistory<cr>",
    mode = { "n", "x" },
    desc = "Yank history",
  },
  { "<leader>g", group = "git" },
  { "<leader>gg", "<cmd>Neogit<cr>", desc = "Neogit" },
  { "<leader>gd", "<cmd>CodeDiff<cr>", desc = "Diff view" },
  { "<leader>gv", "<cmd>Review<cr>", desc = "Review" },
  {
    "<leader>go",
    function()
      Snacks.gitbrowse()
    end,
    mode = { "n", "x" },
    desc = "Browse (open)",
  },
  {
    "<leader>gy",
    function()
      Snacks.gitbrowse({
        open = function(url)
          vim.fn.setreg("+", url)
        end,
        notify = false,
        what = "permalink",
      })
    end,
    mode = { "n", "x" },
    desc = "Browse (copy permalink)",
  },
  { "<leader>gh", group = "github" },
  { "<leader>ghc", group = "commits" },
  { "<leader>ghcc", "<cmd>GHCloseCommit<cr>", desc = "Close" },
  { "<leader>ghce", "<cmd>GHExpandCommit<cr>", desc = "Expand" },
  { "<leader>ghco", "<cmd>GHOpenToCommit<cr>", desc = "Open To" },
  { "<leader>ghcp", "<cmd>GHPopOutCommit<cr>", desc = "Pop Out" },
  { "<leader>ghcz", "<cmd>GHCollapseCommit<cr>", desc = "Collapse" },
  { "<leader>ghi", group = "issues" },
  { "<leader>ghip", "<cmd>GHPreviewIssue<cr>", desc = "Preview" },
  { "<leader>ghio", "<cmd>GHOpenIssue<cr>", desc = "Open" },
  { "<leader>ghl", group = "litee" },
  { "<leader>ghlt", "<cmd>LTPanel<cr>", desc = "Toggle panel" },
  { "<leader>ghp", group = "pull request" },
  { "<leader>ghpc", "<cmd>GHClosePR<cr>", desc = "Close" },
  { "<leader>ghpd", "<cmd>GHPRDetails<cr>", desc = "Details" },
  { "<leader>ghpe", "<cmd>GHExpandPR<cr>", desc = "Expand" },
  { "<leader>ghpo", "<cmd>GHOpenPR<cr>", desc = "Open" },
  { "<leader>ghpp", "<cmd>GHPopOutPR<cr>", desc = "Pop out" },
  { "<leader>ghpr", "<cmd>GHRefreshPR<cr>", desc = "Refresh" },
  { "<leader>ghpt", "<cmd>GHOpenToPR<cr>", desc = "Open to" },
  { "<leader>ghpz", "<cmd>GHCollapsePR<cr>", desc = "Collapse" },
  { "<leader>ghr", group = "review" },
  { "<leader>ghrb", "<cmd>GHStartReview<cr>", desc = "Begin" },
  { "<leader>ghrc", "<cmd>GHCloseReview<cr>", desc = "Close" },
  { "<leader>ghrd", "<cmd>GHDeleteReview<cr>", desc = "Delete" },
  { "<leader>ghre", "<cmd>GHExpandReview<cr>", desc = "Expand" },
  { "<leader>ghrs", "<cmd>GHSubmitReview<cr>", desc = "Submit" },
  { "<leader>ghrz", "<cmd>GHCollapseReview<cr>", desc = "Collapse" },
  { "<leader>ght", group = "threads" },
  { "<leader>ghtc", "<cmd>GHCreateThread<cr>", desc = "Create" },
  { "<leader>ghtn", "<cmd>GHNextThread<cr>", desc = "Next" },
  { "<leader>ghtt", "<cmd>GHToggleThread<cr>", desc = "Toggle" },
  { "<leader>o", group = "octo" },
  { "<leader>oi", "<cmd>Octo issue list<cr>", desc = "Issues" },
  { "<leader>op", "<cmd>Octo pr list<cr>", desc = "PRs" },
  { "<leader>od", "<cmd>Octo discussion list<cr>", desc = "Discussions" },
  { "<leader>on", "<cmd>Octo notification list<cr>", desc = "Notifications" },
  {
    "<leader>os",
    function()
      require("octo.utils").create_base_search_command({
        include_current_repo = true,
      })
    end,
    desc = "Search GitHub",
  },
  {
    "<leader>or",
    function()
      require("pr_reviews").pick()
    end,
    desc = "Review requests",
  },
  { "<leader>r", group = "run" },
  { "<leader>rr", "<cmd>OverseerRun<cr>", desc = "Run task" },
  {
    "<leader>re",
    function()
      run_latest_task("restart")
    end,
    desc = "Re-run latest",
  },
  { "<leader>rt", "<cmd>OverseerToggle left<cr>", desc = "Task list" },
  {
    "<leader>ro",
    function()
      run_latest_task("open float")
    end,
    desc = "Output of latest",
  },
  { "<leader>t", group = "test" },
  {
    "<leader>tt",
    function()
      require("neotest").run.run(vim.fn.expand("%"))
    end,
    desc = "Current file",
  },
  {
    "<leader>ta",
    function()
      require("neotest").run.run(vim.uv.cwd())
    end,
    desc = "All",
  },
  {
    "<leader>tn",
    function()
      require("neotest").run.run()
    end,
    desc = "Nearest",
  },
  {
    "<leader>ts",
    function()
      require("neotest").summary.toggle()
    end,
    desc = "Summary",
  },
  {
    "<leader>to",
    function()
      require("neotest").output.open({ enter = true, auto_close = true })
    end,
    desc = "Output",
  },
  {
    "<leader>tS",
    function()
      require("neotest").run.stop()
    end,
    desc = "Stop",
  },
})

-- # Per-machine overrides
-- Sourced last so it can override anything above. Not tracked in dotfiles.
local local_init = vim.fs.joinpath(vim.fn.stdpath("config"), "local.lua")
if vim.uv.fs_stat(local_init) then
  dofile(local_init)
end
