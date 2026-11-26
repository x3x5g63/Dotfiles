# ========= XDG & Basic Environment =========
export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
export XDG_CACHE_HOME="${XDG_CACHE_HOME:-$HOME/.cache}"
export XDG_STATE_HOME="${XDG_STATE_HOME:-$HOME/.local/state}"
export STARSHIP_CONFIG="$XDG_CONFIG_HOME/starship/starship.toml"
export EDITOR="nvim"
export VIMRUNTIME="/opt/homebrew/share/nvim/runtime"
export LESSHISTFILE="-"

# ========= Homebrew =========
if [[ -x /opt/homebrew/bin/brew ]]; then
    eval "$(/opt/homebrew/bin/brew shellenv zsh)"
fi
export HOMEBREW_NO_AUTO_UPDATE=1
export HOMEBREW_NO_INSTALL_CLEANUP=1

# ========= Language & Toolchains =========
[[ -f "$HOME/.cargo/env" ]] && source "$HOME/.cargo/env"

export GOPATH="$HOME/Documents/Tools/GoPath"
export PNPM_HOME="$HOME/Library/pnpm"
export JAVA_HOME="/Library/Java/JavaVirtualMachines/jdk-17.jdk/Contents/Home"
export MAVEN_HOME="$HOME/Documents/Tools/maven/maven-3.9.9"
export GRADLE_HOME="$HOME/Documents/Tools/gradle/gradle-8.12"
export GRADLE_USER_HOME="$HOME/Documents/Tools/gradle/gradle-repository"

# ========= FZF =========
export FZF_DEFAULT_COMMAND='fd --type f --strip-cwd-prefix --hidden --follow --exclude .git'
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
export FZF_DEFAULT_OPTS="--height 40% --layout=reverse --border --preview 'bat --style=numbers --color=always --line-range :500 {}' --preview-window 'right,60%,border-left'"
export FZF_CTRL_R_OPTS="--preview-window hidden"

# ========= PATH (deduplicated) =========
typeset -U path PATH
path=(
    "$HOME/.local/bin"
    "$PNPM_HOME/bin"
    "$HOME/.pi/agent/bin"
    "/opt/homebrew/opt/curl/bin"
    "$GOPATH/bin"
    "$JAVA_HOME/bin"
    "$MAVEN_HOME/bin"
    "$GRADLE_HOME/bin"
    $path
)
export PATH

# ========= API Keys (Shared with Fish) =========
if [[ -f "$XDG_CONFIG_HOME/api_keys.env" ]]; then
    set -a
    source "$XDG_CONFIG_HOME/api_keys.env"
    set +a
fi

export ZSH_HIGHLIGHT_HIGHLIGHTERS_DIR=/opt/homebrew/share/zsh-syntax-highlighting/highlighters
