# Kitbag on iPad: design note

Status: **proposal, nothing is implemented.** Written on 2026-10-31 against Kitbag 0.5.2 (`395df68`). It says, screen by
screen, what the iPad layout is and why, what stays as it is on the iPhone, and what could go wrong. Implementation starts
after it is approved.

"Read" below means read in the code at this commit. "To check" means I expect it but have not seen it run; those items
are in the verification plan (section 12).

## 1. Goal

Kitbag becomes a universal app: one `.ipa` for iPhone and iPad, with layouts made for the iPad's size, not the iPhone's
screen stretched. It works in Split View, Slide Over, Stage Manager and in a resizable window on an Apple silicon Mac
("Designed for iPad", run from Xcode), in every orientation, down to a narrow width where it looks like the iPhone.

**The iPhone does not change.** Every iPad layout is chosen by the size of the window, not by the device, so a window
that is narrow (an iPhone, or an iPad in Split View at one third) gets exactly today's screens. This is checked, not
assumed (section 12).

Not in scope: new tools, new data, a Mac-native (AppKit or Catalyst) app, a Mac download (the releases are unsigned
`.ipa` files; there is no supported way to install one on a Mac), and the guests' own layouts (section 5).

## 2. Decisions in one table

| Topic | Decision |
|---|---|
| Which layout | By window width (`horizontalSizeClass`), never by `userInterfaceIdiom`. Compact width = today's app untouched. |
| Home on a regular-width window | A sidebar (Today first, then the tools) and a detail pane, in a `NavigationSplitView`. The tile grid and the full-screen-cover-per-tool launcher stay for compact width. |
| Today | Two columns (three for Bento on a very wide window), the sections placed in the chosen order into the shorter column. The five styles and the date header stay. |
| Inside a tool | Where a list leads to a detail (Notes, Calendar, Timetable's courses) the two sit side by side when the detail pane is at least 640 pt wide; below that, the iPhone way (push). |
| Guests (Routeline, Mantissa) | Still opened full screen over everything. On a regular-width window both get the slim top bar for the house button, so it never covers the guest's own iPad toolbar. |
| Windows | One window. `UIApplicationSupportsMultipleScenes` stays off (section 8). |
| Orientation | iPad: all four (required for multitasking). iPhone: portrait only, as now. |
| Input | Keyboard shortcuts through SwiftUI `commands` (they show in the iPad shortcut overlay and the Mac menu bar), pointer hover and context menus, no new drag and drop. |
| Widgets | Add the extra-large size on the iPad for the timetable and the deadlines. |
| Version | 0.6.0, released after Routeline and Mantissa have shipped iPad-ready tags and Kitbag pins them. |

## 3. The shell

### What is there now (read)

- `KitbagApp` shows `HomeView` in a `WindowGroup`. `HomeView` is a scrolling column: the pinned date, `TodayView`,
  `ToolsView` (icons, small icons, tiles or a list, by style) and `SigningFooter`.
- A tool opens in a `fullScreenCover(item: $route)`, wrapped in `ModuleScreen` with the house button. Every Kitbag tool
  has its own `NavigationStack` (`TimetableView`, `CalendarView`, `NotesView`, `WeatherView`, `GPAView`,
  `SettingsView`).
- `ModuleRoute` carries a module, a day (calendar) or a note id (notes); the widgets, the date header and the pinned
  notes open tools through `route`, and `onOpenURL` handles `kitbag://<module>` and backup files.
- The device is portrait only (`UISupportedInterfaceOrientations`, project.yml), `TARGETED_DEVICE_FAMILY` is `1`.

### The iPad shell

A small root view chooses by size class:

- `.compact` → `HomeView`, unchanged.
- `.regular` → `PadShell`: `NavigationSplitView` with a sidebar and a detail.

**Sidebar.** "Today", then `LayoutStore.visibleTools` in the order the person chose (Settings stays where the layout puts
it, as now). The sidebar uses the theme's palette and the tool icons (`ToolIconView`, the same as the tiles), with
`SigningFooter` at the bottom. The tools layout setting (icons, tiles, list…) only describes the compact home screen;
on a regular window the sidebar replaces it, and the order and the hidden tools from Settings > Home screen apply to
both.

**Detail.** The selected tool's own view (`TimetableView()`, `NotesView(initialNoteID:)`, …) is placed in the detail
pane. Each already brings its own `NavigationStack`, title and toolbar, so most of the per-tool work is inside the tool.

**Guests in the sidebar.** Selecting Routeline or Mantissa does not put them in the detail pane; it presents the same
full-screen cover as now, and the detail keeps showing the tool that was selected before. Closing the guest returns to
it. The row carries a small "opens full screen" glyph so this is not a surprise.

**State and navigation.** The shell owns one observable `Shell` object: the selected sidebar item, the guest on screen,
and the `ModuleRoute` handed to a tool (a day for the calendar, a note for the notes). Both roots read it, so:

- a widget link, the date header or a pinned note selects the tool in the sidebar (regular) or presents the cover
  (compact), through the same `open(route)`;
- when the window narrows from regular to compact, the selected tool is presented as the full-screen cover, so the
  person stays in the same tool; Today simply becomes the home screen. When it widens again the sidebar selection comes
  back. Anything open inside a tool at that moment (a sheet, a pushed editor) is rebuilt from the root of that tool:
  SwiftUI cannot carry a view across a change of structure. Notes are saved when an editor disappears
  (`NoteEditor.onDisappear` → `store.finish`), so no text is lost; unsaved sheet fields are. This is the largest
  behavioural cost of the design (risk R1).
- The compact shell and the regular shell never exist at the same time.

**Sidebar visibility.** `.automatic`: the system's own rule (shown in landscape, behind the toggle in portrait), and the
person's toggle is respected.

### Width, not idiom, inside the detail

The detail pane is narrower than the window by the sidebar's width, so a tool cannot use the window's size class to
decide between one and two panes. The detail root measures its own width (a `GeometryReader` writing a `DetailWidth`
environment value; `onGeometryChange` only if it is available at the deployment target, iOS 17: to check) and tools read three buckets:

| Bucket | Detail width | Meaning |
|---|---|---|
| narrow | under 640 pt | the iPhone layout of the tool |
| medium | 640 to under 1000 pt | two panes where a tool has them, two Today columns |
| wide | 1000 pt and more | the same with more room: wider detail, three Bento columns |

The bucket function and the column assignment for Today are pure and live in `KitbagCore`, with tests (the app has no test
target; logic that can sit in the package is tested there).

## 4. The tools, one by one

### Today
*Now:* four layouts by style (`TodayStack`, `TodayBento`, `TodayEditorial`, `TodayCompact`) in one column, sections in the
order and visibility chosen in Settings (`LayoutStore.visibleSections`), and a date header pinned above them.

*iPad:* the same model (`TodayModel`) drawn in two columns. A small custom `Layout` places each visible section, in the
chosen order, into whichever column is currently shorter, using the real measured heights, so reading order stays
"left, right, left…" and no heights are guessed. The content is centred and capped at about 1100 pt; the date header keeps
its place and opens the calendar. Per style:

- Classic and Glass: two columns of cards.
- Bento: it is already a two-column grid of tiles; it becomes three on a wide detail, and the pinned notes grid grows with it.
- Editorial: a page with a thin vertical rule between two columns, and a narrower measure; a single serif column
  stretched across 1000 pt reads badly.
- Compact: two columns of the dense rows.

At accessibility text sizes (`dynamicTypeSize` from `.accessibility1`) it falls back to one column.

*Stays:* the data, the cards, taps (they open tools through `open(route)`), the empty-part rule (a part with nothing is
left out).

### Timetable
*Now:* a scrolling column: the term header, the week as an A4-shaped page sized to the screen width (`pageCard`,
`width × 1.4142`), the course cards below; a tap on a class opens the course in a sheet; a tap elsewhere on the page
opens it large (`TimetablePageViewer`, zoomable); a menu exports a PDF.

*iPad:*

- The page keeps being drawn by `TimetablePage` in its `.screen` style, which already takes any `size` and derives the row
  height from it (read: `Layout.rowHeight`). In a portrait window the page stays portrait, A4-shaped, capped at a comfortable
  width so it fits without scrolling. In a landscape or wide detail it is drawn with a landscape ratio, filling the width,
  so the whole week is visible at once.
- The courses go to a column beside the page (medium and wide), as cards in a scrolling list; below it on narrow.
- A course opens in a trailing **inspector** (`.inspector`, iOS 17) instead of a sheet when the window is regular; on
  compact it stays the sheet it is now. The editor stays a sheet (a form sheet on the iPad).
- The A4 paper style, the PDF export and the large viewer are unchanged.

*Risk:* the landscape page ratio changes the rows' proportions; the label rules in `TimetablePage` (what fits in a block)
need a look at the extremes (R6).

### Calendar
*Now:* a segmented switch (Month, Upcoming), then the month grid (a 32 pt circle marks each day) and the selected day's
agenda below it; an add button at the bottom right; sheets for editing, subscriptions and import preview.

*iPad (medium and wide):* month on the left, the selected day's agenda on the right, side by side. In the wide bucket the
day cells are large enough to show the first deadline titles inside the cell (a cell wider than about 110 pt), which a
phone cannot do. Upcoming is a list in a centred measure of about 720 pt, or two columns when wide. The switch, the
transfer menu and the add button stay.

*Stays:* the data, `MonthGrid` (already in `KitbagCore`), the editors.

### Notes
*Now:* a `List` with search, pinned first; a tap pushes `NoteEditor` onto the stack (`path: [UUID]`); the new-note
button floats at the bottom right; the editor's actions are in a bottom toolbar; the Markdown tool bar is the text view's
`inputAccessoryView`.

*iPad (medium and wide):* list on the left (about 320 to 360 pt), the editor on the right; when nothing is selected the
right side shows "Select a note" (`ContentUnavailableView`). The selection replaces `path`; `initialNoteID` and a new
note select instead of push. The editor view is given `.id(noteID)` so its text state is rebuilt per note, and the
previous editor's `onDisappear` saves it.

- The bottom toolbar of the editor becomes trailing items in the navigation bar on a regular window (to check how
  `.bottomBar` behaves on the iPad; the iPhone keeps it).
- The editor's text column is capped at a readable width (about 720 pt) and centred in a wide pane.
- With a hardware keyboard the tool bar above the keyboard may not appear (to check). Either way the same actions get
  key commands (section 7) and the text view's `inputAssistantItem` groups.

*Stays:* the store, the Markdown model, attachments.

### GPA
*Now:* one scrolling column of cards: overall, one per term, "what if", target.

*iPad:* two columns. Left: the overall card and the term cards. Right: the two calculators (what if, target), which are
what a person uses next to the numbers. Each column scrolls with the page (one scroll view, two top-aligned stacks), not
separately. Sheets (course editor, scales, import) remain form sheets.

### Weather
*Now:* built to be read on one screen: now, the strip of days, the chart (104 pt), the hourly table (46 pt columns that
scroll sideways), the day's totals.

*iPad:* the same parts with the room used instead of scrolled:

- Row 1: now and the place on the left, the day's totals on the right.
- Row 2: the day strip across the full width, with larger cells.
- Row 3: the chart, taller (about 180 pt), and under it the hourly table. Its column width is a constant now
  (`HourlyTable.columnWidth`, 46 pt, read); when 24 columns fit (about 1170 pt with the row names) they widen to fill the
  width and nothing scrolls sideways; narrower, it scrolls as now.
- The metric detail opens as a popover anchored to the measure tapped on a regular window; the chart reads out the hour
  under the pointer on hover as well as under a finger.

### Settings
It is a grouped `List`. On a regular width the system already insets a grouped list to a readable width, so the plan is to
change nothing in the layout, check the theme and style pickers (92 pt tiles in a grid; the app-icon grid is adaptive)
and the sub-screens, and make the wording device-neutral: "Connect your iPhone to your Mac…" (the signing footer and the
reminder text), "Scheduled on this iPhone", "Kitbag can remind you…on this iPhone", "On another iPhone…" (backup text).
Each becomes "iPhone or iPad" by device, or "this device". The strings are in `Settings.xcstrings` with Japanese; both
languages change together.

### Sheets, dialogs and popovers (all tools)
- `.sheet` is a centred form or page sheet on the iPad; `presentationDetents` are ignored there. Fine.
- `confirmationDialog` (9 uses) is a popover anchored to the view it is attached to. Several are attached to a whole
  screen, so the arrow would point at the middle. On a regular window each is attached to the button that opens it.
- `ShareSheet.present` presents `UIActivityViewController` with `sourceView = top.view` and no `sourceRect` (read). That
  does not crash on the iPad, but the popover has no good anchor; it gets a `sourceRect` at the centre and no arrow, or the
  tapped button's frame. It also picks the first foreground-active scene, which is right while there is one window.
- `fileImporter`, `fileExporter`, `PhotosPicker`, `ShareLink`: system UI, adapt by themselves (to check).

## 5. The guests (Routeline and Mantissa)

Each guest is a separate app built unchanged from a pinned tag (`docs/guests.md`). Its iPad layout is its own work, in its
own repository; Kitbag's part is the frame around it.

**What Kitbag does on a regular window:**
- Opens a guest full screen over the whole window (the cover), as on the iPhone. A guest with its own sidebar or columns
  needs the whole window; putting it in Kitbag's detail pane would nest two split views.
- Gives both guests the **slim top bar** with the house button (`HomeButtonPlacement.topBar`, which Mantissa already uses).
  The floating corner button (`.corner`) sits at the top right over the guest's content; on the iPad a guest's navigation
  bar has its controls there, and the button would cover them. A bar of its own, taking 48 pt, covers nothing. On a
  compact window each guest keeps the placement it has now (Routeline corner, Mantissa bar), so the iPhone does not change.
  The bar can show the guest's name on the left; it is Kitbag's chrome, not the guest's.
- Leaves every size decision to the guest: Split View, rotation and Stage Manager resize the cover, and the guest's own
  size classes switch it between its iPad and iPhone layouts.

**What the guests must do (their repositories):** be universal, use their own size classes and not the idiom, work at one
third width, not assume a status bar or a corner button, and keep unchanged what Kitbag reads: `@main` launch work
(the two guests' runtime classes mirror it), Info.plist keys (iPad orientation keys are added to Kitbag's
`project.yml`, the table in `docs/guests.md`), resource names.

**Order.** Kitbag pins a guest tag only after that tag is iPad-ready, so Kitbag's release is last. Kitbag's own screens can
be built first against the current guests, which run on the iPad as iPhone layouts inside the cover; the pinned versions
change in one commit later (`tools/guests.txt`, then the steps in `docs/guests.md`).

**Cross-cutting guest effects.** `GuestVersionShim.show(_:)` holds one guest at a time, process-wide; that is correct only
with one window (section 8). The guest's `UNUserNotificationCenter` delegate and background task registration are
unchanged.

## 6. Widgets

Two widgets: the timetable (`systemSmall`, `Medium`, `Large`, `accessoryRectangular`, `accessoryInline`) and the deadlines
(`Small`, `Medium`, `Large`, `accessoryRectangular`), read in `Widgets/`. The widget extension is `TARGETED_DEVICE_FAMILY 1` now and
becomes `1,2`.

- Add `systemExtraLarge`, which exists on the iPad only (an iPhone ignores it): the timetable shows the whole week as the
  board (the large view drawn at the larger size), the deadlines show two columns. These are the iPad's natural widget sizes.
- Small, medium and large already exist and appear on the iPad home screen and in Today View; their sizes are larger on the
  iPad, so the layouts must not rely on fixed sizes (the timetable widget uses `GeometryReader` in one place and relative
  frames elsewhere; to check at the iPad sizes).
- The Lock Screen families are iPhone-and-iPad on recent systems (to check on the iPad simulator).
- The App Group and the shared files do not depend on the device (`AppGroup`, `WidgetBridge`).

## 7. Input

**Hardware keyboard.** Commands are declared with `commands` on the scene, so the iPad shows them when ⌘ is held and the
Mac shows them in the menu bar. Each tool publishes its actions through a focused value, so one shortcut means the
current tool's action:

| Shortcut | Action |
|---|---|
| ⌘1…⌘9 | Select Today and the tools in sidebar order |
| ⌘N | New note, deadline or course, whichever the current tool adds |
| ⌘F | Search notes |
| ⌘, | Settings |
| ⌘T | Calendar: go to today |
| ⌘[ and ⌘] | Previous and next month (calendar), previous and next term (timetable) |
| ⌘R | Reload the weather |
| ⌘W | Close the guest on screen (the house button's job) |
| ⌘B, ⌘I | Notes editor: bold, italic; and the other tool bar actions get a menu entry without a shortcut where a standard one does not exist |

Shortcuts that collide with a system or text-editing one are not used. Arrow keys and Return in lists come from the system.

**Pointer.** The iPad pointer and the Mac mouse: `hoverEffect` on the sidebar rows' icons, the small controls (house
button, the 32 pt day circles, the add buttons), and tiles on the compact home screen when seen on a small iPad window;
context menus for the things that are swipe-only today (a note row: pin, delete; a deadline row: done, edit, delete); the weather chart reads out
the hour under the pointer. Right-click on the Mac reaches the same menus.

**Drag and drop.** Only where something already drags: the tool and Today-part reordering in Settings (`onMove`), which
the iPad's pointer and the Mac already handle in a `List`. Nothing new.

## 8. Multitasking, windows, orientation

- **Split View, Slide Over, Stage Manager:** supported by being universal, having all four iPad orientations, and not
  setting `UIRequiresFullScreen`. Every layout above is a function of the measured width, so a drag of the divider
  re-lays out live. `UILaunchScreen` is already set (required for multitasking).
- **One window.** `UIApplicationSupportsMultipleScenes` stays off. The stores (`TimetableStore`, `NoteStore`,
  `DeadlineStore`) are created once and write files; `GuestRuntimes` registers background tasks once at launch;
  `GuestVersionShim` keeps the current guest in one global; `ShareSheet` and `SystemAppearance` use the first or active
  scene. A second window would put two writers on the same files and two guests on one global. The cost: no "open in a new
  window" on the iPad. Revisit only with a real need.
- **Orientation.** `UISupportedInterfaceOrientations~ipad`: portrait, upside-down, landscape left, landscape right. The
  iPhone key stays portrait only.
- **Safe areas and the corner.** Windowed apps on recent iPadOS have window controls at the top left; the sidebar and the nav
  bar respect the safe area as the system gives it (to check in Stage Manager).

## 9. Mac, "Designed for iPad"

Run from Xcode with the "My Mac (Designed for iPad)" destination (it is listed on this Mac). It is a test target, not a
release: the unsigned `.ipa` cannot be installed on a Mac.

**Things to check, and what I expect to find missing or different:**

- **`GuestShims`.** Both are Objective-C runtime exchanges: `UNUserNotificationCenter.add` (Routeline's icon) and
  `Bundle.infoDictionary` (the guest's version). The second ran for *every* bundle in the process and returned a Swift
  dictionary, which crashed the app when the keyboard came up on an iPhone (fixed in 0.5.2). A Mac loads many more bundles
  (text input, panels, accessibility), so this is where a regression would show: type in every text field, open the file
  pickers and the share menu, with VoiceOver on, in both guests (R4). The notification exchange is expected to keep working
  but a notification attachment may be drawn differently.
- **Signing footer.** `SigningStatus` reads `embedded.mobileprovision`; a Mac run may have none or a different one, in which
  case the footer is not shown (it already hides itself without a profile). The sentence "connect your iPhone to your Mac"
  is wrong there and on the iPad; see Settings above.
- **App Group, keychain group.** The widgets and the subscription URLs depend on them; to check that they work for a
  Designed-for-iPad run, and what happens to the widgets on the Mac (probably nothing to show).
- **Location.** Weather "follow my location" and Routeline use `CLLocationManager`; the Mac answers from Wi-Fi, with its own
  permission prompt. To check the prompt text and the denied path.
- **Alternate app icons.** `supportsAlternateIcons` is guarded in `SettingsView.swift` (read); on the Mac it is probably false,
  so the section should be hidden, not show an error. To check.
- **Backup folder.** A folder in iCloud Drive chosen with `fileImporter(.folder)` and a stored bookmark. To check that the
  bookmark resolves on the Mac, and that the daily backup runs while the app is open (a Mac app is not woken in the
  background like an iPhone app).
- **Background work.** `UIBackgroundModes: fetch` and Routeline's `BGTaskScheduler` watch are iPhone mechanisms. Missing on
  the Mac; write down what Routeline's route watching then does (Routeline's statement).
- **Haptics, motion sensors, camera.** Kitbag's own code uses none (searched: no haptic, motion or camera API). Photos come
  from `PhotosPicker`. The guests are checked in their own repositories; what the Mac lacks is written in the
  release notes only for what was seen.
- **Window.** A resizable window with a minimum size; the layouts follow its width. The menu bar shows the commands of
  section 7; check the standard menus (Window, Edit) are sensible. Pinch on a trackpad on the timetable's zoom view
  (`ZoomableScrollView`, `UIPinchGestureRecognizer`).
- **Pointer, keyboard, text.** Tab focus order, Return in forms, Escape closing a sheet, the right-click menus.

## 10. Text size and accessibility

- Every multi-column arrangement collapses to one column from the first accessibility text size.
- The sidebar rows scale with text size and keep 44 pt hit areas; icons have the tool's name as their label.
- Hover and keyboard additions never replace the touch path.
- The existing `accessibilityLabel`s stay; new controls get labels in both languages.
- VoiceOver order: sidebar, then detail; in two-pane tools, list then detail.
- Colour: the five themes in light and dark must keep contrast in the sidebar and in the inspector (these are new surfaces).

## 11. Project changes (checklist)

- `project.yml`: `TARGETED_DEVICE_FAMILY: "1,2"` for the Kitbag app and the widget extension (the guest frameworks have no
  explicit setting; check that they build for the iPad); `UISupportedInterfaceOrientations~ipad` with four values; no
  `UIRequiresFullScreen`; no `UIApplicationSupportsMultipleScenes`. Bump to 0.6.0 at release.
- App icon: one 1024 px universal image per set (read: `AppIcon` and the four alternates are `universal`). To check that the
  build produces the iPad entries for the alternates.
- Strings: every new string in `*.xcstrings` with Japanese (the sidebar, "Select a note", "Opens full screen", the
  commands' names).
- `AGENTS.md` and `README.md`: iPad in the description, the install section (the update script, below), screenshots from the
  iPad Pro 13-inch simulator after the layouts are final.
- `tools/refresh_device.sh` finds "the one paired iPhone"; with an iPad paired it must pick by name or family
  (`KITBAG_DEVICE`), and say so. A small follow-up, not part of the layouts.

## 12. Verification plan

**iPhone regression (before any change).** From tag `v0.5.2`, on a dedicated iPhone simulator (not the shared one), with
the demo data used for the README screenshots, 9:41 status bar, light appearance unless noted: Today in each of the five styles, the home
screen's tools in each layout, Timetable (page and course), GPA, Calendar (month and upcoming), Notes (list and editor),
Weather, Settings, and Compact in dark. Those PNGs are the baseline. After every commit that touches app code, the same
run is compared pixel by pixel (`magick compare -metric AE`); a difference needs an explanation. This is the evidence for
"the iPhone does not change".

**iPad.** Dedicated simulators, created for the run and deleted after (the iPad device types exist on this Mac): *iPad Pro
13-inch* and *iPad mini*. Portrait and landscape; Split View at one third, one half and two thirds; Slide Over; larger
text sizes (`simctl ui … content_size`); light and dark; the five styles. Each tool is checked at each of those. Split View
is driven with touch gestures in the simulator; if a step cannot be automated it is done by hand and said so. The size
class and the width the system gives at each split are recorded in this note, because the breakpoints depend on them.
A simulator that other work uses is not touched.

**Mac.** "My Mac (Designed for iPad)": resize the window from narrow to wide, check the menu bar commands, keyboard,
pointer, location, notifications, the share menu, and everything in section 9. Write down what is missing.

**Honesty rule.** No real iPad has been used so far (whether one is available is still to be asked). Until one is, the
words in the notes are "iPad simulator and Mac", never "iPad". Hardware keyboard behaviour is checked with the simulator's
"Connect Hardware Keyboard", which is not the same as a Smart Keyboard.

**Release checks** as for every release of the apps in this organization: analyzer, AddressSanitizer
and UndefinedBehaviorSanitizer, ThreadSanitizer on the package tests, leaks and memory of the running app on the iPad
simulator (a split view and a masonry layout are new allocations), the payload checks, and a second review
before any push. Not run stays "not run".

## 13. Risks

| # | Risk | Why | Mitigation |
|---|---|---|---|
| R1 | State lost when the window changes between regular and compact | The two roots are different view trees; a tool is rebuilt | One `Shell` state outside both; notes flush on disappear; sheets are not carried (said in the notes); test: resize while a note, a deadline and a course are being edited |
| R2 | The split view's navigation bar vs each tool's own `NavigationStack` | The sidebar toggle takes the leading position where Timetable, Calendar, GPA and Weather put their menus | Move those items to the trailing side on a regular window; if the five themes still fight the system chrome, fall back to a plain two-column container of our own |
| R3 | Sidebar and inspector are new surfaces for five themes | The themes colour backgrounds, cards and headings by hand (`themedScreen`, `themedCard`) | Review every theme in light and dark on both iPads; the palette already exists in the environment |
| R4 | `GuestShims` on the Mac | `Bundle.infoDictionary` is read for every bundle; the first version crashed | The 0.5.2 type fix and its tests; a Mac run through every text field and picker; if anything misbehaves, disable the version shim on the Mac and show the guest the host's version |
| R5 | Guest readiness gates the release | Kitbag pins tags; the guests' iPad work is in other repositories | Build Kitbag's screens first; pin last; Kitbag ships after both guests |
| R6 | The timetable page at other ratios | Block labels are chosen by the block's size | Draw it at the extreme ratios of both iPads and in Split View; keep the A4 style for paper |
| R7 | The masonry layout | A custom `Layout` with live heights inside a `TimelineView` that redraws every minute | The layout is pure given sizes; a test for the assignment; check no jitter at the minute tick |
| R8 | Dynamic Type at large sizes in two panes | Two columns get narrow | One column from the first accessibility size; checked at the largest |
| R9 | Hardware keyboard and the Markdown tool bar | The `inputAccessoryView` may not show | Key commands and the assistant item groups as the fallback |
| R10 | Size of the change | Every screen changes | The order in section 14, one commit per step, the iPhone baseline after each |
| R11 | Widgets at the iPad sizes | Constants in the layouts | Check each family on the iPad simulator; extra large is additive |
| R12 | No real iPad | Untested hardware: Smart Keyboard, Apple Pencil (not used), Stage Manager on a real display | Said in the notes |

## 14. Order of work

Each step is its own commit, with the iPhone baseline compared; nothing is pushed before a second review.

0. Baseline: the iPhone screenshots of `v0.5.2` and the script that compares them (a tool in `tools/`, no app code).
1. Project: universal, orientations, device-neutral wording. iPhone identical.
2. The shell: `Shell`, the root chooser, `PadShell`, the sidebar, the detail, the guest cover and the top bar.
3. Today.
4. Notes (the clearest list-and-detail, and the one where a bug was just found).
5. Calendar.
6. Timetable.
7. GPA.
8. Weather.
9. Settings (check, wording).
10. Input: commands, context menus, hover.
11. Widgets: extra large.
12. The Mac pass and its fixes.
13. Pin the iPad-ready guests, README and screenshots, version 0.6.0, release notes, verification log.

## 15. Open questions

Each has a recommendation; the first four change the design if they are answered otherwise.

1. **Today as the first row of the sidebar** (recommended), or a fixed Today column beside the selected tool? The column
   keeps Today always visible but takes width from every tool.
2. **Keep the tool open when the window shrinks to compact** (recommended; the sheets inside are lost), or return to the home screen?
3. **One window** (recommended) or multiple windows with the stores made safe for it?
4. **Extra-large widgets** for the timetable and the deadlines (recommended).
5. Is there a real iPad to test on? Until then the notes say "iPad simulator and Mac".
