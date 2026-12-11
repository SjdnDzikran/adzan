# Adzan

One job: an alarm at each of the five daily prayers (Subuh, Dzuhur, Ashar, Maghrib, Isya). No settings.

<p>
  <img src="design/screenshots/permission.png" width="240" alt="Permission screen">
  <img src="design/screenshots/active.png" width="240" alt="Active screen">
  <img src="design/screenshots/alarm.png" width="240" alt="Isya alarm firing with the app closed">
</p>

## How it works

- **Alarms run on the device, with no server.** Prayer times are scheduled as *local notifications* (`flutter_local_notifications`). The OS fires them at the set minute even when the app is closed or the phone is locked. Android uses `AlarmManager.setAlarmClock` and the alarm audio stream.
- **Prayer times** come from the free [Aladhan API](https://aladhan.com/prayer-times-api), with no key. The app fetches this month and next month and caches the responses for offline use. Method: Kemenag RI (20) in and around Indonesia, Muslim World League (3) elsewhere.
- **Location:** GPS, asked for once. If location is denied, the app guesses the city from the IP address (`ipwho.is`).
- **Top-ups:** iOS allows at most 64 pending local notifications per app, so the app schedules the next 60 prayers (12 days) and reschedules every time it opens or returns to the foreground. If you don't open the app for more than 12 days, the alarms stop until you open it again.

## Screens

The UI is mostly a generated illustration per state, with a thin layer of live text drawn on top:

| State | Background |
|---|---|
| Notifications not allowed | `assets/images/bg_permission.png`, with one "Allow notifications" button |
| Alarms active | `assets/images/bg_active.png`, with a bento grid: the next prayer as the big tile with its countdown, the other four around it, each with its own time-of-day watercolour (`assets/images/tile_*.png`) |

The design language follows the [Allo](https://allo.joshpuckett.me) specimen: paper `#fcfcfc`, ink `#111`, hairline rules, one warm spot colour, and Allo itself (OFL, bundled in `assets/fonts`) at roundness 50. The art is generated with Gemini. Prompts and safe text zones are in `design/ART_NOTES.md`.

## Run

```sh
flutter pub get
flutter run
```

Regenerate launcher icons after changing `assets/images/app_icon*.png`:

```sh
dart run flutter_launcher_icons
```
