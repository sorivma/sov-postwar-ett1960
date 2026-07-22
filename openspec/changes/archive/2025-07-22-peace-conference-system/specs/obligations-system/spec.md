## ADDED Requirements

### Requirement: Obligation decisions unlock on capital control
Система SHALL открывать решение-обязательство для каждой из 7 стран (Польша, Чехословакия, Венгрия, Румыния, Болгария, Югославия, Австрия), когда СССР или союзник по фракции контролирует столицу этой страны, И установлен флаг `sov_postwar_phase_counteroffensive`, И страна находится в войне с Германией.

#### Scenario: Warsaw captured
- **WHEN** штат 11 (Варшава) контролируется СССР или союзником по фракции И флаг `sov_postwar_phase_counteroffensive` установлен
- **THEN** решение по Польше становится доступным в категории «Обязательства»

#### Scenario: Capital captured before counteroffensive phase
- **WHEN** столица контролируется НО флаг `sov_postwar_phase_counteroffensive` НЕ установлен
- **THEN** решение по стране НЕ отображается

### Requirement: Multiple obligation options per country
Для каждой страны из списка система SHALL предоставлять 2–3 взаимоисключающих варианта, влияющих на стоимость требований на конференции. Выбор более мягкого варианта даёт меньше очков влияния, но снижает мировую напряжённость.

#### Scenario: Poland obligation — pro-Soviet choice
- **WHEN** игрок выбирает «Про-советское правительство» для Польши
- **THEN** переменная `sov_postwar_obligation_poland` устанавливается в 40 И требование «Польша — сателлит» на конференции стоит дешевле

#### Scenario: Poland obligation — free elections choice
- **WHEN** игрок выбирает «Свободные выборы» для Польши
- **THEN** переменная `sov_postwar_obligation_poland` устанавливается в 10 И открывается возможность нарушить обещание позже

### Requirement: Obligation decisions are one-time and mutually exclusive
Каждая страна SHALL иметь только одно активное обязательство. После выбора все альтернативные решения для этой страны должны быть скрыты.

#### Scenario: Obligation already chosen
- **WHEN** обязательство для страны уже выбрано
- **THEN** альтернативные решения для этой страны скрыты (visible = no)

### Requirement: Obligations affect conference costs
Выбранные обязательства SHALL модифицировать стоимость соответствующих требований на европейской конференции через модификатор переменной `sov_postwar_conference_points`.

#### Scenario: Pro-Soviet obligation discount
- **WHEN** для страны выбрано про-советское обязательство
- **THEN** стоимость требования «страна — сателлит» на конференции снижается на стоимость, пропорциональную значению обязательства
