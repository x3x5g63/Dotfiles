autoload -Uz compinit

# 缓存优化：zcompdump 每天只全量检查一次，其余时间用 -C 跳过安全检查
zcompdump="${XDG_CACHE_HOME:-$HOME/.cache}/zsh/zcompdump"
[[ -d "${zcompdump:h}" ]] || mkdir -p "${zcompdump:h}"

if [[ -n "$zcompdump"(#qN.mh+24) || ! -f "$zcompdump" ]]; then
    compinit -d "$zcompdump"
else
    compinit -C -d "$zcompdump"
fi
unset zcompdump

# 大小写不敏感 + 部分匹配 + 菜单选择
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'r:|[._-]=* r:|=*'
zstyle ':completion:*' menu select
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
