# ========= Aliases =========
alias lg='lazygit'
alias mu='musicfox'

alias ls='eza -a --icons --group-directories-first'
alias la='eza -la --icons --group-directories-first'
alias lt='eza -aT --icons --group-directories-first --git-ignore'

# Homebrew
alias bo='brew outdated $(brew list --installed-on-request --formula) $(brew list --cask)'
alias bc='brew autoremove && brew cleanup --prune=all'
alias bf='brew bundle dump --file=$HOME/Documents/Dotfiles/Brewfile --force --no-vscode'
alias bsl='brew services list'
alias bst='brew services start'
alias bsp='brew services stop'
alias bsr='brew services restart'

# Tmux
alias ts='tmux source-file ~/.config/tmux/tmux.conf'
alias tl='tmux ls'
alias ta='tmux attach -t'
alias tn='tmux new -s'
alias tk='tmux kill-session -t'

# Golang
alias gmi='go mod init'
alias gmt='go mod tidy'
alias gmc='go clean -modcache'
alias gmv='go mod vendor'
alias gmw='go mod why'

# ========= Yazi (退出时自动跟随切换目录) =========
function y() {
    local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
    command yazi "$@" --cwd-file="$tmp"
    IFS= read -r -d '' cwd < "$tmp"
    [[ -n "$cwd" && "$cwd" != "$PWD" && -d "$cwd" ]] && builtin cd -- "$cwd"
    command rm -f -- "$tmp"
}

# ========= Init Project Configs =========
function init-cfg() {
    if (( $# == 0 )); then
        echo "Usage: init-cfg [go|ts|js|lua|yaml|md|all] ..."
        return 1
    fi
    local cfg_dir="$HOME/Documents/Dotfiles/nvim"
    local lang
    for lang in "$@"; do
        case "$lang" in
            go)
                command cp -i "$cfg_dir/.golangci.yml" "$cfg_dir/.editorconfig" .
                echo "✓ Copied .golangci.yml"
                ;;
            ts|js)
                command cp -i "$cfg_dir/.oxfmtrc.json" "$cfg_dir/.oxlintrc.json" .
                echo "✓ Copied .oxfmtrc.json & .oxlintrc.json"
                ;;
            lua)
                command cp -i "$cfg_dir/stylua.toml" "$cfg_dir/selene.toml" "$cfg_dir/.luarc.json" .
                echo "✓ Copied stylua.toml, selene.toml & .luarc.json"
                ;;
            yaml|yml)
                command cp -i "$cfg_dir/.yamlfmt" "$cfg_dir/.yamllint" .
                echo "✓ Copied .yamlfmt & .yamllint"
                ;;
            md|markdown)
                command cp -i "$cfg_dir/.markdownlint.json" .
                echo "✓ Copied .markdownlint.json"
                ;;
            all)
                command cp -i "$cfg_dir/.golangci.yml" "$cfg_dir/.oxfmtrc.json" "$cfg_dir/.oxlintrc.json" "$cfg_dir/stylua.toml" "$cfg_dir/selene.toml" "$cfg_dir/.luarc.json" "$cfg_dir/.yamlfmt" "$cfg_dir/.yamllint" "$cfg_dir/.markdownlint.json" .
                echo "✓ Copied all linter/formatter configs"
                ;;
            *)
                echo "Unknown target: '$lang' (supported: go, ts, js, lua, yaml, md, all)"
                return 1
                ;;
        esac
    done
}
