# Completions for dev — tmux session management & project config init
complete -f -c dev

# Subcommands
complete -f -c dev -n __fish_use_subcommand -a tmux -d "新建/进入左右 2-pane 的 tmux dev session"
complete -f -c dev -n __fish_use_subcommand -a config -d "复制 linter/formatter 配置模板到当前目录"

# dev tmux [session-name]: 补全现有 tmux session 名; 只补到第 1 个参数为止
complete -f -c dev -n "__fish_seen_subcommand_from tmux; and test (count (commandline -opc)) -le 2" -a "(__fish_dev_session_names)" -d "tmux session"

# dev config [go|ts|js|lua|yaml|md|all] ...: 支持多个参数组合补全（已输入过的选项或已选 all 时不再重复提示）
complete -f -c dev -n "__fish_seen_subcommand_from config; and not __fish_seen_subcommand_from go all" -a go -d "复制 .golangci.yml & .editorconfig"
complete -f -c dev -n "__fish_seen_subcommand_from config; and not __fish_seen_subcommand_from ts js all" -a ts -d "复制 .oxfmtrc.json & .oxlintrc.json"
complete -f -c dev -n "__fish_seen_subcommand_from config; and not __fish_seen_subcommand_from ts js all" -a js -d "复制 .oxfmtrc.json & .oxlintrc.json"
complete -f -c dev -n "__fish_seen_subcommand_from config; and not __fish_seen_subcommand_from lua all" -a lua -d "复制 stylua.toml, selene.toml & .luarc.json"
complete -f -c dev -n "__fish_seen_subcommand_from config; and not __fish_seen_subcommand_from yaml yml all" -a yaml -d "复制 .yamlfmt & .yamllint"
complete -f -c dev -n "__fish_seen_subcommand_from config; and not __fish_seen_subcommand_from md markdown all" -a md -d "复制 .markdownlint.json"
complete -f -c dev -n "__fish_seen_subcommand_from config; and not __fish_seen_subcommand_from go ts js lua yaml yml md markdown all" -a all -d "复制全部 Linter & Formatter 配置文件"

function __fish_dev_session_names
    command -q tmux; or return
    tmux list-sessions -F '#{session_name}' 2>/dev/null
end
