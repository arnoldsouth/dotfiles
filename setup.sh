#!/usr/bin/env bash
set -euo pipefail

echo "→ Starting bootstrap ..."

timestamp="$(date +%Y%m%d-%H%M%S)"
backup_suffix=".backup.$timestamp"

if [[ "$(uname -m)" == "arm64" ]]; then
  brew_prefix="/opt/homebrew"
else
  brew_prefix="/usr/local"
fi

if ! xcode-select -p >/dev/null 2>&1; then
  echo "→ Installing Xcode Command Line Tools ..."
  xcode-select --install || true
  until xcode-select -p >/dev/null 2>&1; do sleep 20; done
fi

if ! command -v brew >/dev/null 2>&1; then
  echo "→ Installing Homebrew ..."
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  echo 'eval "$({brew_prefix}/bin/brew shellenv)"' >> "$HOME/.zprofile"
  eval "$({brew_prefix}/bin/brew shellenv)"
else
  echo "→ Homebrew already installed"
fi

eval "$({brew_prefix}/bin/brew shellenv)"

if [[ -f "./Brewfile" ]]; then
  echo "→ Running brew bundle ..."
  brew bundle --file="./Brewfile"
else
  echo "⚠️  No Brewfile found at ./Brewfile"
fi

link() {
  src="$1"; dest="$2"
  mkdir -p "$(dirname "$dest")"
  if [[ -e "$dest" || -L "$dest" ]]; then
    if [[ "$(readlink "$dest" || true)" == "$src" ]]; then
      echo "✓ Link exists: $dest → $src"
      return
    fi
    echo "↪ Backing up existing: $dest → $dest$backup_suffix"
    mv "$dest" "$dest$backup_suffix"
  fi
  ln -s "$src" "$dest"
  echo "✓ Symlinked: $dest → $src"
}

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

link "$repo_root/zsh/.zshrc" "$HOME/.zshrc"
link "$repo_root/zsh/.zprofile" "$HOME/.zprofile"
link "$repo_root/zsh/.zshenv" "$HOME/.zshenv"

link "$repo_root/git/.gitconfig" "$HOME/.gitconfig"
link "$repo_root/git/.gitignore_global" "$HOME/.gitignore_global"

link "$repo_root/vscode/settings.json" "$HOME/Library/Application Support/Code/User/settings.json"
link "$repo_root/vscode/keybindings.json" "$HOME/Library/Application Support/Code/User/keybindings.json"

mkdir -p "$HOME/bin"
for f in "$repo_root/bin"/*; do
  [[ -e "$f" ]] || continue
  link "$f" "$HOME/bin/$(basename "$f")"
done

if [[ -f "$repo_root/mac/macos_defaults.sh" ]]; then
  echo "→ Applying macOS defaults (you may be prompted for password) ..."
  bash "$repo_root/mac/macos_defaults.sh"
fi

if [[ -f "$repo_root/mackup/.mackup.cfg" ]]; then
  link "$repo_root/mackup/.mackup.cfg" "$HOME/.mackup.cfg"
fi

if ! git config --global user.name >/dev/null; then
  read -rp "Git user.name (e.g., Arnold Southammavong): " name
  git config --global user.name "$name"
fi
if ! git config --global user.email >/dev/null; then
  read -rp "Git user.email (e.g., you@company.com): " email
  git config --global user.email "$email"
fi

if [[ "$SHELL" != *"zsh" ]]; then
  chsh -s /bin/zsh || true
fi

echo ""
echo "🎉 All set. Open a new terminal, or run: source ~/.zshrc"