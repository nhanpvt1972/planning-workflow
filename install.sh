#!/usr/bin/env bash
# Cài các skill trong skills/ của repo vào Claude Code (macOS, Linux, Git Bash/WSL).
#
#   ./install.sh                      # chỉ cài skill vào ~/.claude/skills
#   ./install.sh --add-claude-md      # cài + thêm quy tắc vào ~/.claude/CLAUDE.md
#   ./install.sh --project /path/proj # cài riêng cho 1 project (<proj>/.claude/skills)
#
# Skill trùng tên đã có được chuyển sang <đích>/.claude/skills-backup/<tên>-<thời gian> trước khi cài đè.
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$HOME"
ADD_MD=0
while [ $# -gt 0 ]; do
  case "$1" in
    --add-claude-md) ADD_MD=1 ;;
    --project) shift; ROOT="$(cd "$1" && pwd)" ;;
    *) echo "Tham số không hợp lệ: $1" >&2; exit 1 ;;
  esac
  shift
done

CLAUDE_DIR="$ROOT/.claude"
SKILLS_DIR="$CLAUDE_DIR/skills"
STAMP="$(date +%Y%m%d-%H%M%S)"
mkdir -p "$SKILLS_DIR"

for src in "$HERE"/skills/*/; do
  name="$(basename "$src")"
  target="$SKILLS_DIR/$name"
  if [ -e "$target" ]; then
    mkdir -p "$CLAUDE_DIR/skills-backup"
    mv "$target" "$CLAUDE_DIR/skills-backup/$name-$STAMP"
    echo "Đã backup skill cũ: $CLAUDE_DIR/skills-backup/$name-$STAMP"
  fi
  cp -R "$src" "$target"
  [ -f "$target/SKILL.md" ] || { echo "Cài $name lỗi: không thấy SKILL.md" >&2; exit 1; }
  echo "Đã cài skill: $target"
done

if [ "$ADD_MD" = 1 ]; then
  MD="$CLAUDE_DIR/CLAUDE.md"
  if [ -f "$MD" ] && grep -q '<!-- plan-checklist-workflow -->' "$MD"; then
    echo "CLAUDE.md đã có đoạn quy tắc, bỏ qua."
  else
    if [ -f "$MD" ]; then cp "$MD" "$MD.bak-$STAMP"; echo "Đã backup CLAUDE.md: $MD.bak-$STAMP"; printf '\n\n' >> "$MD"; fi
    cat "$HERE/CLAUDE-md-snippet.md" >> "$MD"
    echo "Đã thêm đoạn quy tắc vào $MD"
  fi
fi

command -v node >/dev/null && echo "node: $(node --version)" || echo "CẢNH BÁO: chưa có Node.js >= 18 (archify cần)" >&2
if command -v python3 >/dev/null; then echo "python: $(python3 --version)"
elif command -v python >/dev/null; then echo "python: $(python --version)"
else echo "CẢNH BÁO: chưa có Python 3 (checklist.py cần)" >&2; fi
echo "Xong. Mở phiên Claude Code mới để skill được nạp."
