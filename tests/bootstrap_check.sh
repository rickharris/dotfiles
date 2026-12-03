#!/bin/bash
# Checks the mise bootstrap config in an empty temp home, as a new machine
# with the personal module would use it: links the dotfile groups, checks
# the links, and checks that a shell finds what mise's brew: packages
# install.
#
# The temp home gets copies of the two committed configs, never this
# checkout's config directory, which can hold a machine's own modules and
# private layers.
#
# A temp home keeps dotfiles away from the real home, but not `defaults` or
# brew: packages, so nothing here applies those.
#
# Exit status: 0 if all is well, 1 if not, 3 if the check could not run.

set -u
cd "$(dirname "$0")/.." || exit 3
repo=$PWD

fail() {
  echo "bootstrap_check: $1" >&2
  exit 3
}

if ! mise=$(command -v mise); then
  fail "mise is not installed"
fi
# The PATH of a new machine's first shell: the system's, and mise. Not this
# shell's, which may already have /opt/homebrew/bin from Homebrew.
path=$(dirname "$mise"):/usr/bin:/bin:/usr/sbin:/sbin

tmp=$(mktemp -d) || fail "could not make a temp directory"
trap 'rm -rf "$tmp"' EXIT
home=$tmp/home
checkout=$home/src/github.com/rickharris/dotfiles
mkdir -p "$home/.config/mise" "$home/src/github.com/rickharris" ||
  fail "could not make the temp home"
ln -s "$repo" "$checkout" || fail "could not link the checkout"

problems=0
ok() {
  echo "ok   - $1"
}
problem() {
  echo "FAIL - $1"
  problems=$((problems + 1))
}

for file in config.toml config.personal.toml; do
  if ! cp "home/dot-config/mise/$file" "$home/.config/mise/$file"; then
    problem "there is no $file to copy"
  fi
done

# Run from the temp home, so this repo's own mise.toml is not read.
cd "$home" || exit 3

# Runs a command in the temp home with the personal module, and nothing from
# this environment but a GitHub token.
isolated() {
  env -i PATH="$path" HOME="$home" \
    XDG_CONFIG_HOME="$home/.config" XDG_DATA_HOME="$home/.local/share" \
    XDG_CACHE_HOME="$home/.cache" XDG_STATE_HOME="$home/.local/state" \
    MISE_ENV=personal ${GITHUB_TOKEN:+GITHUB_TOKEN="$GITHUB_TOKEN"} "$@"
}

if isolated mise dot apply --yes >"$tmp/apply.log" 2>&1; then
  ok "mise dot apply"
else
  problem "mise dot apply failed:"
  tail -n 20 "$tmp/apply.log"
fi

if isolated mise dot status --missing >"$tmp/status.log" 2>&1; then
  ok "mise dot status --missing"
else
  problem "mise dot status --missing reports drift:"
  tail -n 20 "$tmp/status.log"
fi

#   linked TARGET SOURCE: TARGET in the home is a link to SOURCE in the
#   checkout.
linked() {
  local link
  link=$(readlink "$home/$1")
  if [ "$link" = "$checkout/$2" ]; then
    ok "$1 links to $2"
  else
    problem "$1 should link to $2, but links to '$link'"
  fi
}

linked .zshrc home/dot-zshrc
linked .gitconfig home/dot-gitconfig
linked .local/bin/git-credential-gh-user home/dot-local/bin/git-credential-gh-user
linked .config/nvim/init.lua home/dot-config/nvim/init.lua
# Karabiner replaces its config file when it saves, so the whole directory
# is one link.
linked .config/karabiner layers/personal/folded/dot-config/karabiner

# The config directory is not linked file by file: on a real machine it is
# itself a link into the checkout.
for file in config.toml config.personal.toml; do
  if [ -f "$home/.config/mise/$file" ] && [ ! -L "$home/.config/mise/$file" ]; then
    ok ".config/mise/$file is left alone"
  else
    problem ".config/mise/$file was replaced"
  fi
done

for dir in tests layers; do
  if [ -e "$home/$dir" ]; then
    problem "$dir exists in the home, so something outside the groups was linked"
  else
    ok "nothing from $dir/ is linked"
  fi
done

# A shell started with the linked .zshrc finds what the brew: packages
# install ahead of the system's commands, and mise's tools ahead of both,
# so a formula left over from Homebrew cannot shadow a pinned tool. One
# small tool is installed, so mise has a directory to put on PATH.
if ! isolated mise install shfmt >"$tmp/install.log" 2>&1; then
  problem "mise install shfmt failed:"
  tail -n 20 "$tmp/install.log"
fi
# shellcheck disable=SC2016 # zsh expands this, not bash
shell_path=$(isolated ZDOTDIR="$home" TERM=dumb zsh -ic 'print -r -- $PATH' \
  </dev/null 2>/dev/null | tail -n 1)
case ":$shell_path:" in
*":$home/.local/share/mise/installs/"*":/opt/homebrew/bin:"*":/usr/bin:"*)
  ok "a shell finds mise's tools, then /opt/homebrew/bin, then /usr/bin"
  ;;
*)
  problem "a shell's PATH is not mise's tools, /opt/homebrew/bin, /usr/bin: $shell_path"
  ;;
esac

# The bootstrap task gets mise's tools on PATH, and otherwise only the PATH
# of the shell that started mise, which on a new Mac has neither mise nor
# /opt/homebrew/bin. So it runs everything else by path. Neovim is a tool.
isolated mise tasks info bootstrap --json 2>"$tmp/task.log" |
  /usr/bin/jq -r '.run[] | split(" ")[0]' >"$tmp/task-commands" ||
  problem "could not read the bootstrap task: $(tail -n 1 "$tmp/task.log")"
while read -r command; do
  case $command in
  /* | \~/* | nvim) ok "the bootstrap task runs $command" ;;
  *) problem "the bootstrap task runs $command, which a new Mac does not have on PATH" ;;
  esac
done <"$tmp/task-commands"

# A dry run of the whole bootstrap fails on an entry mise cannot resolve,
# such as a misspelled package, and prints the hooks and the bootstrap task
# instead of running them. It leaves out the tools, because `mise run tools`
# installs those from scratch.
if isolated mise bootstrap --dry-run --yes --skip tools >"$tmp/bootstrap.log" 2>&1; then
  ok "mise bootstrap --dry-run"
else
  problem "mise bootstrap --dry-run failed:"
  tail -n 20 "$tmp/bootstrap.log"
fi

# The App Store apps install on the first run only if mas is installed
# before the packages step, which looks for it as a mise tool.
if awk '/pre-packages hooks/ { hooks = 1; next }
  /system packages/ { exit }
  hooks && /mise install aqua:mas-cli\/mas/ { found = 1 }
  END { exit !found }' "$tmp/bootstrap.log"; then
  ok "mas is installed before the packages step"
else
  problem "no pre-packages hook installs mas before the packages step"
fi

if [ "$problems" -gt 0 ]; then
  echo "bootstrap_check: $problems problem(s)" >&2
  exit 1
fi
