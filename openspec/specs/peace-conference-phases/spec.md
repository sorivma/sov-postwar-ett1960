## ADDED Requirements

### Requirement: Counteroffensive phase trigger
Система SHALL выставлять глобальный флаг `sov_postwar_phase_counteroffensive`, когда СССР впервые захватывает любой штат западнее своих границ 1939 года, находясь в войне с Германией. После установки флага открывается категория решений «Обязательства перед освобождёнными странами».

#### Scenario: First western state captured
- **WHEN** СССР контролирует хотя бы один штат западнее границ 1939 года И находится в войне с GER
- **THEN** флаг `sov_postwar_phase_counteroffensive` устанавливается навсегда

#### Scenario: Trigger does not fire before war with Germany
- **WHEN** СССР не находится в войне с GER
- **THEN** флаг `sov_postwar_phase_counteroffensive` НЕ устанавливается даже при контроле западных штатов

### Requirement: Germany capitulation phase trigger
Система SHALL выставлять глобальный флаг `sov_postwar_germany_capitulated` при капитуляции Германии, если СССР находится в войне с Германией. После установки флага открывается категория решений «Послевоенное урегулирование — Европа» и блокируются новые свободные войны.

#### Scenario: Germany capitulates while at war with USSR
- **WHEN** Германия капитулирует И СССР находится в войне с GER
- **THEN** флаг `sov_postwar_germany_capitulated` устанавливается навсегда И флаг `sov_postwar_rails_active` устанавливается

#### Scenario: Germany capitulates without USSR involvement
- **WHEN** Германия капитулирует НО СССР НЕ находится в войне с GER
- **THEN** флаги `sov_postwar_germany_capitulated` и `sov_postwar_rails_active` НЕ устанавливаются

### Requirement: Japan capitulation phase trigger
Система SHALL выставлять глобальный флаг `sov_postwar_japan_capitulated` при капитуляции Японии, если СССР находится в войне с Японией. После установки флага открывается категория решений «Послевоенное урегулирование — Азия».

#### Scenario: Japan capitulates while at war with USSR
- **WHEN** Япония капитулирует И СССР находится в войне с JAP
- **THEN** флаг `sov_postwar_japan_capitulated` устанавливается навсегда

#### Scenario: Japan capitulates without USSR involvement
- **WHEN** Япония капитулирует НО СССР НЕ находится в войне с JAP
- **THEN** флаг `sov_postwar_japan_capitulated` НЕ устанавливается

### Requirement: War declaration lock during rails period
Система SHALL блокировать объявление свободных войн СССР, пока установлен флаг `sov_postwar_rails_active`, за исключением скриптованных целей (определённых белым списком войн). Флаг снимается событием в 1960 году.

#### Scenario: Attempt to declare war during rails period
- **WHEN** флаг `sov_postwar_rails_active` установлен И цель не в белом списке
- **THEN** СССР НЕ может объявить войну цели

#### Scenario: Rails flag lifted after 1960
- **WHEN** наступает 1960 год И флаг `sov_postwar_rails_active` установлен
- **THEN** флаг `sov_postwar_rails_active` снимается И свободные войны снова разрешены
