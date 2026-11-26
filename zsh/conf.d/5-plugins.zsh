# ========= CLI Tools Init =========
command -v fzf      >/dev/null && source <(fzf --zsh)
command -v wt       >/dev/null && eval "$(command wt config shell init zsh)"
command -v zoxide   >/dev/null && eval "$(zoxide init zsh)"
command -v starship >/dev/null && eval "$(starship init zsh)"

# ========= Plugins (Homebrew) =========
brew_prefix="${HOMEBREW_PREFIX:-/opt/homebrew}"

if [[ -f "$brew_prefix/share/zsh-autosuggestions/zsh-autosuggestions.zsh" ]]; then
    source "$brew_prefix/share/zsh-autosuggestions/zsh-autosuggestions.zsh"
fi

# zsh-syntax-highlighting 必须放在最后
if [[ -f "$brew_prefix/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" ]]; then
    source "$brew_prefix/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
fi
unset brew_prefix
