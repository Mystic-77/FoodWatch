# FoodWatch

Connect IQ widget for Garmin Forerunner 265 (Monkey C) that nudges meal timing,
mindful eating, and coffee/energy suggestions based on wake time, activity load,
and manual check-ins.

## Status

MVP skeleton per the initial HLD/LLD:
- Daily state machine: `AWAITING_WAKE` -> `DAY_ACTIVE` -> `DAY_COMPLETE` (`source/DayState.mc`)
- Nudge message logic for coffee/breakfast/lunch/snack/dinner (`source/NudgeLogic.mc`)
- Widget view with a 60s timer loop checking due slots (`source/FoodWatchView.mc`)
- Check-in menu for energy level, mood tag, manual wake confirm (`source/CheckInMenu.mc`)

## Not yet wired up

- Real sleep-duration detection via SleepMonitor API (currently manual wake-confirm only)
- Settings screen for cheat day / thresholds / meal offsets (currently hardcoded)
- History-based personal activity baseline (currently a fixed step-count tier)
- Optional RPi5 sync for long-term history/trends (out of scope for MVP)

## Building

Requires the [Connect IQ SDK](https://developer.garmin.com/connect-iq/sdk/) and the
Monkey C VS Code extension or `monkeyc` CLI. Target device: `fr265`.

```
monkeyc -f monkey.jungle -o bin/FoodWatch.prg -y <developer_key.der> -d fr265
```

Test in the Connect IQ simulator (`connectiq` + `monkeydo`).
