# 一键将全局 Linter / Formatter 配置复制到当前项目根目录（支持同时传多个语言，如: init-cfg go yaml md）
function init-cfg --description "Copy linter/formatter config templates to current directory"
    if test (count $argv) -eq 0
        echo "Usage: init-cfg [go|ts|js|lua|yaml|md|all] ..."
        return 1
    end
    set -l cfg_dir "$HOME/Documents/Dotfiles/nvim"
    for lang in $argv
        switch $lang
            case go
                command cp -i "$cfg_dir/.golangci.yml" "$cfg_dir/.editorconfig" .
                echo "✓ Copied .golangci.yml & .editorconfig"
            case ts js
                command cp -i "$cfg_dir/.oxfmtrc.json" "$cfg_dir/.oxlintrc.json" .
                echo "✓ Copied .oxfmtrc.json & .oxlintrc.json"
            case lua
                command cp -i "$cfg_dir/stylua.toml" "$cfg_dir/selene.toml" "$cfg_dir/.luarc.json" .
                echo "✓ Copied stylua.toml, selene.toml & .luarc.json"
            case yaml yml
                command cp -i "$cfg_dir/.yamlfmt" "$cfg_dir/.yamllint" .
                echo "✓ Copied .yamlfmt & .yamllint"
            case md markdown
                command cp -i "$cfg_dir/.markdownlint.json" .
                echo "✓ Copied .markdownlint.json"
            case all
                command cp -i "$cfg_dir/.golangci.yml" "$cfg_dir/.oxfmtrc.json" "$cfg_dir/.oxlintrc.json" "$cfg_dir/stylua.toml" "$cfg_dir/selene.toml" "$cfg_dir/.luarc.json" "$cfg_dir/.yamlfmt" "$cfg_dir/.yamllint" "$cfg_dir/.markdownlint.json" .
                echo "✓ Copied all linter/formatter configs"
            case '*'
                echo "Unknown target: '$lang' (supported: go, ts, js, lua, yaml, md, all)"
                return 1
        end
    end
end
