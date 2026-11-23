# App Store listing: draft (2026-11-22)

A draft for the author and the master thread, not text that has been submitted. It describes the app as it will be at 1.0 (after the
WeatherKit and sync steps in `docs/store-direction.md`); a line marked **[after 2b]** or **[after 3]** is true only once that step
exists and is removed if it does not. Rules the text follows: no other app's or company's name anywhere (the keywords above all);
Kitbag's own screens are "Today" and "the tools", never a home screen or a launcher (guideline 2.5.8); nothing is claimed that
was not checked (accessibility features, for example, are not mentioned: see `docs/accessibility.md`); no price or discount words.

## Name and subtitle

- Name (30 characters at most): **Kitbag**. The name check is repeated before submission by the GitHub management thread's gate.
- Subtitle (30): **Timetable, GPA, deadlines** (25)

## Promotional text (170 at most; can change without a new version)

A student's day in one app: today's classes, what is due, your notes and the weather, with a timetable, a GPA calculator and a
calendar behind them. No account, no ads. (150)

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
**[after 2b]** Weather data from Apple Weather.

ON YOUR IPHONE AND IPAD
Widgets for your next class, the day's list, the week and what is due. On an iPad the tools sit beside a sidebar and use the width of
the window. **[after 3]** Keep your timetable, deadlines and notes on your iPhone and iPad with iCloud.

PRIVATE
No account, no ads, no tracking, no subscription. Your timetable, deadlines, notes and grades stay on your devices **[after 3]**
(and in your own iCloud, if you turn sync on). Kitbag never asks where you are. English and Japanese.

Kitbag is free software (GPL-3.0). Source code: https://github.com/kosuke-apps/Kitbag

## Keywords (100 characters at most, comma-separated, no spaces after commas, no names of other apps or companies)

`timetable,schedule,gpa,calendar,deadline,assignment,notes,student,university,college,course,grades`

(98 characters. Counted again before submission.)

## Other fields

| Field | Draft |
|---|---|
| Primary category | Education |
| Secondary category | Productivity |
| Age rating | 4+ (no objectionable content; no content is shared with other people) |
| Price | Free, no in-app purchases, no ads (the author's decision, stated in `docs/store-direction.md`) |
| Copyright | 2026 Kosuke Satake |
| Support URL | **to be decided** (the author chooses where the support page lives); then set in `App/Support/AppLinks.swift` |
| Privacy policy URL | **to be decided**; the policy is `PRIVACY.md`, to be published as a web page; then set in `AppLinks.swift` |
| Marketing URL | optional; none |
| Export compliance | No non-exempt encryption (`ITSAppUsesNonExemptEncryption` is `NO`) |
| Content rights | All content is the author's or invented (demo data); Apple Weather and Apple Maps search are Apple's own services |
| What's New in 1.0 | First release on the App Store. |

## App Privacy (the questionnaire in App Store Connect)

Expected answer: **Data not collected.** Today the app sends the author nothing. Apple's definition of "collect" has to be
checked against the final build (the places it talks to are Apple's own search, **[after 2b]** Apple Weather and **[after 3]** a
private iCloud database that the author cannot read); the answer is confirmed against Apple's guidance when the form is filled in,
not assumed here.

## Screenshots (made from `tools/demo_data.py`, invented data only; guideline 2.3.9)

- iPhone, the largest size Apple asks for: Today, Timetable, GPA with the what-if, a deadline with its reminders, Notes, Weather.
- iPad 13-inch: Today in two columns, the Timetable board with the course list, Notes with the list and the open note, Weather.
- No status text that says "home screen" or "launcher", no other developer's app name or icon in any frame (the row under the tools shows the author's own Routeline and Mantissa and may appear), light appearance, 9:41 clock.
- Taken from simulators with `tools/capture_screens.sh` (an iPhone and an iPad Pro 13-inch); the exact device names are decided at
  submission, because Apple changes the required sizes.
