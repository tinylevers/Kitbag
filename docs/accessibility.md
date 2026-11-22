# Accessibility: what was checked (2026-11-22)

App Store Connect has fields for the accessibility features an app supports (VoiceOver, Voice Control, Larger Text, Dark
Interface, Differentiate Without Color Alone, Sufficient Contrast, Reduced Motion). They are optional now and are expected to
become required. Apple's rule, as the Mac app master thread read it: a feature may be claimed only if the app's main tasks can
all be done with it. This file is the record. Nothing is claimed from a guess; a line says how it was checked and what was not.

The build checked is 0.7.0 plus the changes of 0.8.0 (the guests are out, the place picker uses Apple's search). The devices
are simulators (an iPhone and an iPad Pro 13-inch, dedicated to this project); **no real device and no screen reader was
used**, so every VoiceOver and Voice Control line is "not checked".

| Feature | What was checked | Result | Claim now? |
|---|---|---|---|
| **Dark Interface** | Settings > Theme has System, Light and Dark, and five themes (two are dark only). Captured in dark: on the iPhone Today (two styles), Timetable, Calendar, Notes (list and editor), GPA, Weather, Settings; on the iPad 13-inch the same eight. All read well. | Looks complete for the main screens. **Not checked:** the widgets in dark, the editors and sheets (term, deadline, alert, subscriptions, data usage, licences), the other three styles in dark. | Not yet. Closest to ready: one sweep of the sheets and the widgets. |
| **Sufficient Contrast** | Ratios computed (WCAG) for the theme colours that Kitbag chooses itself, against the theme's background and card. Accent: 4.65 to 11.2 in all six palettes. Small section headings were **3.4 to 4.0 (Ivory light) and 3.7 to 4.5 (Slate light)**: darkened to `0x706148` and `0x58627C` (5.6 and 4.9 or better on the background). Primary text is the system label colour (12.9 to 17.2 on the backgrounds). | Theme text colours now meet 4.5:1. **Not checked:** the system secondary label on each card, the pastel block colours behind class names, the deadline-kind colours, the weather symbol colours, the Increase Contrast setting (the app does not read it). | Not yet. |
| **Larger Text** | Captured on the iPhone at the three largest accessibility sizes (AX2, AX3 and the largest). Today, Calendar, Notes, GPA and Settings stay usable (long titles truncate). **Weather does not**: the hourly table and the chart legend keep small fixed sizes (15 fixed-size fonts in `WeatherView`) and at the largest size the legend and the header break letter by letter. The **Timetable page** is a drawn A4 page and does not scale (its course cards below do), and its term header breaks at the largest size. Today's Due soon truncates names. | **Fails** for Weather and the Timetable page. | **No.** To claim it: let the hourly table and legend scale or scroll, give the legend and the term header a vertical layout, and re-run these captures. |
| **Reduced Motion** | Read: the only animations are a 0.15 s fade of a divider on Today and one `withAnimation` that opens the done deadlines; the `TimelineView`s redraw a clock once a minute and move nothing. No parallax, auto-play, spinning or zoom transitions of Kitbag's own. | Nothing to reduce beyond the system's own transitions, which follow the setting. **Not run** with Reduce Motion on. | Probably yes after one run with the setting on; not claimed yet. |
| **Differentiate Without Color Alone** | Read: the app does not read the setting. Colour is the only cue in some places: the dots on the month page (a deadline's kind), an overdue date in red, the green and red change in the GPA what-if, an orange "add credits". Course colours always sit beside the course code, so they are fine. | Several colour-only cues. | **No.** Add a shape or word to the month-page dots, the overdue date and the what-if change, then re-check. |
| **VoiceOver** | Read: 31 `accessibilityLabel`s and 24 grouped elements in `App/`. A scan for buttons that hold only an image found one place, the two zoom buttons of the timetable viewer (fixed in this change: they are labelled "Zoom out" and "Zoom in", in both languages). The house button says "Today". | **Not run with VoiceOver.** The Weather chart, the drawn Timetable page, the Markdown editor and the Today styles have not been listened to. | **No.** Needs a pass with VoiceOver on a device or in the Simulator's Accessibility Inspector, task by task. |
| **Voice Control** | Not checked. It depends on controls having visible names or labels; the scan above is the only evidence. | Not checked. | **No.** |

## What would make them claimable (in order of effort)

1. Dark Interface: one sweep of the sheets, editors and widgets in dark.
2. Reduced Motion: one run with the setting on.
3. Sufficient Contrast: compute the remaining pairs (secondary text on cards, block colours, kind colours); add a higher-contrast
   variant if one fails.
4. Differentiate Without Color Alone: shapes or words for the four colour-only cues.
5. Larger Text: the Weather table and legend, the Timetable page's header and a vertical layout for Due soon. The largest
   piece of work.
6. VoiceOver and Voice Control: a full pass, with the app's main tasks written down (see the plan in `docs/store-direction.md`).

## Screenshots (guideline 2.3.9)

Every screenshot in the repository and every one made for the store is taken from `tools/demo_data.py`, which writes invented
courses, deadlines and notes ("MATH 101", "Dr. Example"). The author's own timetable (`Local/`, not committed) and grades are
never loaded for a screenshot. A 13-inch iPad set is needed for the store and is made with `tools/capture_screens.sh` on the
iPad Pro 13-inch simulator.
