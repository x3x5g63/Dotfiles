#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="${CURSOR_PLUGINS_CACHE:-$HOME/.cache/cursor-plugins}"
REPO_URL="https://github.com/cursor/plugins.git"
SRC_SKILLS="$REPO_DIR/pstack/skills"
DEST_SKILLS="$SCRIPT_DIR/gemini/skills"
GEMINI_SKILLS_DIR="$HOME/.gemini/config/skills"

SKILLS=(
  reframe
  architect
  how
  why
  correct
  sharpen
)

if [ ! -d "$REPO_DIR/.git" ]; then
  mkdir -p "$(dirname "$REPO_DIR")"
  git clone --depth 1 --filter=blob:none --sparse "$REPO_URL" "$REPO_DIR"
  git -C "$REPO_DIR" sparse-checkout set pstack
else
  git -C "$REPO_DIR" pull --ff-only
fi

mkdir -p "$DEST_SKILLS" "$GEMINI_SKILLS_DIR"

for skill in "${SKILLS[@]}"; do
  src="$SRC_SKILLS/$skill"
  dest="$DEST_SKILLS/$skill"
  link="$GEMINI_SKILLS_DIR/$skill"

  if [ ! -d "$src" ]; then
    echo "Warning: skill '$skill' not found at $src, skipping." >&2
    continue
  fi

  rsync -a --delete "$src/" "$dest/"

  if [ -e "$link" ] && [ ! -L "$link" ]; then
    echo "Warning: $link exists and is not a symlink, skipping link." >&2
    continue
  fi

  ln -sfn "$dest" "$link"
  echo "Synced & linked: $skill -> $link"
done

echo "Done."
