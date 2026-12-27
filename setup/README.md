# Базовая настройка

## Что ставится

| Что | Codex | Claude |
|---|---|---|
| Общие правила [`AGENTS.global.md`](AGENTS.global.md) | `~/.codex/AGENTS.md` | `~/.claude/CLAUDE.md` |
| Четыре скилла из [`skills/`](skills/) | `~/.agents/skills/` | `~/.claude/skills/` |

Больше ничего: программ не скачивает, в интернет не ходит, прав администратора не просит.

**Существующее не трогает.** Если файл правил уже есть и не пустой или скилл с таким именем уже стоит, установщик его пропустит и скажет об этом. Перед записью покажет список и спросит `y/N`.

## Как запустить

Из папки репозитория. По умолчанию ставит для Codex.

Windows, PowerShell:

```powershell
powershell -ExecutionPolicy Bypass -File .\setup\install.ps1
```

Для Claude добавь `-For claude`, для обоих `-For both`.

`-ExecutionPolicy Bypass` действует только на этот запуск: Windows иначе не даст выполнить скачанный скрипт. Это повод сначала открыть [`install.ps1`](install.ps1) и прочитать или попросить агента: «Прочитай setup/install.ps1 и объясни по шагам, что он сделает. Не запускай».

Mac и Linux:

```bash
sh setup/install.sh
```

Для Claude: `sh setup/install.sh claude`, для обоих: `sh setup/install.sh both`.

## После установки

1. Открой файл правил и заполни раздел **«Обо мне»**. Проще всего так: «Задай мне пять вопросов и заполни раздел “Обо мне” в моём общем AGENTS.md. Покажи текст до записи».
2. Начни новый чат и проверь: «Какие общие правила ты загрузил и какие скиллы видишь?»

## Если правила у тебя уже были

```text
Сравни мой общий файл правил с setup/AGENTS.global.md из этой папки. Предложи, что стоит добавить, и покажи противоречия. Без моего «да» ничего не меняй.
```

## Убрать

Удали файл правил и папки `interview-before-task`, `check-facts-and-numbers`, `save-project-status`, `explain-simply` из папки скиллов.

## Примеры конфигов

[`codex-config.example.toml`](codex-config.example.toml) и [`claude-settings.example.json`](claude-settings.example.json) установщик не ставит. Это образцы с пояснениями к [главе 6](../docs/06-settings.md).

В примере для Claude `"defaultMode": "default"` это режим **Manual**, а блок `deny` запрещает читать файлы `.env`, где обычно лежат ключи.
