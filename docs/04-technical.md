# Технические заметки

## Привязка к существующим фокусам ETT

Новые послевоенные фокусы цепляются к существующим:
- `SOV_fourth_five_year_plan` — экономическая привязка
- `SOV_found_the_warsaw_pact` — военная привязка
- `SOV_found_the_comecon` — экономический блок
- `SOV_no_time_for_peace` — атомная гонка
- Событие `ett60.6` (смерть Сталина) — триггер развилки

## Условные обозначения

- `SOV_postwar_*` — все новые фокусы
- `sov_postwar.*` — все новые события (namespace)
- `SOV_postwar_*_idea` — новые идейные модификаторы

## Структура файлов

```
src/
├── common/
│   ├── national_focus/
│   │   └── sov_postwar.txt                      — послевоенные фокусы
│   ├── decisions/
│   │   ├── sov_postwar_conference.txt            — решения конференций Европа/Азия
│   │   ├── sov_postwar_obligations.txt           — решения обязательств (1943–45)
│   │   ├── sov_postwar_influence.txt             — борьба за влияние после войны
│   │   └── sov_postwar_decisions.txt             — космос, атом, прокси
│   ├── ideas/
│   │   └── sov_postwar_ideas.txt                 — идеи и модификаторы
│   ├── on_actions/
│   │   └── sov_postwar_on_actions.txt            — триггеры на капитуляции
│   ├── scripted_effects/
│   │   └── sov_postwar_conference.txt            — подсчёт очков, скрипты раздела
│   └── scripted_triggers/
│       └── sov_postwar_triggers.txt              — блокировка войн, фазовые проверки
├── events/
│   ├── sov_postwar_conference_events.txt         — события конференций
│   ├── sov_postwar_influence_events.txt          — события борьбы за влияние
│   └── sov_postwar_events.txt                    — общие послевоенные события
├── localisation/
│   ├── sov_postwar_l_russian.yml
│   └── sov_postwar_l_english.yml
└── gfx/
    └── interface/
        └── goals/
```
