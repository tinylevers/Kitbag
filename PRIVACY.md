# Privacy

Kitbag has no account, no analytics, no advertising and no server of its own. Nothing about you or your phone is sent to
the author. This was checked against the source on 2026-11-22 (every network address in Kitbag's own code is listed
below).

## What stays on your phone

- **Your timetable, deadlines, notes** (with the photos and files you attach), **grades and grading systems.** They are
  stored in the app's own storage on the phone. They are part of an iCloud or computer backup of the phone if you make
  one, and nowhere else. Kitbag does not use iCloud itself.
- **Your settings** (language, theme, which tools are shown, reminder choices, weather place, units).
- **Which of the author's other apps are installed:** Kitbag asks iOS, on the device, whether Routeline and Mantissa are installed, to
  decide whether a tap opens the app or its App Store page. The question is answered on the device and nothing is sent.
- **Your location:** Kitbag never asks for it and has no permission to read it. The weather is for a place you choose by
  name; only that place is kept.
- **The addresses of calendars you subscribe to** (a Canvas or Google "secret address" lets anyone who has it read that
  calendar). They are kept in the iOS keychain, never in a file, and are left out of backups made by Kitbag.
- **Notifications** (deadline and class reminders, the warning before the signature runs out) are scheduled on the phone
  and shown by iOS. Kitbag does not use push notifications.
- **Widgets** read a copy of the timetable, deadlines and theme that Kitbag keeps in an App Group folder shared only with
  Kitbag's own widgets.
- **Backups** (Settings > Data) are files you create and send yourself (AirDrop, Files). Kitbag never uploads them.

## What goes over the network

| To | What | Why |
|---|---|---|
| `api.open-meteo.com` ([Open-Meteo](https://open-meteo.com/)) | the latitude and longitude of the place you chose for the weather (never your position), and the measures wanted | the weather forecast and past weather |
| Apple's search for places (Apple Maps, through the system's MapKit) | the text you type when you search for a place, sent by iOS to Apple, not to the author | finding a place by name; Apple's privacy policy covers it |
| the address of each calendar you subscribe to | an ordinary web request for that file, with no account and no identifier from Kitbag | showing that calendar's events |

Kitbag counts what its own requests cost (bytes, by Wi-Fi or mobile data, by month) and keeps the count on the phone only, in
the app's settings; a backup leaves it out. Settings > Data usage shows it and lets you choose how often the weather and your
calendars are updated on each kind of connection.

Open-Meteo can see your phone's network address, as any web server can, and says in its terms that it keeps no personal
data. The calendar's host (Canvas, Google, ...) sees the request for your calendar as it does for any calendar app.
Kitbag sends the weather and calendar requests through a session that keeps nothing on disk.

## Permissions

- **Location:** none. Kitbag does not ask for it.
- **Notifications** (optional, asked for the first time a reminder is scheduled): reminders and the signature warning.
- **Photos:** none. Photos are chosen with the system picker, which gives Kitbag only the pictures you pick.
- **Files:** Kitbag reads only the files you pick (to import a timetable, a calendar file, a backup, or to attach).

## Contact

Questions: open an issue in the repository.
