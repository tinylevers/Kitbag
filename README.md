<p align="center">
  <img src="docs/icon.png" width="128" alt="Kitbag app icon">
</p>

<h1 align="center">Kitbag</h1>

<p align="center"><b>A student's everyday tools in one iPhone and iPad app: timetable, deadlines, notes, GPA and weather, brought together on a Today screen.</b></p>

Website: <https://tinylevers.pages.dev/kitbag/>

<p align="center">
  <a href="https://github.com/tinylevers/Kitbag/releases/latest"><b>Download</b></a> &nbsp;·&nbsp;
  <a href="#install">Install</a> &nbsp;·&nbsp;
  <a href="PRIVACY.md">Privacy</a> &nbsp;·&nbsp;
  <a href="https://github.com/tinylevers">More apps</a>
</p>

<p align="center">
  <img src="docs/screenshots/01-today.jpg" width="23%" alt="The Today screen: the date, the weather, the next class, what is due soon and pinned notes">
  <img src="docs/screenshots/02-timetable.jpg" width="23%" alt="A term's timetable as a weekly page of coloured class blocks">
  <img src="docs/screenshots/03-gpa.jpg" width="23%" alt="The GPA screen: the cumulative GPA and each term's courses with their grades">
  <img src="docs/screenshots/04-reminders.jpg" width="23%" alt="A deadline with its reminders, each showing the exact moment it will come">
</p>

## What it does

- See your day at a glance: the date, the weather, the class that is on or comes next, what is due soon and your pinned notes.
- Keep your timetable as a weekly page in the look of a printed school timetable, and export it as a PDF.
- Follow your GPA term by term, with grading systems you can change and what-if calculators.
- Keep track of deadlines with reminders you choose for each one, and Done and Snooze buttons right on the notification.
- Write notes in Markdown with photos and files, and read the weather on one screen.
- Use it on an iPhone or an iPad: on a wide window the tools sit beside a sidebar, and Today, the timetable, the calendar and
  the notes use the width.

## Install

Kitbag is on the App Store, for iPhone and iPad:
[Kitbag: Student Toolkit](https://apps.apple.com/app/kitbag-student-toolkit/id6843562077).

Each release on GitHub also has an unsigned `.ipa`, on purpose: sign it with your own Apple ID through a sideloading tool
such as AltStore or Sideloadly. The author has not tried this route; the details, the limits of a free Apple ID and the way
the author installs it are under [Install in detail](#install-in-detail).

1. Download `Kitbag-x.y.z-unsigned.ipa` and its `.sha256` from the [latest release](https://github.com/tinylevers/Kitbag/releases/latest).
2. Check the file: `shasum -a 256 -c Kitbag-x.y.z-unsigned.ipa.sha256`.
3. Open the `.ipa` in the sideloading tool and install it on your iPhone.

## Privacy

No account, no analytics, no advertising and no server of its own: nothing about you or your phone is sent to the author.
Your timetable, deadlines, notes and grades stay on the phone. The weather forecast, the place search (made by iOS with Apple Maps) and the calendars you
subscribe to by address use the network. Kitbag never asks where your phone is. [`PRIVACY.md`](PRIVACY.md) lists every address.

## About

With a free Apple ID, an app you sideload is widely reported to stop launching after 7 days, and a device to hold only
three such apps at a time (that comes from the sideloading tools' pages and community reports, not from Apple's
documentation). Kitbag keeps the tools of a student's day in one app, so it takes one of those slots, not several.

Kitbag began as the author's own everyday tool as a student, and is meant for any student, at any school.

This app was built with the help of Claude (Anthropic) through Claude Code; design, review and testing are by Kosuke Satake. Anthropic does not endorse this app.

## Features

- Today: the date, the class that is on or comes next, the day's classes, what is due soon and pinned notes, with the
  tools below. On a phone a tool opens full screen (the house button at the top right goes back to Today); on an iPad or
  any wide window the tools are in a sidebar and open beside it.
- Timetable: terms (semesters) with their dates, the week as an A4 page in the look of a printed school timetable (pastel
  blocks as tall as the class), a PDF export of that page, course cards with credits, course details with grade, deadlines
  and notes, and import and export as a readable JSON file.
- GPA: grades per course for any term (an old term can be entered with just its courses, credits and grades, no timetable
  needed), the cumulative GPA over the terms that count, a term graded on its own scale (study abroad) or left out of the
  cumulative GPA, courses left out or taken pass/fail, your own grading systems, credits earned, and a what-if
  calculator (imagined grades, imagined courses, courses left out) and the average a target GPA needs.
- Calendar: deadlines (assignments, exams, quizzes, projects) with as many local-notification reminders as you like (a day
  before, three hours before, on the morning...), set per kind of deadline and shown with the exact moment each will come,
  with Done and Snooze buttons on the notification itself, a month page with the
  day's classes and deadlines, and a list grouped by how soon each is due. Import a calendar file (`.ics`) after a
  preview, export deadlines or a term's classes as `.ics`, and subscribe to a Canvas or Google calendar by its address:
  its events show beside yours and on Today (the address stays in the keychain).
- Notes: Markdown that is styled as you type (headings, bold, italic, strike, code, links, checklists you can tick,
  numbered and bulleted lists, quotes) with a format bar above the keyboard, photos and files kept with the note,
  search, an optional course, and a pin that shows the note on the Today screen.
- Weather: everything on one screen, with no scrolling: now, a strip of days from a week back to ten ahead, a chart and
  an hourly table (temperature, feels like, rain chance and amount, wind and gusts, humidity, cloud, UV, pressure) for
  the day you pick, and the day's totals; for a place you search for. Data by
  [Open-Meteo](https://open-meteo.com/) (CC BY 4.0).
- Backup: Settings > Data exports everything (timetable, deadlines, notes with photos and files, settings) as one `.kitbag`
  file to send by AirDrop or keep in Files, and restores one (after asking, and after saving what was there). It is also the
  way to move to another iPhone. iCloud sync itself needs the iCloud capability, which a free Apple ID cannot use, so instead
  a backup folder you pick (in iCloud Drive, for example) takes a dated backup once a day, for another iPhone or iPad to
  restore.
- Widgets: the class on now or next, the day's list and the whole week as a timetable, and what is due next (tap a circle
  to mark one done), as widgets on the iOS Home Screen and Lock Screen.
- Settings: a language (system, English, 日本語), five colour themes and five styles (Classic, Glass, Bento, Editorial, Compact: the shapes and layout of Today and of every
  card, apart from the colours), light or dark, five app icons, and which tools and which parts of Today are shown and in what
  order.

## Install in detail

Apple only runs signed apps, so there are two ways.

**Take a release build (no build needed, but a second tool is).** Each
[release](https://github.com/tinylevers/Kitbag/releases) has an unsigned `Kitbag-<version>-unsigned.ipa` and its
checksum. Check the download with `shasum -a 256 -c Kitbag-<version>-unsigned.ipa.sha256`, then install the `.ipa` with a
sideloading tool that signs with your own Apple ID, such as [AltStore](https://altstore.io) or
[Sideloadly](https://sideloadly.io). The file is deliberately unsigned, so it carries no signature of mine. With a free
Apple ID, such tools are widely reported to install an app that stops opening after 7 days (it has to be signed again) and
to allow three apps at a time; that comes from the tools' own pages and community reports, not from Apple's documentation,
so check the tool's page for the current limits. Kitbag's widgets and its keychain use entitlements (an App Group, a
keychain group) that an unsigned file does not carry; a tool that does not add them leaves the widgets empty. The author
has not tried this route; the file is checked only as far as its contents (unsigned, licence texts present, no personal
data).

**Build it yourself (how the author installs it).** You need a Mac with Xcode 27 and
[XcodeGen](https://github.com/yonaskolb/XcodeGen) (`brew install xcodegen`). Kitbag has no other dependency.

1. `xcodegen generate`
2. Open `Kitbag.xcodeproj`, or:
   `xcodebuild -project Kitbag.xcodeproj -scheme Kitbag -destination 'platform=iOS Simulator,name=iPhone 18 Pro' -derivedDataPath build/DerivedData build CODE_SIGNING_ALLOWED=NO`

To run on an iPhone with a free Apple ID, copy `Config/Local.xcconfig.example` to `Config/Local.xcconfig` and put your team
in it. `tools/make_unsigned_ipa.sh` builds the release file (`build/release/Kitbag-<version>-unsigned.ipa` and its checksum).

## Keeping it installed (free Apple ID)

A build signed with a free Apple ID stops opening after seven days, and the signature only gets a new seven days when
Xcode asks Apple for a new provisioning profile. Kitbag shows what is left at the bottom of Today (and in
Settings) and warns with a notification two days before, the evening before and on the day.

`tools/refresh_device.sh` renews it from the Mac without opening Xcode (an iPhone or an iPad: it uses the only one that is paired; with several it does nothing but say which they are, and you name the one to renew with `--device <name or id>` or `KITBAG_DEVICE`, or take them all with `--all`; each device has its own signature and its own date): it moves this app's provisioning profile aside so
that the build fetches a new one, builds for the device and installs with `devicectl`, over the local network or, when it is plugged in, over a USB
cable (whichever the phone can be reached by; no AirDrop; over the network the phone and the Mac must be on the same
Wi-Fi, and the phone must be awake). Xcode cannot build for a locked phone ("needs to be unlocked to enable development
services"), so once a renewal is due the script waits up to 55 minutes for the device to be reachable and unlocked, and
builds the moment it is; if it never is, it tries again at the next hourly run. The one thing it always announces (a macOS
notification and a line in the log, at most every three hours for each device) is that the device is locked and needs you.
With `--all`, the devices wait side by side and build one at a time. The phone must be paired for network use once (Xcode >
Window > Devices and Simulators > "Connect via network"). `tools/refresh_device.sh --check` says when it last ran, whether
the phone is reachable and whether it is locked. `tools/install_refresh_agent.sh` installs a launchd agent that runs it every hour and does
something only once the last install is four days old (`--remove` takes it away); otherwise it is quiet, the
result is in `~/Library/Logs/KitbagRefresh.log` (`KITBAG_NOTIFY=1` adds macOS notifications for every result). Installing over a running app
closes it; the app's data stays.

## Architecture

A SwiftUI app (iOS 17 and later, iPhone and iPad) and a widget extension, over `KitbagCore`, a Swift package with the
logic (timetable, GPA, deadlines, calendar files, notes, weather decoding, backups), which is tested on the Mac without
a simulator. `AGENTS.md` has the file-by-file map. `docs/ipad-design.md` explains the wide layouts.

## Quality checks

- Test: `swift test`
- Format: `xcrun swift-format format -i -r App Sources Tests Package.swift`
- Lint: `xcrun swift-format lint --strict -r App Sources Tests Package.swift`
- Build: the `xcodebuild` command above
- Visual: run in the iOS Simulator (an iPhone and an iPad), open each tool, in light and dark

## Licence

Kitbag is free software under the GNU General Public License, version 3 (GPL-3.0): Copyright (c) 2026 Kosuke Satake
(see [LICENSE](LICENSE)). Third-party material is listed in `THIRD_PARTY.md`.

Kitbag is the official name of this project and <https://github.com/tinylevers/Kitbag> its official source;
forks use another name. The iPhone app on the App Store is offered under Apple's standard end user licence agreement.
