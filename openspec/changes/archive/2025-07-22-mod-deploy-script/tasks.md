## 1. Базовая инфраструктура скрипта

- [x] 1.1 Создать `scripts/deploy.ps1` с шапкой (requires PowerShell 5.1+, encoding UTF-8)
- [x] 1.2 Реализовать определение пути к пользовательской директории HoI4 через `[Environment]::GetFolderPath('MyDocuments')`
- [x] 1.3 Реализовать определение пути к Steam HoI4 через реестр (`HKLM\SOFTWARE\WOW6432Node\...\Steam App 394360`)
- [x] 1.4 Реализовать цветной вывод: `Write-Host` с `-ForegroundColor` (Green/Red/Yellow/Cyan)

## 2. Генерация descriptor.mod

- [x] 2.1 Собрать метаданные: `name`, `path` (абсолютный к `src/`), `supported_version="1.19.*"`, `tags`, `picture`
- [x] 2.2 Реализовать поиск ETT 1960: проверить `ugc_1778255798.mod` в `<userdir>\mod\`, извлечь `name`, добавить в `dependencies`
- [x] 2.3 Записать `descriptor.mod` в корень проекта (UTF-8 без BOM)
- [x] 2.4 Создать `sov_postwar_ett1960.mod` в `<userdir>\mod\` с теми же полями + `remote_file_id`

## 3. Регистрация в лаунчере

- [x] 3.1 Прочитать `<userdir>\launcher-settings.json` как PowerShell-объект (ConvertFrom-Json)
- [x] 3.2 Добавить запись мода в секцию `mods` (проверить на дубликат по `gameRegistryId`)
- [x] 3.3 Прочитать имя плейсета из `$env:HOI4_PLAYSET` (по умолчанию `"SOV Postwar Test"`)
- [x] 3.4 Найти или создать плейсет с заданным именем в секции `playsets`
- [x] 3.5 Добавить `"mod/sov_postwar_ett1960.mod"` в массив `mods` плейсета (без дубликатов)
- [x] 3.6 Установить плейсет как активный (`activePlaysetId`)
- [x] 3.7 Сохранить JSON обратно в `launcher-settings.json` с сохранением форматирования (Depth >= 3)

## 4. Интеграция и вывод

- [x] 4.1 Добавить `"deploy": "powershell -ExecutionPolicy Bypass -File scripts/deploy.ps1"` в `package.json`
- [x] 4.2 Реализовать итоговый вывод: список выполненных шагов с ✓, предупреждения с ⚠, ошибки с ✗
- [x] 4.3 Вывести инструкцию: «Restart Paradox Launcher and launch HoI4»
- [x] 4.4 Обработать ошибки: файл занят, нет доступа, отсутствует директория — не падать, выводить понятное сообщение

## 5. Тестирование

- [x] 5.1 Проверить генерацию descriptor.mod — открыть в блокноте, проверить поля
- [x] 5.2 Проверить создание `.mod` файла в `<userdir>\mod\`
- [x] 5.3 Проверить `launcher-settings.json` после деплоя на валидность JSON
- [x] 5.4 Запустить Paradox Launcher — убедиться что мод виден и включён в плейсете
- [x] 5.5 Проверить сценарий: ETT 1960 не установлен — скрипт предупреждает, но не падает
- [x] 5.6 Проверить `$env:HOI4_PLAYSET = "My Playset"` — мод добавляется в указанный плейсет
