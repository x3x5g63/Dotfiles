# 禁用默认的文件补全
complete -c init-cfg -f

# 支持多个参数组合补全（已输入过的选项或已选 all 时不再重复提示）
complete -c init-cfg -n "not __fish_seen_subcommand_from go all" -a go -d "复制 .golangci.yml & .editorconfig"
complete -c init-cfg -n "not __fish_seen_subcommand_from ts js all" -a ts -d "复制 .oxfmtrc.json & .oxlintrc.json"
complete -c init-cfg -n "not __fish_seen_subcommand_from ts js all" -a js -d "复制 .oxfmtrc.json & .oxlintrc.json"
complete -c init-cfg -n "not __fish_seen_subcommand_from lua all" -a lua -d "复制 stylua.toml, selene.toml & .luarc.json"
complete -c init-cfg -n "not __fish_seen_subcommand_from yaml yml all" -a yaml -d "复制 .yamlfmt & .yamllint"
complete -c init-cfg -n "not __fish_seen_subcommand_from md markdown all" -a md -d "复制 .markdownlint.json"
complete -c init-cfg -n __fish_use_subcommand -a all -d "复制全部 Linter & Formatter 配置文件"
