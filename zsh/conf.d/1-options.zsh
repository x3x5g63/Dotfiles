setopt AUTO_CD              # 直接输入目录名即可 cd
setopt INTERACTIVE_COMMENTS # 允许在命令行中使用 # 注释

# 历史记录配置（集中存放在 XDG_STATE_HOME）
HISTFILE="${XDG_STATE_HOME:-$HOME/.local/state}/zsh/history"
[[ -d "${HISTFILE:h}" ]] || mkdir -p "${HISTFILE:h}"
HISTSIZE=50000

setopt EXTENDED_HISTORY     # 记录时间戳与耗时
setopt SHARE_HISTORY        # 多终端实时共享历史
setopt HIST_IGNORE_ALL_DUPS # 自动清理重复历史
setopt HIST_IGNORE_SPACE    # 空格开头的命令不进历史
setopt HIST_REDUCE_BLANKS   # 去除多余空格
