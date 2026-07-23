## Context

Сабмод sov-postwar-ett1960 требует частого тестирования в игре. Структура: `src/` содержит все файлы мода, но они должны быть зарегистрированы в Paradox Launcher через `.mod`-файл в пользовательской директории HoI4. Сейчас это делается вручную.

Пути:
- Steam HoI4: `%ProgramFiles(x86)%\Steam\steamapps\common\Hearts of Iron IV\` или из реестра
- Пользовательская директория: `%USERPROFILE%\Documents\Paradox Interactive\Hearts of Iron IV\`
- Моды: `<userdir>\mod\`
- База лаунчера: `<userdir>\launcher-v2.sqlite`
- Base mod ETT 1960: Steam Workshop ID `1778255798`

## Goals / Non-Goals

**Goals:**
- Генерировать `descriptor.mod` с корректными метаданными и путём к `src/`
- Создавать `.mod` файл в `<userdir>\mod\` с указанием пути к проекту
- Регистрировать мод в `launcher-v2.sqlite` (таблица `mods`)
- Добавлять мод в активный плейсет (таблицы `playsets`, `playsets_mods`)
- Определять путь к ETT 1960 base mod (Steam Workshop) и устанавливать зависимость
- Интегрироваться как `npm run deploy`

**Non-Goals:**
- Управление несколькими плейсетами (только активный)
- Деплой на другие машины (только локальный)
- GUI-интерфейс (только CLI)
- Скачивание ETT 1960 (предполагается уже установленным через Steam Workshop)

## Decisions

### 1. PowerShell вместо Bash/WSL

**Решение**: PowerShell 5.1 (`deploy.ps1`), встроенный в Windows 10/11.

**Альтернатива**: Bash через Git Bash или WSL. Отвергнуто — требует дополнительных зависимостей. PowerShell имеет нативный доступ к реестру Windows и COM-объектам для работы с SQLite.

### 2. SQLite через System.Data.SQLite или обходной путь

**Решение**: Использовать PowerShell-модуль `PSSQLite` или напрямую читать/писать SQLite через .NET `System.Data.SQLite.dll`. Если модуль недоступен — работа через редактирование `launcher-settings.json` (JSON-файл с конфигурацией плейсетов, который лаунчер читает при старте).

**Альтернатива**: Только SQLite. Отвергнуто как единственный путь — лаунчер пересоздаёт SQLite из JSON при старте, так что запись в `launcher-settings.json` и перезапуск лаунчера — валидный fallback.

**Реализация**: Основной путь — `launcher-settings.json` (надёжнее, не требует внешних модулей). Опционально: прямой SQLite для мгновенного применения без перезапуска лаунчера.

### 3. Определение пути к Steam HoI4

**Решение**: Чтение реестра `HKLM\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\Steam App 394360\InstallLocation`.

**Альтернатива**: Хардкод пути. Отвергнуто — разные конфигурации (разные диски, Steam Library Folders).

### 4. Зависимость от ETT 1960

**Решение**: Искать ETT 1960 по Steam Workshop ID в `<userdir>\mod\ugc_1778255798.mod`. Если найден — указать `dependencies` в descriptor. Если нет — вывести предупреждение.

## Risks / Trade-offs

- **Риск**: Пользователь переместил Documents в другое место → Использовать `[Environment]::GetFolderPath('MyDocuments')` вместо хардкода
- **Риск**: Лаунчер перезаписывает SQLite при старте → Основной метод — JSON; SQLite опционально с предупреждением
- **Риск**: Несколько версий ETT 1960 в разных плейсетах → Брать `ugc_1778255798.mod` из папки `mod\`
- **Trade-off**: PowerShell vs кросс-платформенность → Проект только под Windows (игра HoI4 только на Windows)
