# Accessibility: what was checked

App Store Connect has fields for the accessibility features an app supports (VoiceOver, Voice Control, Larger Text, Dark
Interface, Differentiate Without Color Alone, Sufficient Contrast, Reduced Motion). They are optional now and are expected to
become required. The rule, as the Mac app master thread read it: a feature may be claimed only if the app's main tasks can all
be done with it. This file is the record. Nothing is claimed from a guess; each line says how it was checked and what was not.

First written 2026-11-22 against 0.8.1; updated the same day after the fixes of the same afternoon (see the Results of
`docs/store-direction.md`). The devices are simulators (an iPhone and an iPad Pro 13-inch, dedicated to this project); **no real
device and no screen reader was used**, so every VoiceOver and Voice Control line is "not checked". The main tasks are: Today,
timetable, deadlines and calendar, notes, GPA, weather and settings.

| Feature | What was checked | Result | Can it be claimed? |
|---|---|---|---|
| **Larger Text** | Dynamic Type sizes: AX3 (about 235 %) and the largest (about 310 %), on the iPhone. The 43 fixed-size fonts now follow the text size (`scaledFont`), the default-size look is unchanged (Notes identical pixel for pixel, Today the same). At the accessibility sizes the weather header, legend and figures, the Today due-soon rows, the timetable's term header and the note titles stack or wrap; the day strip and the hourly table grow (the table scrolls sideways); the month page's numbers stop at the "xxxLarge" size and the Upcoming list covers the rest. Looked at at both sizes: Today, Timetable, Weather (header, chart, table, figures), GPA, Calendar (month and a new-deadline editor), Notes, Settings. | The main screens are usable at 235 % and at the largest size. The Timetable page itself is a drawn A4 page that does not scale (it opens in a viewer that zooms to 4x, and the course cards below it scale). **Not looked at:** the course, term and alert editors, the weather metric sheet, the widgets (the system sizes them), a note being typed at the largest size. | Probably yes for the main tasks; the author or the master thread decides whether a page that only zooms counts for the timetable. Not claimed yet. |
| **Dark Interface** | Settings > Theme has System, Light and Dark and five themes (two are dark only). Dark captures on the iPhone: Today (two styles), Timetable, Calendar, Notes (list and editor), GPA, Weather (and its metric sheet), Settings, Licences, the new-deadline editor; on the iPad 13-inch the same main eight. | All read well. A picker value in an editor kept the light accent when the phone's appearance was switched while the editor was open; opened in dark it is right. **Not looked at:** the glass and editorial Today styles, the course, term and alert editors, Data usage, Notifications, the widgets in dark. | Close. One more sweep of those screens. |
| **Sufficient Contrast** | WCAG ratios computed for what Kitbag chooses: the six theme palettes (accent 4.65 to 11.2 against the background and card; small headings of the two light themes were 3.4 to 4.5 and are now darker, 4.9 or better), and the bright system red, orange, green and cyan that were used for small text and symbols (2.2 to 3.9 on a light card), replaced by `Color.textRed`, `textOrange`, `textGreen`, `textCyan`: 4.6 or better on every background of every theme, light and dark. Primary text is the system label colour (12.9 to 17.2). | Everything Kitbag colours itself meets 4.5:1. **Not checked:** the system secondary label on each card, the pastel blocks behind class names, the weather symbol colours, the Increase Contrast setting (the app does not read it). | Not yet. |
| **Differentiate Without Color Alone** | Read and run. With the setting on (set in the simulator) the month page shows each deadline kind as its own symbol and a done day as a check, instead of coloured dots; an overdue date has a symbol as well as the red; the GPA what-if arrow is a shape; done deadlines are a check mark, not only green; courses always sit beside their code. | The cues that were colour-only now have a shape or a word. **Not checked:** the weather symbols and the temperature tints in the hourly table (the numbers carry the meaning), the style thumbnails in Settings. | Probably yes; one more look at every coloured mark before claiming. |
| **Reduced Motion** | Read: the only animations are a 0.15 s fade of a divider on Today and one `withAnimation` that opens the done deadlines; the `TimelineView`s redraw a clock once a minute and move nothing. No parallax, auto-play, spinning or zoom transitions of Kitbag's own. | Nothing to reduce beyond the system's own transitions, which follow the setting. **Not run** with Reduce Motion on. | Probably yes after one run with the setting on. |
| **VoiceOver** | Read: 31 `accessibilityLabel`s and 24 grouped elements in `App/`. A scan for buttons that hold only an image found one place, the two zoom buttons of the timetable viewer (now labelled "Zoom out" and "Zoom in", in both languages). The house button says "Today". | **Not run with VoiceOver.** The Weather chart, the drawn Timetable page, the Markdown editor and the Today styles have not been listened to. | **No.** Needs a pass, task by task, before the 1.0 submission (the master thread's plan): fix what does not work, claim only what does. |
| **Voice Control** | Not checked. It depends on controls having visible names or labels. | Not checked. | **No.** |

## What would finish the list

1. A dark sweep of the screens named above, one run with Reduce Motion on, a last look at the coloured marks (the three small
   ones).
2. Larger Text: the editors and the metric sheet at AX3, then decide about the timetable page.
3. VoiceOver and Voice Control: a full pass with the main tasks written down.

## Screenshots (guideline 2.3.9)

Every screenshot in the repository and every one made for the store is taken from `tools/demo_data.py`, which writes invented
courses, deadlines and notes ("MATH 101", "Dr. Example"). The author's own timetable (`Local/`, not committed) and grades are
never loaded for a screenshot. A 13-inch iPad set is needed for the store and is made with `tools/capture_screens.sh` on the
iPad Pro 13-inch simulator.
