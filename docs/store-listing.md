# App Store listing: draft (2026-12-06)

A draft for the author and the master thread, not text that has been submitted. It describes the first version on the App Store: the
weather comes from Open-Meteo and there is no iCloud sync. WeatherKit and sync are later steps in `docs/store-direction.md`; the
sentences to put back when one of them ships are at the end of this file. The first submission is in English only (the app itself
is in English and Japanese). Rules the text follows: no other app's or company's name anywhere (the keywords above all), except the credit that the weather data's licence
asks for;
Kitbag's own screens are "Today" and "the tools", never a home screen or a launcher (guideline 2.5.8); nothing is claimed that
was not checked (accessibility features, for example, are not mentioned: see `docs/accessibility.md`); no price or discount words.

## Name and subtitle

- Name (30 characters at most): **Kitbag: Student Toolkit** (23). The name under the icon on the Home Screen stays **Kitbag**
  (`CFBundleDisplayName`). The name check is repeated before submission by the GitHub management thread's gate.
- Subtitle (30): **Timetable, GPA, deadlines** (25)
- The App Store indexes the name and the subtitle, so their words (student, toolkit, timetable, gpa, deadlines) are not repeated in the
  keywords.

## Promotional text (170 at most; can change without a new version)

A student's day in one app: today's classes, what is due, your notes and the weather, with a timetable, a GPA calculator and a
calendar behind them. No account, no ads. (168)

## Description

Kitbag keeps what a student needs every day in one place.

TODAY
See the class that is on or comes next, the day's classes, what is due soon, your pinned notes and the weather, at a glance. Five
looks (Classic, Glass, Bento, Editorial, Compact) and five colour themes, in light or dark.

TIMETABLE
Terms with their dates, and the week as a page in the look of a printed school timetable. Course cards with credits, instructors
and rooms. Export the page as a PDF.

GPA
Grades term by term, with grading systems you can change to match your school. Imagine grades for courses that have none yet and
see what your GPA would be, or ask what a target needs. Import a grade list from a PDF.

CALENDAR AND DEADLINES
Assignments, exams, quizzes and projects with as many reminders as you like, each shown with the exact moment it will come. Done
and Snooze buttons right on the notification. A month page and a list. Import and export calendar files, or follow a calendar by
its web address.

NOTES
Write in Markdown that is styled as you type. Add photos and files, search, link a note to a course, and pin it to Today.

WEATHER
One screen: now, a week back and ten days ahead, an hourly chart and table, and each day's figures, for a place you choose by name.
Forecasts from Open-Meteo.com (CC BY 4.0).

ON YOUR IPHONE AND IPAD
Widgets for your next class, the day's list, the week and what is due. On an iPad the tools sit beside a sidebar and use the width of
the window. Back up everything to a file, or to a folder you choose such as one in iCloud Drive, and restore it on another device.

PRIVATE
No account, no ads, no tracking, no subscription. Your timetable, deadlines, notes and grades stay on your devices. Kitbag never
asks where you are. English and Japanese.

Kitbag is free software (GPL-3.0). Source code: https://github.com/tinylevers/Kitbag

## Keywords (100 characters at most, comma-separated, no spaces after commas, no names of other apps or companies)

`schedule,calendar,assignment,notes,university,college,course,grades,planner,homework,exam,semester`

(98 characters; every word is at least three characters; none repeats a word of the name or the subtitle. Counted again before submission.)

## Other fields

| Field | Draft |
|---|---|
| Primary category | Education |
| Secondary category | Productivity |
| Age rating | 4+ (no objectionable content; no content is shared with other people) |
| Price | Free, no in-app purchases, no ads (the author's decision, stated in `docs/store-direction.md`) |
| Copyright | 2026 Kosuke Satake |
| Support URL | https://tinylevers.pages.dev/kitbag/support/ (also in `App/Support/AppLinks.swift`, which shows the About row) |
| Privacy policy URL | https://tinylevers.pages.dev/kitbag/privacy/ (also in `AppLinks.swift`); the policy text is `PRIVACY.md` |
| Marketing URL | optional; none |
| Export compliance | No non-exempt encryption (`ITSAppUsesNonExemptEncryption` is `NO`) |
| Availability | All countries and regions except those of the European Union (the author's choice) |
| Languages | English for the first submission (the app itself is in English and Japanese) |
| Content rights | Contains third-party content: Open-Meteo weather data (CC BY 4.0, credited on the Weather screen and in Settings > About > Licences); everything else is the author's or invented (demo data); Apple Maps search is Apple's own service |
| What's New in 1.0 | First release on the App Store. |

## App Privacy (the questionnaire in App Store Connect)

Expected answer: **Data not collected.** Today the app sends the author nothing. Apple's definition of "collect" has to be
checked against the final build (the places it talks to are Apple's own place search, Open-Meteo, which receives the latitude and
longitude of the place the person chose and the network address any web request carries, and the host of a calendar the person
subscribes to); the answer is confirmed against Apple's guidance when the form is filled in, not assumed here.

## Screenshots (made from `tools/demo_data.py`, invented data only; guideline 2.3.9)

- iPhone, 1206x2622 (a 6.3-inch iPhone with a Dynamic Island, such as the iPhone 17 Pro or 18 Pro simulator; 1179x2556 also fits; a larger size
  is allowed but not required): Today, Timetable, GPA with the what-if, a deadline with its reminders, Notes, Weather.
- iPad 13-inch, 2064x2752 (or 2048x2732): Today in two columns, the Timetable board with the course list, Notes with the list and the open note, Weather.
- No status text that says "home screen" or "launcher", no other developer's app name or icon in any frame (the row under the tools shows the author's own Routeline and Mantissa and may appear), light appearance, 9:41 clock.
- Taken from simulators with `tools/capture_screens.sh` (an iPhone and an iPad Pro 13-inch, which give these two sizes). Apple's sizes are
  read again on the submission day, because Apple changes them.

## Sentences for later versions

- After the WeatherKit step: in WEATHER, replace the Open-Meteo credit with "Weather data from Apple Weather."; Content rights and the App Privacy
  list name Apple Weather instead of Open-Meteo.
- After the sync step: in ON YOUR IPHONE AND IPAD, "Keep your timetable, deadlines and notes on your iPhone and iPad with iCloud."; in PRIVATE,
  "(and in your own iCloud, if you turn sync on)" after "stay on your devices"; the App Privacy list gains the private iCloud database that the
  author cannot read.
