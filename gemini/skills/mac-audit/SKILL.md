---
name: mac-audit
description: >-
  Read-only macOS orphan leftover and stale cache audit.
  Use this skill whenever the user asks to scan for uninstalled app leftovers,
  stale caches, or old build toolchains on Mac.
---

# macOS 对账式磁盘巡检与残留排查 (Read-Only Disk Audit)

本 Skill 通过**只读对账法**排查 macOS 磁盘空间去向，严格遵循**只扫不删**原则，输出分级清理清单供用户手动决策。

## 核心铁律

1. **严禁执行任何删除或修改操作**：绝不运行 `rm`、`rmdir`、`brew cleanup`（仅允许 `--dry-run`）、`cargo clean` 或 `mdutil -E`。
2. **需要跨越 TCC 沙盒读取真实大小**：由于 macOS 对 `~/Library`、`~/Documents`、`~/Desktop`、`~/Downloads` 有 TCC 保护，在沙盒内执行 `du` 会漏算几十 GB 数据。调用巡检脚本时应开启 `BypassSandbox: true`。

## 执行步骤

### 第一步：运行一键只读对账采集脚本

直接执行内置脚本 [audit.sh](./scripts/audit.sh)：

```bash
/Users/asang24/Documents/Dotfiles/gemini/skills/mac-audit/scripts/audit.sh
```

### 第二步：三维交叉对账分析

根据脚本输出的数据，按以下 3 个维度为用户做交叉比对：

1. **被卸载软件的孤儿残留比对（重点）**：
   * 以第 1 节输出的 `/Applications`、`~/Applications`（含 Bundle ID）及 `brew list` 为**已安装基线**。
   * 逐一比对第 2 节中的：
     * `/Library/LaunchDaemons`、`/Library/LaunchAgents`、`/Library/PrivilegedHelperTools`（运行时通过 `SMJobBless` 提权安装的 root 守护进程）
     * `/Library/Application Support` 与 `~/Library/Application Support`（注意识别名字与 Bundle ID 脱节的残留，如飞书的 `LarkShell`、Adobe 共用组件等）
     * `~/Library/Group Containers`（带 10 位 Team ID 前缀的共享容器，如 `HUAQ24HBR6.dev.orbstack`、`2BUA8C4S2C.com.1password`、`2DC432GLL2.com.openai.*`）
     * `~/Library/Containers`、`WebKit`、`HTTPStorages`、`Saved Application State` 以及 `/private/var/folders` 下的非 `com.apple.*` 残留。
   * 只要主程序已不在 `/Applications` 和 Homebrew 中，且无后台活跃进程，即归入**“已卸载软件残留”**。

2. **闲置缓存与多版本开发工具**：
   * 检查第 3 节中 `/private/var/folders/.../X/*.code_sign_clone` 等系统临时签名克隆。
   * 比对 `~/.gradle/wrapper/dists`、`~/.rustup/toolchains` 与 `~/Documents/Tools` 中正在使用的版本，挑出**旧版本分发包**。
   * 区分包管理器的**纯下载缓存**（如 `~/Library/Caches/pnpm`、`~/.cargo/registry/cache`、`~/.npm/_cacache`、`~/Library/Caches/go-build`，可安全清理）与**活跃硬链接存储池**（如 `~/Library/pnpm/store`，需保留或仅提示 `pnpm store prune`）。

3. **在用项目保护校验**：
   * 检查第 3.4 节扫出的 `target` / `node_modules` 所在项目的最近修改时间（`ls -lt`）。近期活跃的项目默认归入**“在用项目（建议保留）”**，仅在报告末尾作为可选瘦身项提示。

### 第三步：输出结构化报告

按以下结构输出报告，所有路径提供可点击链接或完整绝对路径，方便用户直接手动复制清理：

1. **被卸载软件的残留文件与目录**（按软件分组，标注每个路径的具体大小）
2. **闲置缓存与旧版开发工具**（区分系统临时克隆、App 运行缓存、旧版构建工具）
3. **在用项目保留提示**
4. **汇总分级表**（包含预计释放空间、风险等级、对现有程序的影响）
