# Dotfiles

mise sets up a Mac from this repo with `mise bootstrap`: it links the
dotfiles, installs the apps and command-line tools, and sets macOS
preferences. All of that is declared in `home/dot-config/mise/`, which
becomes mise's config directory.

## A new Mac

1. Give the terminal Full Disk Access (System Settings, Privacy & Security),
   and open Safari once. Safari keeps its preferences in a container that
   only exists once it has run, and writing there needs that access. On a
   personal Mac, also sign in to the App Store.

2. Install the command line developer tools, for git:
   `xcode-select --install`.

3. Install mise and bootstrap. On a personal Mac, add
   `-E personal --save-env` to the second command, which turns on the
   personal module and remembers it:

   ```sh
   curl https://mise.run | sh
   ~/.local/bin/mise bootstrap \
     --from https://github.com/rickharris/dotfiles.git \
     --from-dir ~/src/github.com/rickharris/dotfiles \
     --config-dir home/dot-config/mise
   ```

   mise clones this repo, links `~/.config/mise` to its
   `home/dot-config/mise`, and applies it. It asks for your password on the
   way, to create `/opt/homebrew` and for the apps that install with a
   `.pkg`.

4. Open a new terminal, sign in to 1Password, and run `gh auth login` for
   each GitHub account, the one you use most last. gh makes the account it
   logged in last the active one, which git uses for every URL that does
   not name an account. `gh auth switch` changes it later.

5. On a work Mac, set up the private layer (below).

## Keeping up to date

`mise bootstrap --update` pulls this checkout and every repo the config
declares, then applies everything. It only fast-forwards: this checkout's
local edits are left alone, and so is a checkout on a branch without an
upstream. A repo the config declares, such as a private layer, is stricter:
local changes there stop every run, `--update` or not, unless you add
`--skip-dirty`.

Without `--update`, `mise bootstrap` applies the checkout as it is. It
installs what is missing but upgrades nothing; `mise bootstrap --upgrade`
upgrades the packages and tools too. `mise self-update` updates mise
itself. `mise bootstrap --dry-run` shows what a run would change, and
`mise dot status` shows dotfile drift. A run leaves the link to a file that
was deleted from the repo; `mise bootstrap --prune-dotfiles` removes it.

A run puts back what the config sets, even if it was changed by hand since.
That includes the Dock's apps. mise does not restart the apps whose
preferences it changes; it says which ones to relaunch.

Every run ends with the `bootstrap` task in `config.toml`, followed only by
the modules' `final` hooks. The task installs gh-stack and this repo's own
tools, and moves the Neovim plugins to the revisions in
`nvim-pack-lock.json`, so a plugin update that was pulled takes effect.
Neovim on its own only does that for plugins that are not installed yet.

Renovate proposes updates to the tools in the mise configs, to the GitHub
Actions, and to the Neovim plugins, by changing the commits in
`nvim-pack-lock.json`. The plugins share one pull request, which Renovate
keeps up to date until it is merged. Merging one and running
`mise bootstrap --update` applies it.

## What lives where

- `home/` is linked into the home directory file by file, with `dot-foo`
  linked as `.foo`.
- `home/dot-config/mise/config.toml` is the global mise config and the setup
  every Mac gets: tools, packages, preferences and the `bootstrap` task.
- `home/dot-config/mise/config.personal.toml` is the personal module: apps
  and config for personal Macs only. mise loads it when the Mac's
  environments include `personal`.
- `layers/personal/folded/` holds the personal module's dotfiles. Karabiner
  saves its config by replacing the file, so its directory is linked whole.

Each Mac keeps some files to itself in `home/dot-config/mise/`, which git
ignores: `miserc.local.toml`, which `--save-env` writes to say which modules
the Mac uses, and `conf.d/`, which holds links to private layers.

## Private layers

A private layer is a private repo, often under another GitHub account, with
config that does not belong here. Its own `mise.toml`, at its root,
declares what mise sets up from it, starting with these:

```toml
# `mise bootstrap --update` pulls the layer. The URL names the account.
[bootstrap.repos."~/src/github.com/<owner>/<repo>"]
url = "https://<login>@github.com/<owner>/<repo>.git"

[dotfile_groups.<name>]
root = "~/src/github.com/<owner>/<repo>/home"
dot_prefix = true

# Links the layer into mise's config, so every run loads this file.
[dotfile_groups.<name>.entries."~/.config/mise/conf.d/<name>"]
source = "~/src/github.com/<owner>/<repo>"
mode = "symlink"
```

Its packages and hooks go in the same file. Once gh has `<login>`, one
command clones the layer and applies it:

```sh
mise bootstrap \
  --from https://<login>@github.com/<owner>/<repo>.git \
  --from-dir ~/src/github.com/<owner>/<repo>
```

mise loads the `mise.toml` of every folder in `~/.config/mise/conf.d/`, so
from then on a plain `mise bootstrap` includes the layer.

gh's credential helper only answers for gh's active account. For a URL that
names another account, `.gitconfig` asks `git-credential-gh-user` first,
which prints that account's token from gh. So the layer is cloned and pulled
as `<login>` while everything else keeps using the active account. The
checkout's `origin` has to be the `--from` URL and the entry's `url`
exactly, login included, or mise stops with a conflict.

Two dotfile groups cannot provide the same file. A layer changes shared
config through the include hooks instead: `~/.zshrc.local` is sourced by
`.zshrc`, and `~/.gitconfig.local` is included by `.gitconfig`. A layer
ships those as `home/dot-zshrc.local` and `home/dot-gitconfig.local`.

## Checks

```sh
mise run check   # lint, tests, Lua diagnostics and a Neovim start
mise run lint    # formatting and ShellCheck, changing nothing
mise run fmt     # format everything
mise run tools   # install the global mise tools into a temp directory
```

CI runs `check` and `tools`. `tools` checks that a new machine could install
everything in the global mise config, and downloads about 1.5 GB to do it.

The formatters are pinned in `mise.toml`. The `bootstrap` task installs
them; on a checkout it has not set up, run `mise trust && mise install`
once.

The tests never touch the real home directory. `tests/bootstrap_check.sh`
links the dotfiles into an empty temp home and dry-runs the whole bootstrap.
