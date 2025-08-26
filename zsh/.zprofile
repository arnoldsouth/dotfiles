if [[ "$(uname -m)" == "arm64" ]]; then
  eval "$(/opt/homebrew/bin/brew shellenv)" 2>/dev/null || true
else
  eval "$(/usr/local/bin/brew shellenv)" 2>/dev/null || true
fi