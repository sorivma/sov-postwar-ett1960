## ADDED Requirements

### Requirement: Dashboard category visible during conference
Система SHALL отображать отдельную категорию решений «Обзор конференции» (`sov_postwar_conference_dashboard`), видимую когда активна хотя бы одна из фаз: `sov_postwar_phase_counteroffensive`, `sov_postwar_germany_capitulated`, или `sov_postwar_japan_capitulated`. Категория использует узнаваемую иконку и отображается выше категорий с actionable-решениями.

#### Scenario: Dashboard visible during counteroffensive phase
- **WHEN** флаг `sov_postwar_phase_counteroffensive` установлен
- **THEN** категория «Обзор конференции» отображается в панели решений СССР

#### Scenario: Dashboard hidden before any phase
- **WHEN** ни один из фазовых флагов НЕ установлен
- **THEN** категория «Обзор конференции» скрыта

### Requirement: Key cities tracker dashboard
Система SHALL отображать дашборд-решение «Ключевые города Европы», которое показывает список всех 18 ключевых городов с индикацией контроля: зелёная отметка (☑) если штат контролируется СССР, красный крест (☐) если нет, и количество очков, которое город даст на конференции. Информация отображается через `custom_effect_tooltip`.

#### Scenario: Berlin controlled by USSR
- **WHEN** штат 64 (Берлин) контролируется СССР
- **THEN** в дашборде «Ключевые города Европы» для Берлина отображается ☑ и «20 очков»

#### Scenario: Munich not controlled by USSR
- **WHEN** штат 53 (Мюнхен) НЕ контролируется СССР
- **THEN** в дашборде для Мюнхена отображается ☐ и «3 очка»

#### Scenario: Dashboard updates dynamically
- **WHEN** контроль над штатом переходит к СССР
- **THEN** дашборд при следующем открытии показывает обновлённый статус (☑ вместо ☐)

### Requirement: Asian cities tracker dashboard
Система SHALL отображать дашборд-решение «Ключевые города Азии» с аналогичной механикой для 7 азиатских городов (Пхеньян, Сеул, Харбин, Мукден, Порт-Артур, Сахалин, Курилы).

#### Scenario: Pyongyang controlled, Seoul not controlled
- **WHEN** штат 525 (Пхеньян) контролируется СССР И штат 527 (Сеул) НЕ контролируется СССР
- **THEN** Пхеньян: ☑ 10 очков, Сеул: ☐ 10 очков

### Requirement: Influence breakdown dashboard
Система SHALL отображать дашборд-решение «Расклад влияния», показывающий для каждой из 7 стран Восточной Европы текущий баланс влияния СССР vs Антанта через переменные `sov_postwar_influence_<country>`. Формат: название страны, полоска влияния (текстовая), числовое значение.

#### Scenario: Poland under full Soviet influence
- **WHEN** `sov_postwar_influence_poland` ≥ 80
- **THEN** дашборд показывает «Польша: СССР ████████░░ 80/20 Антанта»

#### Scenario: Yugoslavia split evenly
- **WHEN** `sov_postwar_influence_yugoslavia` ≈ 50
- **THEN** дашборд показывает «Югославия: СССР █████░░░░░ 50/50 Антанта»

### Requirement: Conference points balance dashboard
Система SHALL отображать дашборд-решение «Баланс очков», показывающий текущие значения `sov_postwar_conference_points` (европейские) и `sov_postwar_asia_points` (азиатские), а также суммарную стоимость всех ещё не выполненных требований.

#### Scenario: European conference active with 65 points
- **WHEN** `sov_postwar_conference_points` = 65 И `sov_postwar_germany_capitulated` установлен
- **THEN** дашборд показывает «Очки Европа: 65» и перечень доступных требований с их стоимостью

#### Scenario: Asian conference not yet active
- **WHEN** `sov_postwar_japan_capitulated` НЕ установлен
- **THEN** секция «Очки Азия» показывает «Конференция ещё не началась»

### Requirement: Dashboard decisions are non-interactive
Все дашборд-решения SHALL быть неинтерактивными: `allow = { always = no }`, `cost = 0`. Игрок не может их «выполнить» — они служат только для отображения информации. При наведении показывается `custom_effect_tooltip` с детальной информацией.

#### Scenario: Player hovers over dashboard decision
- **WHEN** игрок наводит курсор на дашборд-решение «Ключевые города Европы»
- **THEN** отображается tooltip с полным списком городов и статусом контроля

### Requirement: Visual polish via color coding and icons
Система SHALL использовать цветовое кодирование в дашбордах: зелёный (§G) для контролируемых штатов и высокого влияния, красный (§R) для неконтролируемых и низкого влияния, жёлтый (§Y) для нейтрального/промежуточного. Scripted localisation SHALL использовать эти цветовые теги для форматирования вывода.

#### Scenario: High Soviet influence displayed in green
- **WHEN** влияние СССР на страну ≥ 70
- **THEN** значение влияния отображается зелёным цветом (§G)

#### Scenario: Low Soviet influence displayed in red
- **WHEN** влияние СССР на страну ≤ 30
- **THEN** значение влияния отображается красным цветом (§R)
