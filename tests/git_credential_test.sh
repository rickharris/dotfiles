#!/bin/bash
# Tests git-credential-gh-user, the git credential helper that answers for
# the GitHub account a URL names, and the way home/dot-gitconfig calls it.
#
# gh is the real one, at the path the helper runs it from, but it reads a
# fake config with two accounts and fake tokens. Every command runs with an
# empty environment, so no real token can take part, and a value that is not
# one of the fake tokens is never printed.
#
# Exit status: 0 if every test passed, 1 if one failed, 3 if the tests could
# not run.

set -u
cd "$(dirname "$0")/.." || exit 3
repo=$PWD
helper=$repo/home/dot-local/bin/git-credential-gh-user

if [ ! -x /opt/homebrew/bin/gh ]; then
  echo "git_credential_test: gh is not at /opt/homebrew/bin/gh" >&2
  exit 3
fi

tmp=$(mktemp -d) || exit 3
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/gh" "$tmp/.local/bin" "$tmp/fakebin" || exit 3

# test-user-a is gh's active account. The accounts with names GitHub would
# never issue have tokens too, so only the helper can keep them out.
cat >"$tmp/gh/hosts.yml" <<'EOF' || exit 3
github.com:
    users:
        test-user-a:
            oauth_token: FAKE-TOKEN-A
        test_user_b:
            oauth_token: FAKE-TOKEN-B
        "-h":
            oauth_token: FAKE-TOKEN-BAD
        "_a":
            oauth_token: FAKE-TOKEN-BAD
        "a b":
            oauth_token: FAKE-TOKEN-BAD
        "a;b":
            oauth_token: FAKE-TOKEN-BAD
        "../a":
            oauth_token: FAKE-TOKEN-BAD
    git_protocol: https
    user: test-user-a
    oauth_token: FAKE-TOKEN-A
EOF

# A gh earlier on PATH than the real one, which the helper must not run.
printf '#!/bin/sh\necho PATH-GH\n' >"$tmp/fakebin/gh" || exit 3
chmod +x "$tmp/fakebin/gh" || exit 3

# git finds the helper here, as it does in a real home.
ln -s "$helper" "$tmp/.local/bin/git-credential-gh-user" || exit 3

path=/usr/bin:/bin

# Runs a command with nothing from this environment but what is given here.
isolated() {
  env -i PATH="$path" HOME="$tmp" GH_CONFIG_DIR="$tmp/gh" "$@"
}

# Sends a request to the helper and prints what it answers.
#   ask OPERATION REQUEST
ask() {
  printf '%s\n' "$2" | isolated "$helper" "$1"
}

# Prints a request for the given protocol, host and user name, leaving out
# the user name when it is empty.
#   request PROTOCOL HOST USERNAME
request() {
  printf 'protocol=%s\nhost=%s\n' "$1" "$2"
  if [ -n "$3" ]; then
    printf 'username=%s\n' "$3"
  fi
}

# Asks git for the credentials of a URL, through the real gitconfig, and
# prints only the password lines it gets back.
fill() {
  printf 'url=%s\n\n' "$1" |
    isolated GIT_CONFIG_GLOBAL="$repo/home/dot-gitconfig" GIT_CONFIG_NOSYSTEM=1 \
      GIT_TERMINAL_PROMPT=0 git credential fill 2>/dev/null |
    grep '^password='
}

failures=0

#   check NAME EXPECTED ACTUAL
check() {
  if [ "$3" = "$2" ]; then
    echo "ok   - $1"
    return
  fi
  local got=$3
  case $got in
  *password=* | *TOKEN*)
    case $got in
    *FAKE-TOKEN-*) ;;
    *) got="a value that is not a test token, not shown" ;;
    esac
    ;;
  esac
  echo "FAIL - $1: expected '$2', got '$got'"
  failures=$((failures + 1))
}

check "a named user gets its token" "password=FAKE-TOKEN-A" \
  "$(ask get "$(request https github.com test-user-a)")"

check "a user name with an underscore gets its token" "password=FAKE-TOKEN-B" \
  "$(ask get "$(request https github.com test_user_b)")"

for operation in store erase; do
  check "$operation is not answered" "" \
    "$(ask "$operation" "$(request https github.com test-user-a)")"
done

check "a request without a user name is not answered" "" \
  "$(ask get "$(request https github.com '')")"

check "http is not answered" "" \
  "$(ask get "$(request http github.com test-user-a)")"

for host in gist.github.com github.com.example.com github.com:443; do
  check "host $host is not answered" "" \
    "$(ask get "$(request https "$host" test-user-a)")"
done

for name in -h _a 'a b' 'a;b' ../a; do
  check "user name '$name' is not answered" "" \
    "$(ask get "$(request https github.com "$name")")"
done

check "a user gh has no token for is not answered" "" \
  "$(ask get "$(request https github.com nobody-here)")"

path=$tmp/fakebin:/usr/bin:/bin
check "the gh on PATH is not the one that runs" "password=FAKE-TOKEN-A" \
  "$(ask get "$(request https github.com test-user-a)")"
path=/usr/bin:/bin

# The helper must read the whole request, or git, which writes it, dies of
# SIGPIPE when the helper exits first.
{
  request https github.com test-user-a
  yes 'wwwauth[]=Basic realm="GitHub"' | head -c 1048576
  echo
} | isolated "$helper" erase >/dev/null
check "a long request is read to the end" 0 "${PIPESTATUS[0]}"

# Through git: the helper answers for a URL that names a user, gh's active
# account included, and git stops at its answer.
check "git gets the token of a user that is not gh's active one" \
  "password=FAKE-TOKEN-B" "$(fill https://test_user_b@github.com/o/r.git)"

check "git gets one password for gh's active user" \
  "password=FAKE-TOKEN-A" "$(fill https://test-user-a@github.com/o/r.git)"

# `gh auth login` and `gh auth setup-git` read the last helper for
# github.com, and rewrite the gitconfig, which is linked into this repo,
# when it is not gh's own.
check "gh's helper is the last one for github.com" \
  "!/opt/homebrew/bin/gh auth git-credential" \
  "$(isolated GIT_CONFIG_GLOBAL="$repo/home/dot-gitconfig" GIT_CONFIG_NOSYSTEM=1 \
    git config --get credential.https://github.com.helper)"

if [ "$failures" -gt 0 ]; then
  echo "git_credential_test: $failures test(s) failed" >&2
  exit 1
fi
