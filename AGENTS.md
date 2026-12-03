# Guidance for coding agents

Personal dotfiles for macOS on Apple silicon. `mise bootstrap` sets up a
machine from `home/dot-config/mise/`, which is mise's config directory: it
links the dotfiles, installs the packages and sets macOS preferences. The
README covers setting up and updating a machine; this file covers what is
easy to get wrong.

## This checkout is live

`~/.zshrc`, `~/.config/nvim`, `~/.claude/settings.json` and the rest are
symlinks into this working tree, and `~/.config/mise` is a link to
`home/dot-config/mise`, so every mise command on the machine reads its
config from here. An edit takes effect immediately, and a broken
`config.toml` or `.zshrc` is broken for real.

- **Do not run `mise bootstrap` or `mise dot apply` to test a change.** They
  act on the real machine. A temp `HOME` is not enough: `defaults` writes
  this Mac's real preferences whatever `HOME` says, and `brew:` packages
  install into the real `/opt/homebrew`. Run `tests/bootstrap_check.sh`
  instead, which links the dotfiles into an empty temp home and dry-runs the
  rest.

- These change nothing: `mise bootstrap --dry-run`, `mise dot status`,
  `mise bootstrap packages status` and `mise bootstrap macos defaults
  status`. To compare a change with the machine, point `MISE_CONFIG_DIR` at
  a temp copy of the two configs, and `MISE_STATE_DIR`, `MISE_CACHE_DIR` and
  `MISE_DATA_DIR` at temp directories.

- Run the others only when the task is to apply a change to this machine,
  and say that you did.

## Checks

```sh
mise run check   # lint, tests, Lua diagnostics and a Neovim start
mise run lint    # formatting, ShellCheck and rumdl, changing nothing
mise run fmt     # format, and fix what rumdl can, in every file covered
mise run test    # syntax and tests only
mise run lua     # what lua-language-server reports
mise run nvim    # start Neovim with this config in an empty home
mise run tools   # install the global mise tools into a temp directory
```

CI runs `check` and `tools`. `tools` is not part of `check` because it
downloads about 1.5 GB. Run it after changing a tool or a version in
`home/dot-config/mise/config.toml`: mise refuses npm packages that fail its
supply-chain checks, but only when it installs one, so nothing else notices.
If it refuses one, find out why before adding an exemption, and exempt the
narrowest thing that works.

The tools are pinned in `mise.toml`: `oxfmt` for Markdown, JSON, YAML and
TOML, `stylua` for Lua, `shfmt` and `shellcheck` for shell, and `rumdl` to
lint Markdown. Run them through mise (`mise exec -- oxfmt ...`), not from
wherever else they are installed, because their output changes between
versions. On a new checkout run `mise trust && mise install` once.

Files that apps rewrite themselves are listed under `ignorePatterns` in
`.oxfmtrc.json`. Add a file there instead of fighting the app over its
formatting.

The tests only write to temp directories. `tests/bootstrap_check.sh` needs
the network for its dry run, and `tests/git_credential_test.sh` runs the real
gh at `/opt/homebrew/bin/gh` against a fake config with fake tokens.

`mise run lua` runs `tests/lua_check.sh`, which reports the diagnostics
`lua-language-server` finds in the Neovim config: the ones the editor shows. It
reads the plugins' type annotations, so it needs the plugins Neovim has
installed, and takes about fifteen seconds. `.luarc.json` tells the server
where they are. After you edit Lua, a hook runs the check when you stop and
hands back what it finds. Fix a diagnostic where it is reported; do not turn
the rule off.

`mise run nvim` runs `tests/nvim_start.sh`, which starts Neovim with this
checkout's config in an empty temp home: it installs every plugin from the
lockfile, builds the parsers and runs the build hooks, and fails on any error
reported while starting. It needs the network and takes about ten seconds.
The diagnostics only read the Lua; this is the check that runs it, so run it
after changing the Neovim version, the lockfile or `init.lua`.

Renovate updates the Neovim plugins by rewriting the `rev` of each entry in
`nvim-pack-lock.json`, which it finds with the regular expressions in
`renovate.json`. A plugin that follows releases is pinned to an exact tag in
`init.lua`, not a range, because Renovate has to read which release is in
use; it changes the tag there and in the lockfile together. Write a new one
the same way, `src` then `version` with a plain tag.
`tests/renovate_plugins_test.sh`, part of `mise run test`, fails if the
expressions stop matching every plugin.
Renovate's mise manager reads both `config.toml` and `config.personal.toml`.
It skips a tool whose short name it does not know, so write such a tool
with its backend, as `"aqua:mas-cli/mas"` is.
To check a change to `renovate.json`, run Renovate against this checkout
without changing anything:
`LOG_LEVEL=debug npx renovate --platform=local`.

Packages, preferences, hooks and the `bootstrap` task are only dry-run,
because applying them installs software and changes system settings.
`tests/bootstrap_check.sh` only shows its dry run when it fails. After
changing one, run `mise bootstrap --dry-run` with the temp directories
described under "This checkout is live", read what it prints for the
change, and say plainly that it was not applied.

## Layout

| Path                                        | What it is                                                                                                                                                                                                                                                                                         |
| ------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `home/`                                     | Linked into `~` file by file by the `home` dotfile group. `dot-foo` becomes `.foo`.                                                                                                                                                                                                                |
| `home/dot-config/mise/`                     | mise's **global** config directory, linked whole as `~/.config/mise`. `config.toml` holds the tools (Neovim runs its language servers, formatters and linters through mise shims, so a project `mise.toml` overrides them), and the packages, preferences and `bootstrap` task every machine gets. |
| `home/dot-config/mise/config.personal.toml` | The personal module, for personal machines only. mise loads it when the machine's environments include `personal`.                                                                                                                                                                                 |
| `layers/personal/folded/`                   | The personal module's dotfiles. Karabiner's directory is linked whole.                                                                                                                                                                                                                             |
| `home/dot-config/nvim/`                     | The Neovim config (`vim.pack`). `nvim-shared/` holds Lua shared with it.                                                                                                                                                                                                                           |
| `home/dot-claude/settings.json`             | The user's **global** Claude Code settings, live.                                                                                                                                                                                                                                                  |
| `.claude/settings.json`                     | Settings for agents working **in this repo**. Not linked anywhere.                                                                                                                                                                                                                                 |

A machine keeps its own files in the config directory, which git ignores:
`miserc.local.toml`, which says which modules it uses, and `conf.d/`, which
links in private layers.

An app that saves its config by replacing the file would turn a link to the
file into a copy. Link its directory whole instead, with a group entry with
`mode = "symlink"`, as Karabiner's is.

## Rules

- **This repo is public.** Nothing work-related goes in it: no hostnames,
  paths, repo URLs or names of internal tools. Work config lives in a separate
  layer that this repo never mentions.
- **Do not start a name under `home/` or `folded/` with `dot-`** unless it
  should become a dotfile. `dot_prefix` renames every file and directory that
  starts with `dot-`, at any depth, so `dot-prompt.zsh` is linked as
  `.prompt.zsh`.
- **Stage files by name.** Never `git add -A` or `git add home`. Apps write to
  their config through the symlinks, so the tree often holds edits the user has
  not decided to commit; `home/dot-claude/settings.json` is the usual one.
- **Look up current versions** of GitHub Actions and tools before pinning
  them. Do not write a version from memory.
- **`git-credential-gh-user` hands out tokens.** Its header says what it
  refuses; keep every refusal tested in `tests/git_credential_test.sh`. It is
  POSIX `sh`, and runs gh by its absolute path.
- **Hooks and the `bootstrap` task get the PATH of the shell that started
  mise**, which on a new Mac has neither mise nor `/opt/homebrew/bin`, so
  they name those by path. The task also finds mise's `[tools]`; hooks do
  not. A `bootstrap` task in a second config file replaces the first, so a
  module adds steps as hooks.
- **`/opt/homebrew/bin` goes on PATH in `.zshrc`, before `mise activate`**,
  not in the mise config's `[env]`, which would put it ahead of mise's tools.
  Do not add a `brew:` package for a command that is also a mise tool.
- **`.zshrc` stays zsh.** ShellCheck refuses zsh, and `shfmt`'s zsh support
  is incomplete: if it cannot parse a construct, write that construct another
  way.
- Under `set -e`, end a function with `if`, not `[[ ... ]] && cmd`, so a false
  test is not its exit status.

## Git

- Commit subjects are `area: lowercase summary`, for example
  `mise: install ripgrep` or `nvim: update plugins`.
- Dependent pull requests are stacked with `gh stack`.
