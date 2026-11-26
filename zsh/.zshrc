# 仅在交互式 shell 加载模块
[[ -o interactive ]] || return

for conf in "$ZDOTDIR"/conf.d/*.zsh(N); do
    source "$conf"
done
unset conf
