#!/bin/sh
set -eu

if [ "$(uname -s)" != "Darwin" ]; then
    printf 'error: os/macos/bootstrap.sh is for macOS only\n' >&2
    exit 1
fi

REPO_DIR="$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd -P)"

if ! xcode-select -p >/dev/null 2>&1; then
    printf 'Installing Xcode Command Line Tools...\n'
    xcode-select --install || true
    printf 'Finish the Xcode CLT prompt, then re-run this script.\n'
    exit 1
fi

load_brew() {
    if [ -x /opt/homebrew/bin/brew ]; then
        eval "$(/opt/homebrew/bin/brew shellenv)"
    elif [ -x /usr/local/bin/brew ]; then
        eval "$(/usr/local/bin/brew shellenv)"
    fi
}

load_brew
if ! command -v brew >/dev/null 2>&1; then
    printf 'Installing Homebrew...\n'
    /bin/bash -c "$(curl -fsSL
    https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    load_brew
    if ! command -v brew >/dev/null 2>&1; then
        printf 'error: brew not found after install\n' >&2
        exit 1
    fi
fi

brew bundle --file="$REPO_DIR/os/macos/Brewfile"

"$REPO_DIR/install.sh"

mise install

cat <<'EOF'

Done! Next steps on a new Mac:
  1. Set your git identity:
       git config --global user.name "Your Name"
       git config --global user.email "you@example.com"
  2. Restart your shell (or open Ghostty) and verify: which nvim go zig zls node
  3. Open nvim once to install plugins, Mason LSPs, and Treesitter parsers.
  4. Launch Discord and sign in.
EOF
