bindkey -e  # Emacs 键位（Ctrl+A/E/W/K 等）

# 上下方向键：按当前已输入的前缀过滤历史记录
autoload -Uz up-line-or-beginning-search down-line-or-beginning-search
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search

bindkey '^[[A' up-line-or-beginning-search    # Up
bindkey '^[[B' down-line-or-beginning-search  # Down
bindkey '^[OA' up-line-or-beginning-search    # Up (application mode)
bindkey '^[OB' down-line-or-beginning-search  # Down (application mode)

# Option + Left/Right 按词跳转
bindkey '^[b' backward-word
bindkey '^[f' forward-word
