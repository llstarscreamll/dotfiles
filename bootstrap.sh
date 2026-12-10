#!/bin/bash
set -euo pipefail

REPO_URL="${DOTFILES_REPO:-https://github.com/llstarscreamll/dotfiles.git}"
DOTFILES_DIR="${DOTFILES_DIR:-$HOME/.dotfiles}"

case "$(uname -s)" in
Darwin) OS=macos ;;
Linux)
  if ! command -v omarchy-pkg-add >/dev/null 2>&1; then
    echo "On Linux this bootstrap only supports Omarchy." >&2
    exit 1
  fi
  OS=omarchy
  ;;
*)
  echo "Unsupported OS: $(uname -s)" >&2
  exit 1
  ;;
esac

if [[ "$OS" == macos ]]; then
  # Homebrew (also pulls Xcode CLT / git on a fresh Mac)
  if ! command -v brew >/dev/null 2>&1; then
    echo "Installing Homebrew..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  fi

  if [ -x /opt/homebrew/bin/brew ]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
  elif [ -x /usr/local/bin/brew ]; then
    eval "$(/usr/local/bin/brew shellenv)"
  fi
fi

# Resolve source: local checkout vs curl | bash
SOURCE="${BASH_SOURCE[0]:-$0}"
if [[ -f "$SOURCE" && -f "$(cd "$(dirname "$SOURCE")" && pwd)/.chezmoi.toml.tmpl" ]]; then
  ROOT="$(cd "$(dirname "$SOURCE")" && pwd)"
else
  if [[ ! -d "${DOTFILES_DIR}/.git" ]]; then
    echo "Cloning ${REPO_URL} → ${DOTFILES_DIR}..."
    git clone "${REPO_URL}" "${DOTFILES_DIR}"
  else
    echo "Updating ${DOTFILES_DIR}..."
    git -C "${DOTFILES_DIR}" pull --ff-only
  fi
  ROOT="${DOTFILES_DIR}"
fi

# chezmoi
if ! command -v chezmoi >/dev/null 2>&1; then
  echo "Installing chezmoi..."
  if [[ "$OS" == macos ]]; then
    brew install chezmoi
  else
    omarchy-pkg-add chezmoi
  fi
fi

# Generates ~/.config/chezmoi/chezmoi.toml from .chezmoi.toml.tmpl
# (asks for name and emails only the first time), then applies.
echo "Applying dotfiles from ${ROOT}..."
chezmoi init --source="${ROOT}" --apply --verbose

if [[ "$OS" == macos ]]; then
  echo "Done. Open Ghostty (or a new shell) to pick up mise + fonts."
else
  echo "Done. Run 'claude' to log in to Claude Code."
fi
