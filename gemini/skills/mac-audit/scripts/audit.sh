#!/usr/bin/env bash
# macOS Read-Only Disk Reconciliation & Orphan Leftover Audit Script
# Strictly READ-ONLY: never deletes or modifies any files.
set -euo pipefail

BOLD="\033[1m"
CYAN="\033[36m"
GREEN="\033[32m"
YELLOW="\033[33m"
RESET="\033[0m"

section() {
  printf "\n${BOLD}${CYAN}======================================================================${RESET}\n"
  printf "${BOLD}${CYAN}# %s${RESET}\n" "$1"
  printf "${BOLD}${CYAN}======================================================================${RESET}\n"
}

subsection() {
  printf "\n${BOLD}${YELLOW}── %s ──${RESET}\n" "$1"
}

section "1. 已安装应用基线清单 (Installed Baseline)"

subsection "1.1 /Applications & ~/Applications (.app 列表与 Bundle ID)"
for app in /Applications/*.app "$HOME/Applications"/*.app; do
  [ -d "$app" ] || continue
  bid="$(defaults read "$app/Contents/Info.plist" CFBundleIdentifier 2>/dev/null || echo "unknown")"
  printf "  %-38s %s\n" "$(basename "$app")" "[$bid]"
done

subsection "1.2 Homebrew Casks"
brew list --cask 2>/dev/null | tr '\n' ' ' && printf "\n" || true

section "2. 疑似卸载残留与孤儿配置扫描 (App Leftovers & Orphans)"

TMP_BASELINE="$(mktemp -t mac_audit_baseline.XXXXXX)"
trap 'rm -f "$TMP_BASELINE"' EXIT

{
  for app in /Applications/*.app "$HOME/Applications"/*.app; do
    [ -d "$app" ] || continue
    bname="$(basename "$app" .app)"
    echo "$bname"
    # Strip spaces
    echo "${bname// /}"
    defaults read "$app/Contents/Info.plist" CFBundleIdentifier 2>/dev/null || true
  done
  brew list --cask 2>/dev/null || true
  brew list --formula 2>/dev/null || true
} | tr '[:upper:]' '[:lower:]' | sort -u > "$TMP_BASELINE"

subsection "2.1 系统级特权守护进程与助手 (/Library/LaunchDaemons, LaunchAgents, PrivilegedHelperTools)"
for d in /Library/LaunchDaemons /Library/LaunchAgents /Library/PrivilegedHelperTools "$HOME/Library/LaunchAgents"; do
  [ -d "$d" ] || continue
  printf "  [%s]\n" "$d"
  ls -la "$d" 2>/dev/null | awk 'NR>3 {print "    " $0}'
done

subsection "2.2 /Library/Application Support 非苹果第三方目录 (>1MB)"
du -sk "/Library/Application Support"/* 2>/dev/null \
  | sort -nr \
  | awk '$1 > 1024 && $0 !~ /com\.apple\.|Apple|CrashReporter/ {printf "  %8.2f MiB\t%s\n", $1/1024, substr($0, index($0,$2))}' || true

subsection "2.3 ~/Library 各子目录Top占用及潜在残留比对 (>1MB)"
for sub in "Application Support" "Containers" "Group Containers" "WebKit" "HTTPStorages" "Saved Application State"; do
  target="$HOME/Library/$sub"
  [ -d "$target" ] || continue
  printf "\n  [~/Library/%s (>1 MiB, 已过滤 com.apple.*)]\n" "$sub"
  du -sk "$target"/* 2>/dev/null \
    | sort -nr \
    | awk '$1 > 1024 {
        path = substr($0, index($0,$2));
        n = split(path, parts, "/");
        name = parts[n];
        if (name !~ /^com\.apple\./ && name !~ /^group\.com\.apple\./ && name !~ /^[A-Z0-9]+\.com\.apple\./) {
          printf "    %8.2f MiB\t%s\n", $1/1024, path
        }
      }' | head -n 30 || true
done

subsection "2.4 /private/var/folders 系统深层临时克隆与卸载残留 (>1MB)"
du -sk /private/var/folders/*/*/*/* 2>/dev/null \
  | sort -nr \
  | awk '$1 > 1024 && $0 !~ /com\.apple\./ {printf "  %8.2f MiB\t%s\n", $1/1024, substr($0, index($0,$2))}' \
  | head -n 25 || true

section "3. 闲置缓存、构建工具旧版本与开发产物 (Caches & Dev Artifacts)"

subsection "3.1 ~/Library/Caches Top 20 (>10MB)"
du -sk "$HOME/Library/Caches"/* 2>/dev/null \
  | sort -nr \
  | awk '$1 > 10240 {printf "  %8.2f MiB\t%s\n", $1/1024, substr($0, index($0,$2))}' \
  | head -n 20 || true

subsection "3.2 主目录隐藏开发目录 (~/.[!.]* > 10MB)"
du -sk "$HOME"/.[!.]* 2>/dev/null \
  | sort -nr \
  | awk '$1 > 10240 {printf "  %8.2f MiB\t%s\n", $1/1024, substr($0, index($0,$2))}' || true

subsection "3.3 多版本构建工具分布 (Gradle / Rustup / Cargo / Go / pnpm / npm)"
for tool_dir in \
  "$HOME/.gradle/wrapper/dists"/* \
  "$HOME/.gradle/daemon"/* \
  "$HOME/.rustup/toolchains"/* \
  "$HOME/.cargo/registry" \
  "$HOME/Library/pnpm/store" \
  "$HOME/.npm/_cacache" \
  "$HOME/Documents/Tools"/*/*; do
  [ -e "$tool_dir" ] || continue
  du -sh "$tool_dir" 2>/dev/null | awk '{printf "  %8s\t%s\n", $1, substr($0, index($0,$2))}'
done

subsection "3.4 代码仓库重型构建目录 (target / node_modules / build / dist > 50MB)"
find "$HOME/Documents" "$HOME/Desktop" -maxdepth 4 \
  \( -name "target" -o -name "node_modules" -o -name "dist" -o -name "build" -o -name ".next" \) \
  -type d -prune 2>/dev/null \
  | while read -r d; do du -sk "$d" 2>/dev/null; done \
  | sort -nr \
  | awk '$1 > 51200 {printf "  %8.2f MiB\t%s\n", $1/1024, substr($0, index($0,$2))}' || true

subsection "3.5 Homebrew 待清理项预检 (dry-run)"
brew autoremove --dry-run 2>/dev/null || true
brew cleanup --dry-run 2>/dev/null | head -n 20 || true

printf "\n${BOLD}${GREEN}✓ 只读巡检完成（未修改或删除任何文件）。${RESET}\n"
