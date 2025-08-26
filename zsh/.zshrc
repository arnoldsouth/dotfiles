if [[ "$(uname -m)" == "arm64" ]]; then
  eval "$(/opt/homebrew/bin/brew shellenv)" 2>/dev/null || true
else
  eval "$(/usr/local/bin/brew shellenv)" 2>/dev/null || true
fi

export PATH="$HOME/bin:$PATH"

export PROMPT='%F{cyan}%n@%m%f %F{yellow}%1~%f %# '

alias ll='ls -alF'
alias la='ls -A'
alias l='ls -CF'
alias gs='git status'
alias gc='git commit'
alias gp='git push'
alias gl='git pull --rebase'

if command -v fzf >/dev/null; then
  source "$(brew --prefix)/opt/fzf/shell/key-bindings.zsh" 2>/dev/null || true
fi

export EDITOR="code -w"