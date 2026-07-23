## ADDED Requirements

### Requirement: Generate descriptor.mod with correct metadata
Скрипт SHALL генерировать файл `descriptor.mod` в корне проекта с обязательными полями: `name`, `path`, `supported_version`, `tags`, `picture`. Файл кодируется в UTF-8 без BOM.

#### Scenario: Descriptor generated with project name
- **WHEN** скрипт запущен из корня проекта
- **THEN** `descriptor.mod` создан с полем `name="SOV: Postwar 1945-1960"`

#### Scenario: Path points to src directory
- **WHEN** скрипт определяет абсолютный путь к проекту
- **THEN** поле `path` содержит абсолютный путь к `src/`, например `path="C:/Users/.../sov-postwar-ett1960/src"`

#### Scenario: Supported version matches game version
- **WHEN** скрипт генерирует descriptor
- **THEN** поле `supported_version="1.19.*"`

### Requirement: Detect and include ETT 1960 dependency
Скрипт SHALL искать файл `ugc_1778255798.mod` в `<userdir>\mod\` и, если найден, добавлять `dependencies` с именем ETT 1960 в descriptor.mod.

#### Scenario: ETT 1960 found in mod directory
- **WHEN** файл `ugc_1778255798.mod` существует в `<userdir>\mod\`
- **THEN** descriptor.mod содержит `dependencies = { "Extended Tech Tree 1960" }`

#### Scenario: ETT 1960 not found
- **WHEN** файл `ugc_1778255798.mod` отсутствует
- **THEN** скрипт выводит предупреждение «ETT 1960 not found — install via Steam Workshop» и НЕ добавляет dependencies

### Requirement: Determine HoI4 user directory path
Скрипт SHALL определять путь к пользовательской директории HoI4 через `[Environment]::GetFolderPath('MyDocuments')` + `\Paradox Interactive\Hearts of Iron IV`.

#### Scenario: Standard Documents path
- **WHEN** скрипт выполняется на Windows 10/11
- **THEN** путь разрешается в `C:\Users\<user>\Documents\Paradox Interactive\Hearts of Iron IV`

### Requirement: Create .mod file in mod directory
Скрипт SHALL создавать файл `<modname>.mod` в `<userdir>\mod\`, содержащий те же метаданные что и descriptor.mod плюс поле `remote_file_id` с уникальным ID.

#### Scenario: Mod file created
- **WHEN** скрипт завершает генерацию
- **THEN** файл `sov_postwar_ett1960.mod` существует в `<userdir>\mod\` с полем `path="<absolute-path>/src"` и `remote_file_id="sov_postwar_ett1960"`
