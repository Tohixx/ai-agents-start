#!/bin/sh
# Ставит общие правила и скиллы для Codex и/или Claude.
# Существующие файлы не перезаписывает. Ничего не скачивает.
#   sh setup/install.sh [codex|claude|both] [--yes]
set -eu

target=codex
yes=no
for arg in "$@"; do
  case "$arg" in
    codex|claude|both) target=$arg ;;
    --yes) yes=yes ;;
    *) echo "Не понимаю: $arg. Можно: codex, claude, both, --yes" >&2; exit 2 ;;
  esac
done

here=$(cd "$(dirname "$0")" && pwd)

# Обходит всё, что надо поставить. $1: show (показать) или copy (скопировать).
walk() {
  if [ "$target" != claude ]; then
    one "$1" "$here/AGENTS.global.md" "${CODEX_HOME:-$HOME/.codex}/AGENTS.md"
    for s in "$here"/skills/*/; do one "$1" "${s%/}" "$HOME/.agents/skills/$(basename "$s")"; done
  fi
  if [ "$target" != codex ]; then
    one "$1" "$here/AGENTS.global.md" "$HOME/.claude/CLAUDE.md"
    for s in "$here"/skills/*/; do one "$1" "${s%/}" "$HOME/.claude/skills/$(basename "$s")"; done
  fi
}

one() {
  # Пустой файл правил считаем отсутствующим.
  if [ -d "$3" ] || { [ -f "$3" ] && grep -q '[^[:space:]]' "$3"; }; then
    if [ "$1" = show ]; then echo "  есть, не трогаю: $3"; fi
    return 0
  fi
  if [ "$1" = show ]; then
    echo "  создам:          $3"
  else
    mkdir -p "$(dirname "$3")"
    cp -R "$2" "$3"
  fi
}

walk show
if [ "$yes" = no ]; then
  printf 'Продолжить? [y/N] '
  read -r answer || answer=
  case "$answer" in
    y|Y|yes|д|Д|да|Да) ;;
    *) echo 'Отменено, ничего не изменено.'; exit 0 ;;
  esac
fi
walk copy
echo 'Готово. Заполни раздел «Обо мне» в файле правил и начни новый чат.'
