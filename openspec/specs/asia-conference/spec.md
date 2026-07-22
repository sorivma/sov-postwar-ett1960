## ADDED Requirements

### Requirement: Asian conference category opens on Japan capitulation
Система SHALL открыть категорию решений «Послевоенное урегулирование — Азия» при установке флага `sov_postwar_japan_capitulated`. Каждое решение требует траты очков из `sov_postwar_asia_points` и может быть выполнено только один раз.

#### Scenario: Conference category visible after Japan falls
- **WHEN** флаг `sov_postwar_japan_capitulated` установлен
- **THEN** категория решений «Послевоенное урегулирование — Азия» отображается для СССР

#### Scenario: Conference category hidden before Japan falls
- **WHEN** флаг `sov_postwar_japan_capitulated` НЕ установлен
- **THEN** категория решений НЕ отображается

### Requirement: Korea division decisions
Система SHALL предоставлять решения по Корее: Северная Корея как сателлит (10 очков) — стандартный раздел по 38-й параллели, и вся Корея как сателлит (25 очков) — требует контроль Сеула (штат 527).

#### Scenario: Standard Korea division
- **WHEN** игрок выбирает «Северная Корея — сателлит» И имеет ≥10 очков
- **THEN** 10 очков вычитается И Северная Корея создаётся как сателлит СССР И Южная Корея остаётся под контролем союзников

#### Scenario: Full Korea requires Seoul control
- **WHEN** игрок выбирает «Вся Корея — сателлит» НО СССР НЕ контролирует Сеул (штат 527)
- **THEN** решение НЕ отображается (visible = no)

#### Scenario: Full Korea with Seoul control
- **WHEN** игрок выбирает «Вся Корея — сателлит» И СССР контролирует Сеул И имеет ≥25 очков
- **THEN** 25 очков вычитается И вся Корея становится сателлитом СССР

### Requirement: Manchuria decisions
Система SHALL предоставлять решения по Маньчжурии: Маньчжурия — Китаю (0 очков, по умолчанию) и Маньчжурия — под влиянием СССР (15 очков, автономный тег под контролем).

#### Scenario: Manchuria returned to China by default
- **WHEN** игрок не выбирает решение по Маньчжурии И конференция завершается
- **THEN** Маньчжурия передаётся Китаю (без траты очков)

#### Scenario: Manchuria under Soviet influence
- **WHEN** игрок выбирает «Маньчжурия — под влиянием СССР» И имеет ≥15 очков
- **THEN** 15 очков вычитается И создаётся автономный тег Маньчжурии под контролем СССР

### Requirement: Island territories decisions
Система SHALL предоставлять решения по островным территориям: Южный Сахалин — СССР (5 очков), Курилы — СССР (5 очков), Порт-Артур — база СССР (5 очков), совместная оккупация Хоккайдо (20 очков).

#### Scenario: Sakhalin and Kurils annexed
- **WHEN** игрок выбирает «Южный Сахалин — СССР» и «Курилы — СССР» И имеет ≥10 очков суммарно
- **THEN** 10 очков вычитается И штаты 403 (Сахалин) и 404 (Курилы) передаются СССР

#### Scenario: Joint Hokkaido occupation
- **WHEN** игрок выбирает «Совместная оккупация Хоккайдо» И имеет ≥20 очков
- **THEN** 20 очков вычитается И северный Хоккайдо становится зоной СССР

#### Scenario: Port Arthur base established
- **WHEN** игрок выбирает «Порт-Артур — база СССР» И имеет ≥5 очков
- **THEN** 5 очков вычитается И СССР получает военную базу в Китае (штат 608)

### Requirement: Asia points pool is independent from Europe
Очки для азиатской конференции (`sov_postwar_asia_points`) SHALL быть независимы от европейских очков (`sov_postwar_conference_points`). Трата одних не влияет на другие.

#### Scenario: Spending Asia points does not affect Europe
- **WHEN** игрок тратит очки на азиатской конференции
- **THEN** `sov_postwar_conference_points` (европейские) НЕ изменяются
