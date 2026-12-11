# How Adzan works

- **Alarms run on the device, with no server.** Prayer times are scheduled as *local notifications* (`flutter_local_notifications`). The OS fires them at the set minute even when the app is closed or the phone is locked. Android uses `AlarmManager.setAlarmClock` and the alarm audio stream.
- **Prayer times** come from the free [Aladhan API](https://aladhan.com/prayer-times-api), with no key. The app fetches this month and next month and caches the responses for offline use. Method: Kemenag RI (20) in and around Indonesia, Muslim World League (3) elsewhere.
- **Location:** GPS, asked for once. If location is denied, the app guesses the city from the IP address (`ipwho.is`).
- **Top-ups:** iOS allows at most 64 pending local notifications per app, so the app schedules the next 60 prayers (12 days) and reschedules every time it opens or returns to the foreground. If you don't open the app for more than 12 days, the alarms stop until you open it again.


## Run it locally

```sh
flutter pub get
flutter run
```

After changing `assets/images/app_icon*.png`, regenerate the launcher icons:

```sh
dart run flutter_launcher_icons
```
