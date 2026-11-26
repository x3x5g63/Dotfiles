# Gemini / Antigravity 全局配置

本目录存放 Antigravity 的全局规范（`GEMINI.md`）、语言规则（`rules/`）与按需技能（`skills/`），通过软链接挂载到 `~/.gemini/`，并纳入 `Dotfiles` 版本管理。

## 目录结构

```text
gemini/
├── GEMINI.md               # 全局 Agent 行为准则
├── rules/                  # 按语言/技术栈按需加载的规范
│   ├── go.md
│   ├── rust.md
│   └── typescript.md
└── skills/                 # 按需触发的技能包
    ├── mac-audit/          # macOS 只读磁盘巡检与残留排查（含 scripts/audit.sh）
    ├── reframe/            # 问题定性与专业术语对齐（来自 cursor/plugins pstack）
    ├── architect/          # 编码前接口、类型与模块边界设计（来自 cursor/plugins pstack）
    ├── how/                # 子系统架构与运行时数据流梳理（来自 cursor/plugins pstack）
    ├── why/                # 基于 Git 历史追溯设计动机与取舍（来自 cursor/plugins pstack）
    ├── correct/            # 用类型/Lint/测试固化纠错，防止重复犯错（来自 cursor/plugins pstack）
    └── sharpen/            # 收窄并深化任务目标与验证标准（来自 cursor/plugins pstack）
```

## 软链接映射

| Dotfiles 路径       | 目标位置                      | 作用         |
| :------------------ | :---------------------------- | :----------- |
| `gemini/GEMINI.md`  | `~/.gemini/GEMINI.md`         | 全局通用规则 |
| `gemini/rules/*.md` | `~/.gemini/config/rules/*.md` | 语言条件规则 |
| `gemini/skills/*`   | `~/.gemini/config/skills/*`   | 全局 Skills  |

新机器初始化时可按如下方式建立软链接：

```bash
mkdir -p ~/.gemini/config/rules ~/.gemini/config/skills

ln -sfn "$HOME/Documents/Dotfiles/gemini/GEMINI.md" "$HOME/.gemini/GEMINI.md"

for f in "$HOME/Documents/Dotfiles/gemini/rules/"*.md; do
  ln -sfn "$f" "$HOME/.gemini/config/rules/$(basename "$f")"
done

for d in "$HOME/Documents/Dotfiles/gemini/skills/"*/; do
  ln -sfn "${d%/}" "$HOME/.gemini/config/skills/$(basename "$d")"
done
```

## 上游 Skill 同步（`pstack`）

`reframe`、`architect`、`how`、`why`、`correct`、`sharpen` 同步自
[cursor/plugins/pstack](https://github.com/cursor/plugins/tree/main/pstack)，本地通过仓库根目录的 [sync-pstack-skills.sh](../sync-pstack-skills.sh) 管理：

- **上游缓存**：`~/.cache/cursor-plugins`（使用 `git sparse-checkout` 仅检出 `pstack/`）
- **手动同步**：
  ```bash
    $HOME/Documents/Dotfiles/sync-pstack-skills.sh
  ```
- **定时巡检**：已配置 Antigravity Automation **`Weekly pstack Skills Sync`**（每周一 09:00 ），自动检查上游上述 6
  个目录是否有新提交，有更新时自动运行同步脚本并汇报变更。

## 常用工作流搭配速查

- **需求模糊 / 跨领域问题**：`reframe` → `/grill-me` → `sharpen`
- **接手陌生代码 / 重构前调研**：`how` + `why` → `/plan`
- **复杂功能 / 跨模块改造**：`architect` → `/plan`（或 `/boost`、`/teamwork`）
- **Agent 反复犯同类错误**：`correct` + `/learn`
