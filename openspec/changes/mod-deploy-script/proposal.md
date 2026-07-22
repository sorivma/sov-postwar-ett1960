## Why

Ручное копирование файлов мода в директорию HoI4 и регистрация в лаунчере — медленный и подверженный ошибкам процесс. Каждое изменение требует повторной ручной установки. Нужен скрипт, автоматизирующий деплой мода в локальный плейсет HoI4 для быстрого in-game тестирования.

## What Changes

- **Скрипт деплоя** (`scripts/deploy.ps1`): PowerShell-скрипт, генерирующий descriptor.mod, создающий `.mod`-файл в папке модов HoI4, и регистрирующий мод в Paradox Launcher v2
- **Авто-определение путей**: определение путей к Steam-версии HoI4 через реестр Windows, ETT base mod, и пользовательской директории Documents
- **Поддержка зависимостей**: автоматическое указание ETT 1960 как зависимости в descriptor.mod
- **Интеграция с npm**: `npm run deploy` для быстрого деплоя одной командой

## Capabilities

### New Capabilities
- `mod-descriptor-generator`: Генерация descriptor.mod с метаданными, путями и зависимостями
- `playset-registration`: Регистрация мода в Paradox Launcher v2 (SQLite) и добавление в активный плейсет

### Modified Capabilities
<!-- Нет модифицируемых спек -->

## Impact

- `scripts/deploy.ps1` — новый скрипт деплоя
- `package.json` — новый скрипт `deploy`
- Зависимость: PowerShell 5.1+ (встроен в Windows 10/11)
- Внешнее взаимодействие: реестр Windows (путь к Steam), файловая система (Documents\Paradox), SQLite (launcher-v2.sqlite)
