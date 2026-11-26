# Zsh

极简、无插件框架、模块化的 Zsh 配置（基于 `ZDOTDIR` 遵循 XDG 规范），与 Fish 共用环境变量与共享密钥，同时确保非交互式脚本与 AI Agent 能直接读取完整的 `PATH`
和工具链配置。

## 文件结构

```text
~/.zshenv                         ## 设置 ZDOTDIR 并加载 env.zsh
~/.config/zsh -> Dotfiles/zsh     ## 软链接到本目录
├── .zprofile                     ## 登录 shell 时再次加载 env.zsh，抵消 macOS path_helper 重置
├── .zshrc                        ## 交互式入口，按顺序加载 conf.d/*.zsh
├── env.zsh                       ## 环境变量、工具链、FZF 与去重 PATH 的唯一定义源
├── README.md
└── conf.d/
    ├── 1-options.zsh             ## 历史记录（XDG_STATE_HOME）与原生选项
    ├── 2-completion.zsh          ## compinit（24h 缓存优化）与补全样式
    ├── 3-keybinds.zsh            ## Emacs 键位、前缀历史搜索、按词跳转
    ├── 4-aliases.zsh             ## 常用别名与工具函数（yazi 跟随目录、init-cfg）
    └── 5-plugins.zsh             ## CLI 工具与 Homebrew 插件初始化
```

## 加载机制

1. **非交互式 / Agent（`zsh -c`）**：只读取 `~/.zshenv` → 加载 `env.zsh`。`.zshrc` 首行通过 `[[ -o interactive ]] || return`
   直接退出，不加载补全与插件，几乎零开销。
2. **交互式登录终端**：macOS 的 `/etc/zprofile` 会执行 `path_helper` 重置 `PATH` 顺序；之后 `.zprofile` 会再次 `source env.zsh`，通过 `typeset -U path PATH`
   将自定义路径重新置顶并去重。
3. **共享密钥**：`env.zsh` 会自动读取并导出 `~/.config/api_keys.env`（`chmod 600`、`KEY="value"` 格式），与 Fish（`fish/conf.d/apiKey.fish`）共用同一份文件。

## 依赖安装

### Zsh 插件（可选，Homebrew 管理）

```bash
brew install zsh-autosuggestions zsh-syntax-highlighting
```

### 配套 CLI 工具

`5-plugins.zsh` 与 `4-aliases.zsh` 按需集成了以下工具（已做存在性检查，未安装不会报错）：

- `starship`、`zoxide`、`fzf`
- `eza`、`lazygit`、`yazi`、`wt`（worktrunk）

## 常用维护

```bash
# 查看启动耗时
time zsh -i -c exit

# 强制重建补全缓存
rm -f "${XDG_CACHE_HOME:-$HOME/.cache}/zsh/zcompdump"*
```
