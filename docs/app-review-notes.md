# Notes for App Review: draft (2026-11-22)

A draft of the text for the "Notes" field of the submission, for the author and the master thread. It describes the 1.0 build. A line
marked **[after 2b]** or **[after 3]** holds only once WeatherKit or iCloud sync is built and is removed otherwise. Nothing here has
been sent to anyone.

## What the app is (guideline 4.2)

Kitbag is one toolkit for a university or school student's day, made of six tools that work together around a Today screen: a
Timetable (terms, a weekly page, PDF export), a Calendar with deadlines and reminders, Notes (Markdown, photos and files), a GPA
calculator, Weather, and Settings, plus Home Screen and Lock Screen widgets of the timetable and the deadlines. A deadline links to a
course of the timetable, a note links to a course, and Today shows the next class, what is due and the pinned notes from all of
them. It does not contain or load other apps, and it has no place for links or apps that a person adds.

## Signing in and testing

- There is no account and no sign-in; no demo account is needed.
- First launch shows Today with no data. To see it filled: Timetable > the menu > Import a file, or add a course (the plus
  button), then add a deadline in Calendar. The author can supply a sample timetable file made of invented data on request.
- Weather: open Weather > Choose a place, type a city name, pick it. The search is Apple's own (MapKit). The app never asks for the
  location of the device and has no location permission.
- Notifications are optional and asked for the first time a reminder is scheduled; they are local notifications (no server, no push
  from the author).

## Permissions and what leaves the device

- No location, contacts, camera, microphone, photo library access or tracking. Photos and files are chosen with the system pickers.
- Network: the weather forecast (**[after 2b]** Apple WeatherKit, with Apple's attribution on every screen that shows it), the place
  search (Apple's MapKit), and a calendar feed only if the person enters its address. The author runs no server and receives nothing.
- Calendar feeds (guideline 5.2.2): the person pastes the web address of their own school or calendar feed (an .ics address); the
  app fetches that file with an ordinary request carrying no account and no Kitbag identity, and keeps the address in the keychain.
- **[after 3]** iCloud: optional sync of the timetable, deadlines and notes in the person's private CloudKit database, asked once
  after an update and never switched on by itself. The author cannot read it. The `remote-notification` background mode is used
  only for CloudKit's change notifications (guideline 2.5.4); the app runs no other background work and has no other background
  mode.

## Content and rights

- All screenshots and sample data are invented. The weather data **[after 2b]** is Apple's. The source code is free software
  (GPL-3.0) at https://github.com/kosuke-apps/Kitbag; the copy from the App Store is under Apple's standard Licensed Application End
  User License Agreement (stated in the app, in Settings > About > Licences).
- No other developer's app, name or icon is used. The only reference to other apps is a fixed row of two, "More from the author"
  (the row's heading in the app is "Apps"), under the tools: the real icon and name of the author's own Routeline and Mantissa.
  Tapping one leaves Kitbag, to the installed app or, if it is not installed, to its App Store page. Nothing of them runs in
  Kitbag, nothing can be added to the row, and the row is not part of the list of tools. Whether an app is installed is asked of
  iOS on the device (`canOpenURL`, with only the two apps' reverse-domain schemes in `LSApplicationQueriesSchemes`); nothing is
  sent (5.1.2). A row appears only once the app has an App Store address.
- Export compliance: the app uses only HTTPS and the system keychain (`ITSAppUsesNonExemptEncryption` is false).

## Support and privacy

Support and privacy-policy links are in the store listing and in Settings > About **[addresses to be decided]**.
