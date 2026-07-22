## ADDED Requirements

### Requirement: Calculate European conference points on Germany capitulation
Система SHALL при капитуляции Германии подсчитать очки для европейской конференции, суммируя значения за каждый ключевой город, контролируемый СССР. Результат сохраняется в переменную `sov_postwar_conference_points` на стране СССР.

#### Scenario: USSR controls Berlin and Prague
- **WHEN** Германия капитулирует И СССР контролирует Берлин (штат 64) и Прагу (штат 9)
- **THEN** `sov_postwar_conference_points` увеличивается на 20 (Берлин) + 10 (Прага) = 30 очков

#### Scenario: USSR does not control any key city
- **WHEN** Германия капитулирует И СССР НЕ контролирует ни один ключевой город из списка
- **THEN** `sov_postwar_conference_points` устанавливается в 0 (минимальный порог)

### Requirement: City point values match design specifications
Система SHALL использовать фиксированные значения очков для каждого города согласно дизайн-документу: Берлин — 20, Вена — 10, Прага — 10, Варшава — 5, Будапешт — 5, Бухарест — 5, София — 5, Белград — 5, Кёнигсберг — 5, Бреслау — 5, Данциг — 5, Штеттин — 3, Дрезден — 3, Лейпциг — 3, Мюнхен — 3, Гамбург — 3, Копенгаген — 3, Нарвик — 2.

#### Scenario: Point total matches sum of controlled cities
- **WHEN** СССР контролирует Берлин (20), Варшаву (5), Кёнигсберг (5), Бреслау (5), Данциг (5)
- **THEN** итоговые очки равны 40

### Requirement: Calculate Asian conference points on Japan capitulation
Система SHALL при капитуляции Японии подсчитать очки для азиатской конференции, суммируя значения за контроль городов в Маньчжурии, Корее и на островах. Результат сохраняется в переменную `sov_postwar_asia_points` на стране СССР.

#### Scenario: USSR controls Pyongyang and Seoul
- **WHEN** Япония капитулирует И СССР контролирует Пхеньян (штат 525, 10 очков) и Сеул (штат 527, 10 очков)
- **THEN** `sov_postwar_asia_points` = 20

#### Scenario: USSR controls all Manchurian cities
- **WHEN** Япония капитулирует И СССР контролирует Харбин (5), Мукден (5), Порт-Артур (5), Сахалин (5), Курилы (5)
- **THEN** `sov_postwar_asia_points` = 25

### Requirement: Obligation bonuses add to conference points
Выбранные обязательства SHALL добавлять бонусные очки к `sov_postwar_conference_points` пропорционально значению обязательства.

#### Scenario: Pro-Soviet obligations provide full bonus
- **WHEN** все обязательства выбраны как про-советские (максимальные значения)
- **THEN** итоговые очки включают полные бонусы от обязательств
