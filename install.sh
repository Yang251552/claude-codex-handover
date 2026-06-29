#!/usr/bin/env bash
set -eu

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

installed_any=0

copy_skill_dir() {
  src="$1"
  dest_parent="$2"
  name="$(basename "$src")"
  dest="$dest_parent/$name"

  if [ -e "$dest" ]; then
    echo "目标已存在,将覆盖: $dest"
  fi

  rm -rf "$dest"
  cp -R "$src" "$dest_parent/"
  echo "已复制 skill: $dest"
}

copy_prompt_file() {
  src="$1"
  dest_parent="$2"
  name="$(basename "$src")"
  dest="$dest_parent/$name"

  if [ -e "$dest" ]; then
    echo "目标已存在,将覆盖: $dest"
  fi

  cp "$src" "$dest"
  echo "已复制 Codex prompt: $dest"
}

if [ -d "$HOME/.claude" ]; then
  echo "检测到 Claude Code: $HOME/.claude"
  mkdir -p "$HOME/.claude/skills" "$HOME/.claude/handovers"
  copy_skill_dir "$SCRIPT_DIR/skills/handover" "$HOME/.claude/skills"
  copy_skill_dir "$SCRIPT_DIR/skills/pickup" "$HOME/.claude/skills"
  installed_any=1
else
  echo "未检测到 Claude Code 目录: $HOME/.claude"
fi

if [ -d "$HOME/.codex" ]; then
  echo "检测到 Codex: $HOME/.codex"
  mkdir -p "$HOME/.codex/skills" "$HOME/.codex/prompts"
  copy_skill_dir "$SCRIPT_DIR/skills/handover" "$HOME/.codex/skills"
  copy_skill_dir "$SCRIPT_DIR/skills/pickup" "$HOME/.codex/skills"
  copy_prompt_file "$SCRIPT_DIR/codex-prompts/handover.md" "$HOME/.codex/prompts"
  copy_prompt_file "$SCRIPT_DIR/codex-prompts/pickup.md" "$HOME/.codex/prompts"
  installed_any=1
else
  echo "未检测到 Codex 目录: $HOME/.codex"
fi

if [ "$installed_any" -eq 0 ]; then
  echo "未检测到 Claude Code(~/.claude)或 Codex(~/.codex)"
  exit 1
fi

echo "安装完成。"
echo "用法: /handover 写交接; /pickup 续接。"
