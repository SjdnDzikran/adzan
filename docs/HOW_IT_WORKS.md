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

## Sound

Each alarm plays the opening takbir (Allahu Akbar four times, 26.6 s) of the Adzan recorded at Masjidil Haram, Makkah, on 21 January 2013 by Seyfula Islam, published on Wikimedia Commons under CC BY 3.0 ([source](https://commons.wikimedia.org/wiki/File:Adhan,_Great_Mosque_of_Mecca_-_Jan_21,_2013.webm)). Only the takbir is used because:

- iOS plays at most 30 seconds of a notification sound.
- The takbir is the same in all five calls, so the Subuh call's extra line ("as-salatu khayrun minan naum") never plays at the wrong prayer.
- The full recording is cut off before its last line.

The clip was cut from 7.0 s to 33.6 s, made mono, loudness-normalised to -14 LUFS and given short fades:

- iOS: `ios/Runner/adzan.caf` (IMA4), set as `DarwinNotificationDetails.sound`.
- Android: `android/app/src/main/res/raw/adzan.mp3`, on the `adzan` channel, played on the alarm stream. Android locks a channel's sound when the channel is created, so the old `prayer_alarm` channel is deleted at start-up. `res/raw/keep.xml` stops release builds from stripping the file.

## Pictures

The top of the screen shows one of five scenes (`assets/images/scene_*.png`), picked by `PrayerSchedule.period`: the latest prayer that has begun. Ninety minutes after Subuh the Dzuhur daylight scene takes over, so the morning isn't shown as dawn. Before the times have loaded, `periodByHour` guesses from the clock. The status bar turns light over the Isya night scene.
