## ADDED Requirements

### Requirement: Register mod in launcher-settings.json
Скрипт SHALL добавить запись о моде в файл `<userdir>\launcher-settings.json` в секцию `mods`, если запись ещё не существует. JSON должен быть валидным после модификации.

#### Scenario: Mod not yet in launcher-settings.json
- **WHEN** скрипт проверяет `launcher-settings.json` и не находит `sov_postwar_ett1960` в `mods`
- **THEN** запись добавляется: `{"displayName": "SOV: Postwar 1945-1960", "enabled": true, "gameRegistryId": "mod/sov_postwar_ett1960.mod", "steamId": null}`

#### Scenario: Mod already registered
- **WHEN** запись с `gameRegistryId="mod/sov_postwar_ett1960.mod"` уже существует
- **THEN** скрипт обновляет поле `enabled` на `true` и не дублирует запись

### Requirement: Add mod to active playset
Скрипт SHALL добавить `"mod/sov_postwar_ett1960.mod"` в список модов активного плейсета в `launcher-settings.json` (секция `playsets` → активный → `mods` массив).

#### Scenario: Active playset exists
- **WHEN** `launcher-settings.json` содержит активный плейсет с `id` из поля `activePlaysetId`
- **THEN** `"mod/sov_postwar_ett1960.mod"` добавляется в массив `mods` активного плейсета (без дублирования)

#### Scenario: No active playset
- **WHEN** поле `activePlaysetId` отсутствует или указывает на несуществующий плейсет
- **THEN** скрипт создаёт новый плейсет с именем из `HOI4_PLAYSET` (или `"SOV Postwar Test"` по умолчанию) и устанавливает его активным

### Requirement: Playset name from environment variable
Скрипт SHALL читать название целевого плейсета из переменной окружения `HOI4_PLAYSET`. Если переменная не задана, использовать значение по умолчанию `"SOV Postwar Test"`. Если плейсет с таким именем не существует, он создаётся; если существует — мод добавляется в него.

#### Scenario: HOI4_PLAYSET set to custom name
- **WHEN** переменная `HOI4_PLAYSET` = `"WW2 Historical"`
- **THEN** мод добавляется в плейсет `"WW2 Historical"` (или создаётся, если его нет)

#### Scenario: HOI4_PLAYSET not set
- **WHEN** переменная `HOI4_PLAYSET` не задана
- **THEN** используется имя по умолчанию `"SOV Postwar Test"`

### Requirement: Preserve existing JSON structure
Скрипт SHALL сохранять все существующие поля и записи в `launcher-settings.json` при модификации. Нецелевые секции не должны изменяться.

#### Scenario: JSON has other mods and settings
- **WHEN** `launcher-settings.json` содержит другие моды, настройки графики, язык
- **THEN** после выполнения скрипта все неотносящиеся поля остаются нетронутыми

### Requirement: Report status to user
Скрипт SHALL выводить в консоль цветные сообщения о каждом шаге: обнаружение путей (синий), создание файлов (зелёный), ошибки (красный), предупреждения (жёлтый).

#### Scenario: Successful deployment
- **WHEN** все шаги выполнены без ошибок
- **THEN** выводится: «✓ descriptor.mod created», «✓ Mod file created», «✓ Added to playset», «Deploy complete. Restart launcher and launch HoI4.»

#### Scenario: Partial failure
- **WHEN** один из шагов не удался (например, `launcher-settings.json` заблокирован)
- **THEN** ошибка выводится красным, но предыдущие успешные шаги сохраняются
