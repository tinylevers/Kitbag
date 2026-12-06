# Kitbag toward the App Store: design (2026-11-21)

Status: **approved on 2026-11-21 (the five decisions below, all as recommended).** Steps 0, 1, 2a and 4 are being built; 2b and 3
wait for the paid membership. Each step's result is under `Results` at the end. The direction (three changes and four
limits) comes from the Mac app master thread; this note turns it into steps that can be decided one at a time. Facts about this repository were read from the source on 2026-11-21 and carry a file name. Facts
about Apple's services that were not read from Apple's own pages are marked **unverified** and have a check attached.

## The direction

1. Stop embedding Routeline and Mantissa. They stay separate apps, promoted from Settings > About.
2. Weather: Apple WeatherKit instead of Open-Meteo, a chosen place instead of the device location.
3. Sync between the author's iPhone and iPad with CloudKit (private database).
4. Limits: no subscriptions, no ads. Mantissa and Routeline are submitted first and are not delayed by this; Kitbag is third.

What Kitbag is afterwards: one student toolkit (timetable, calendar and deadlines, notes, GPA, weather, Today, widgets), one
bundle, no guests, no account, optional iCloud sync. That is also the answer to guideline 4.2 (a coherent app, not a bundle
of other apps).

## What exists today (checked)

| Fact | Where |
|---|---|
| The guests are 334 files, 34 MB: Routeline 30 MB (a Madison map, bus feed archive, MapLibre), Mantissa 2.9 MB | `Guests/` |
| Three more bundle products come from them: two frameworks (`dev.kosuke.kitbag.headwayguest`, `.mantissaguest`) and the MapLibre package | `project.yml` |
| Guest code in the app: `App/Guests/*` (3 files), `App/Support/GuestShims.swift` (swaps `Bundle.infoDictionary`, the cause of the 0.5.2 note-editing crash), notification branding for Routeline's reminders, the Routeline section of Data use, licence rows, two tiles, its entry in the reminder choices, `Sources/KitbagCore/GuestNotifications.swift` + `GuestVersionRule.swift` and their tests, `docs/guests.md`, `tools/{fetch,sync}_guests.sh`, `guest_versions.py`, `merge_guest_strings.py` | `git grep -lE "Guest\|<the two app names>"` |
| Location is asked for in two places: Routeline's rider position and Kitbag's own "weather where you are" (`LocationProvider`) | `Info.plist`, `App/Weather/WeatherStore.swift` |
| `UIBackgroundModes: fetch` and `BGTaskSchedulerPermittedIdentifiers: dev.kosuke.headway.watch` exist only for Routeline (the identifier carries its previous name) | `Info.plist` |
| Weather comes from `api.open-meteo.com` (7 past days, 10 forecast days; current, hourly with 15 fields, daily with 17), places from `geocoding-api.open-meteo.com`; credit "Open-Meteo.com, CC BY 4.0" | `Sources/KitbagCore/Weather.swift`, `WeatherView.swift:316` |
| Weather is shown on the Weather screen and on Today (Bento, Editorial, Compact, parts); the widgets show no weather | `App/Today/*`, `Widgets/` |
| All data is local JSON in Application Support: `timetables.json` (timetables, courses, meetings, grades), `deadlines.json`, `notes.json` + `Attachments/<note>/`; settings in UserDefaults (`kitbag.*`, `weather.*`); calendar feed addresses in the keychain | `App/Support/AppFiles.swift`, `BackupManager.swift`, `Keychain.swift` |
| Items have a UUID `id`. `Note` has `modifiedAt`; `Deadline` and `Course` have none | `Sources/KitbagCore/{Note,Deadline,Course}.swift` |
| The privacy manifest declares only UserDefaults (CA92.1). Kitbag's own code also reads file dates (`ShareSheet.swift:44,47`) and file sizes | `App/Resources/PrivacyInfo.xcprivacy` |
| `ITSAppUsesNonExemptEncryption` is not set | `App/Info.plist` |
| The iCloud capability is not used. `BackupFolder` exists because "a free Apple ID cannot use" it: a backup file in a folder the person picks | `App/Backup/BackupFolder.swift:6` |
| Minimum iOS 17.0 (CKSyncEngine, WeatherKit and `MKLocalSearch` all exist there) | `project.yml` |

## The one dependency that shapes the order: the paid membership

WeatherKit and CloudKit are capabilities of an App ID, and Apple includes WeatherKit with the Apple Developer Program
membership ([Apple](https://developer.apple.com/weatherkit/get-started/)); the repository already records that a free
Apple ID cannot use iCloud. So steps 2b and 3 below cannot be run on a device (and probably not in the Simulator either,
**unverified**) until the membership exists. Steps 1, 2a and 4 need nothing. Enrolment is the author's act and is already
needed for the first two submissions, so this is a scheduling fact, not a new cost.

A consequence worth deciding later: a development profile of a paid team should last a year, not seven days (to be
confirmed on the first build signed by the paid team), and then the hourly renewal agent (`tools/refresh_device.sh`) would
only be needed for builds signed with a free Apple ID.

## Step 1: remove the guests

**Delete:** everything in the "Guest code" row above, the `Guests/` folder, the two framework targets, the MapLibre package,
the guest resource lines in `project.yml`, `UIBackgroundModes: fetch`, Routeline's task identifier,
`NSLocationWhenInUseUsageDescription` (not in step 1: the weather still uses it until step 2a, so in step 1 only its text
changes, to the weather alone),
the two home tiles, the Routeline part of Data use, the Routeline/Mantissa/MapLibre/OSM/Noto licence rows and
`THIRD_PARTY.md` entries, and the Routeline and Mantissa paragraphs of `PRIVACY.md`.

**Simplifies:** the `Bundle.infoDictionary` swap and the notification-icon branding go away, so does the class of bug behind the
note-editing crash fixed in 0.5.2 and the `RootView` name clash that broke Routeline on the Mac. `ModuleID` loses `isKitbagTool`
and `guestName`; the full-screen cover with a house button stays only if a Kitbag tool still needs it (none does today).

**Keep:** the widgets, the App Group, the backup file format (`BackupManager` already leaves guests out).

**Promote from About (changed by the author's decision of 2026-11-22):** not a section in Settings > About but a fixed row
under the tools (on Today in a narrow window, a section of the sidebar in a wide one), with the real icon and name of Routeline and
Mantissa, separate from the tools and with nothing a person can add. A tap opens the app if it is installed, else its App Store
page; whether it is installed is asked of iOS on the device (`canOpenURL`, `LSApplicationQueriesSchemes` holds only
`dev.kosuke.routeline` and `dev.kosuke.mantissa`), and nothing is sent. A row exists only once its app is live (the identifier is a
constant that is `nil` until then), so nothing points at a page that does not exist. No tile among the tools, no embedded
content, no use of their data (App Review 2.5.8 and 5.1.2). The listing and the review notes name the two apps and do not call the row a list of other apps (the master thread corrected the wording the same day; the row has no heading).

**Data of the guests:** Routeline, under its previous name, wrote its own files into Kitbag's storage. Proposal: no migration (Routeline is a different
app with a different bundle identifier and cannot read them) and one line in the release notes. The files are listed before
the code is deleted, so that the first launch of the new version can remove them and not leave 30 MB of dead cache behind.

**Result:** about 34 MB of resources, three bundle products and one permission less; the app is the one thing it claims to be.

## Step 2: weather

### 2a. A chosen place, no location permission (no membership needed)

Replace Open-Meteo's place search with MapKit's `MKLocalSearch` (Apple's own, no key, no permission) in `PlacePicker`.
Delete `LocationProvider`, `weather.followsLocation`, "Use my location" and the location purpose string. A phone that
followed its location keeps the last place it found (it is already stored in `weather.place`). The privacy answer becomes
"Kitbag never asks for your location".

**Cost, stated plainly:** the weather no longer follows a student who travels. They pick another place (two taps). For a
timetable app whose weather is the campus, this is the right trade; if it proves wrong it can come back as an opt-in.

### 2b. WeatherKit instead of Open-Meteo (needs the membership)

- **Keep `Forecast` as Kitbag's own model.** The screens do not change. A `WeatherKitProvider` in the app target maps
  `WeatherKit` types to `Forecast`; the rules (condition to `WeatherKind`, units) are pure functions over a small neutral
  input struct in `KitbagCore`, so they are tested with `swift test` on the Mac like the rest.
- **Cache:** `weather-v3.json` becomes `weather-v4.json` (it is derived data; the old file is just ignored).
- **Field parity is the risk.** Kitbag shows more than a basic forecast: dew point, visibility, cloud cover, UV, gusts,
  apparent temperature, daylight and sunshine duration, snowfall, precipitation hours, and the past seven days. The names
  above come from our model; whether WeatherKit has a source for each is **unverified**, and the past days are the likeliest
  gap (forum reports describe historical requests limited to a contiguous ten-day window; the statistics endpoints are
  separate). **Spike first, before any mapping code:** a throwaway view that prints each field Kitbag uses for one real place,
  7 past days and 10 forecast days, on a device after enrolment. Pass: every used field has a source, or the screen is
  changed on purpose (a field is dropped from the UI, not faked).
- **Attribution (required):** the Apple Weather mark and the link to the legal page (`WeatherService.shared.attribution`:
  the combined mark URLs and `legalPageURL`) on every screen that shows the data: the Weather screen footer (replacing the
  Open-Meteo credit) and the weather on every Today style that shows it. The exact placement rules are read from Apple's attribution
  page when the code is written (the secondary sources found so far agree on "mark plus link on each screen", not on size).
- **Quota and the realistic worst case:** 500,000 calls a month per membership, calls beyond need a subscription that the
  Account Holder sets up, unused calls do not roll over ([Apple](https://developer.apple.com/weatherkit/)). With a 15-minute
  freshness rule and manual refresh, one heavy user is a few hundred calls a month, so the cap is reached at roughly a thousand
  daily heavy users, which is not this app's scale. The worst case is that the weather stops for the rest of a month, never a
  bill. So the failure path is designed, not hoped away: the last forecast stays on screen with "Weather is unavailable right
  now" and its age.
- **Data use screen:** the update rhythm choices (Wi-Fi, mobile) still apply. Bytes cannot be metered for WeatherKit as they
  are for `URLSession` requests (the framework makes the request), so weather leaves the byte counter; calendars stay in it.
- **Privacy text:** the coordinates of the chosen place go to Apple's weather service through the system framework; the
  author receives nothing. `PRIVACY.md` says so; the App Privacy answer is confirmed against Apple's label guidance when
  the label is filled in (**unverified**; expected "no data collected").
- **Remove:** the `OpenMeteo` enum and its tests, the Open-Meteo/CC BY rows in licences, `THIRD_PARTY.md` and `PRIVACY.md`.
  This also ends the question whether Open-Meteo's free non-commercial service may sit behind an App Store app.
- **Capability:** `com.apple.developer.weatherkit` on the App ID and in `Kitbag.entitlements`.

## Step 3: CloudKit sync

### Principles

- **Local first.** The JSON files stay the source of truth and the app works exactly as now with no iCloud, offline, or with
  sync off. Sync is a layer that reads and writes the same stores. "Requires iCloud sign-in" means *sync* does; the app
  does not.
- **Never lose text silently**, and never delete local data because an account changed.
- **A small, permanent schema.** A production CloudKit schema can only grow (**unverified** in detail, but it is how the
  Dashboard's "Deploy Schema Changes" is described by developers), so the schema is designed once and kept dull.

### What syncs

| Syncs | Stays on the device |
|---|---|
| Timetables with their courses, meetings and grades; deadlines; notes and their attachments; custom grade scales | Appearance (theme, style, layout), language, reminder choices, update-rhythm choices, backup folder, calendar feed addresses |

Appearance and reminder choices stay per device because an iPad and an iPhone are used differently (a recommendation; one
decision below). Feed addresses are secrets (`Keychain.swift`) and are not put in a database; whether they travel by iCloud
Keychain (`kSecAttrSynchronizable`) is left out of this step. Subscribed events are derived data and are fetched again.

### Mechanism

- **CKSyncEngine** (iOS 17) on the private database, one custom zone. It does the change tokens, batching, retries, account
  events and push-triggered fetches; Kitbag supplies the mapping and the conflict rules. No `CKQuery` is used, only zone
  changes, so no query indexes are needed (**to confirm in the spike**).
- **Records:** `Timetable`, `Course`, `Deadline`, `Note`, `Attachment`, and `Settings` (grade scales). Each record has
  `recordName` = type + UUID, a `payload` (the item's own Codable JSON as `Bytes`), `schemaVersion` (Int) and `modifiedAt`.
  Putting the item in one payload keeps the CloudKit schema to three fields forever; the payload evolves under its own
  version, exactly like the JSON files do today. Attachments add a `CKAsset`. Courses and attachments point to their parent
  with a `CKRecord.Reference` (deleting a timetable or a note removes its children).
- **Model changes in KitbagCore:** `Deadline` and `Course` get an optional `modifiedAt` (old files decode as before). Pure
  merge rules live in KitbagCore with tests: choose between two versions of an item, make a conflict copy of a note, merge
  two sets of items on first enable.
- **Local sync state** (`sync-state.json`, excluded from backups): the engine's serialized state, the queue of pending
  changes, and the archived system fields of each record.

### Conflicts

| Case | Rule |
|---|---|
| Same deadline, course or timetable edited on two devices | Newer `modifiedAt` wins as a whole item |
| Same note edited on two devices and the bodies differ | The newer stays the note; the other becomes a new note "(conflicting copy)" next to it. Nothing is overwritten. |
| Edited on one device, deleted on another | The edit wins and the item comes back (a deletion never beats text someone just wrote) |
| First enable on a second device that already has data | Union by `id`; same `id` follows the rules above; deadlines imported from a feed carry `sourceUID`, and two imports of the same feed on two devices are merged by `sourceUID`, not duplicated |
| A backup is restored while sync is on | Sync pauses and asks: replace iCloud with this backup, merge it, or keep what iCloud has. A restore never silently deletes items on the other devices. |

### States and edges

- **First run, no iCloud, or sync off:** nothing changes; Settings > Sync says "Off" and why. The author's own devices are
  asked once after the update ("Keep your timetable and notes on your iPhone and iPad?"), not switched on by themselves.
- **Visible state:** Settings > Sync always shows one of: Off, Signed out of iCloud, Syncing, Up to date (with the time),
  Waiting for network, iCloud storage full, Restricted. A person can always tell what is running and when it last worked.
- **Account events:** sign-out or switching account detaches Kitbag from the old account (local data stays, sync state is
  reset) and asks before uploading to the new one.
- **Offline:** the engine queues changes; they go up when the network returns.
- **Storage:** the data lives in the person's iCloud and counts against *their* quota; attachment size gets a cap with a
  clear message, and a full iCloud shows as the state above.
- **Side effects to wire:** after remote changes arrive, reschedule reminders (`ReminderScheduler`, with its 64-notification
  budget) and refresh the widget copy (`WidgetBridge.sync`).
- **Backups:** the `.kitbag` backup and the backup folder stay (they are the safety net and the way to move data to Android
  or a Mac later); the folder feature becomes less central once sync exists.

### Capabilities and what the background modes become

iCloud with CloudKit (container `iCloud.dev.kosuke.kitbag`), Push Notifications (`aps-environment`), and
`UIBackgroundModes: remote-notification`. So the Info.plist does not end up with *no* background mode: `fetch` leaves with
Routeline and `remote-notification` arrives with sync. That must be explained in the review notes (2.5.4: it is the
CloudKit change notification, not a polling task).

### Schema and release procedure

A development build creates record types in CloudKit's *development* environment. Before any TestFlight or App Store
build, the schema is reviewed once and deployed to *production* in the CloudKit Dashboard. A build with an undeployed
schema fails for every customer, so deployment is a line in the release checklist, with a check that a TestFlight build
syncs between two devices before submission.

### Privacy answer

"Your timetable, notes and deadlines are stored in your private iCloud database. They are not sent to the author, and the
author cannot read them." Added to `PRIVACY.md`; the App Privacy label is checked against Apple's definition when filled in
(**unverified**; expected "no data collected" because a private database is not accessible to the developer).

### Size of the work

The largest step. Parts, each reviewable: (a) model changes + pure merge rules + tests; (b) the record mapping and the local
sync state; (c) the engine and its event handling; (d) Settings > Sync and the first-enable flow; (e) restore, account and
conflict edges; (f) two-device test on an iPhone and an iPad, then a TestFlight build between them.

## Step 4: App Store hygiene (no membership needed, can go first)

| Item | Action |
|---|---|
| 4.2 | After step 1 the app is one toolkit. The review notes name the six tools and the widgets. |
| 5.1.1 purpose strings | After 2a no purpose string is left (photos use the system picker, files the document picker, notifications need none). Confirmed by the Xcode privacy report of an archive, not by reading. |
| Privacy manifest | Add file timestamp access with reason `C617.1` (files inside the app container; `ShareSheet` reads the dates of its temporary folders) if the archive's Privacy Report reports it, and check `BackupArchive` (`attributesOfItem`) and `NoteStore` (file size) the same way (**unverified** which of these Apple counts). Keep UserDefaults CA92.1. Extension targets are checked in the same report. |
| `ITSAppUsesNonExemptEncryption` | `NO` (only HTTPS and the keychain). |
| 2.4.2 | No background work except the CloudKit notification. |
| 5.2.2 | The calendar subscription fetches an address the person enters (their own Canvas or Google feed) with no Kitbag identity; the review notes say so. WeatherKit and CloudKit are Apple's own services. |
| Universal app | A 13-inch iPad needs 13-inch screenshots; `tools/capture_screens.sh` gets an iPad variant for a 13-inch simulator. |
| Licence | GPL-3.0 (the author's announced direction). `LICENSE`, README and `THIRD_PARTY.md` were switched by the GitHub management thread (branch merged 2026-11-22); the copyright string, the Licences screen and AGENTS.md by this thread, with the wording of Mantissa's store-readiness branch. |
| Repository | Fourteen local commits (iPad work, renewal script) are not pushed; pushing and the release gate go through the GitHub management thread. |

## Added to step 4 by the Mac app master thread (2026-11-21, after it read guidelines 2, 4 and 5 again)

1. **2.5.8 (no alternative home screen).** In the app, the README, the review notes and the store text Kitbag's own screens are
   "Today" and "the tools", never "home screen" or "launcher". Kitbag is not a place for other apps or for links the
   person adds. The "More from the author" rows stay a notice, nothing more.
2. **5.1.1(i) and 1.5.** A privacy-policy link and a support link in Settings > About, as constants in one place
   (`AppLinks`); the addresses are known once the author has decided where the support page lives. A row appears only when its
   address is set.
3. **Licence wording.** `LICENSE`, the README, `Info.plist` (`NSHumanReadableCopyright` in `project.yml`) and the Licences screen
   say GPL-3.0 in the same words as Mantissa's (done 2026-11-22 with the GitHub management thread; the in-app text also carries the
   standard warranty notice, a link to the source and the sentence that the App Store copy is under Apple's standard EULA).
4. **2.5.19.** The test launch arguments (`-kitbagFakeExpiry` and the rest) are inside `#if DEBUG`; the check is that a Release
   binary has none of them.
5. **Privacy manifest for the widget extension** (it shares the App Group, so any required-reason API it uses needs a
   declaration there: App Group UserDefaults 1C8F.1, file dates inside the container C617.1, user-chosen files 3B52.1). The
   archive's Privacy Report is the reference.
6. **Accessibility labels in App Store Connect** (VoiceOver, Voice Control, Larger Text, Dark Interface, Differentiate Without
   Color Alone, Sufficient Contrast, Reduced Motion): "supported" may be claimed only if every main task can be done with
   the feature. A list of what was checked, per feature, is kept in `docs/accessibility.md`.
7. **Screenshots (2.3.9)** use invented data only (`tools/demo_data.py`); the author's own timetable and grades are never in
   one.

## Order, versions and gates

| # | Work | Needs the membership | Version (local until released) |
|---|---|---|---|
| 0 | iPad phase 1 (already committed locally); finish the device check and the remaining screens | no | 0.6.0 |
| 1 | Remove the guests; Settings > About "More from the author" | no | 0.7.0 |
| 2 | Step 4 hygiene; weather place picker without location (2a) | no | 0.8.0 |
| | **Gate:** the membership exists; Mantissa and Routeline are submitted (they come first) | | |
| 3 | WeatherKit spike, then 2b | yes | 0.9.0 |
| 4 | CloudKit sync, parts (a) to (f) | yes | 0.10.0 |
| 5 | Name check repeated, review notes, screenshots, TestFlight, submission | yes | 1.0.0 (the author's to decide) |

Each step ends in a runnable, checkable app; none leaves the app half-converted. Steps 1 and 2 shrink the app and remove
risk, so they go first and can be released as free-signed builds while the membership is pending.

## Decisions for the author (decided 2026-11-21: all five as recommended)

1. **Drop "follow my location"** (recommended: yes). It removes the last permission and the weather becomes the campus.
2. **Sync is asked once, not switched on** (recommended), and starts per device from Settings.
3. **What syncs:** content only; appearance and reminder choices stay per device (recommended).
4. **No migration of Routeline's files** (recommended), release notes say so.
5. **Order as in the table**, with 3 and 4 waiting for the membership (recommended). The membership is the author's act
   and is already on the path for the first two submissions.

## Agreed with the Mac app master thread (2026-11-21)

- Nothing is built until the author says go.
- The membership will exist anyway when Mantissa and Routeline are submitted, so the WeatherKit field spike can start the day
  the paid team is available, in parallel with their review, without delaying them.
- If CloudKit is not ready when steps 0 to 2b are, that is said at that point, and the author may prefer Kitbag 1.0 without
  sync and sync in 1.1. Sync is the one step that is allowed to move.

## Not verified

Every **unverified** above, in one list, each with how it gets checked: WeatherKit field and past-day coverage (the spike);
exact attribution layout (Apple's attribution page when coding); whether the Simulator can run WeatherKit and CloudKit
without a paid team (try once after enrolment); the App Privacy label for WeatherKit and a private CloudKit database
(Apple's label guidance when filling it in); which file APIs the privacy report counts (the archive's Privacy Report);
CloudKit production-schema rules and the need for query indexes (CloudKit Dashboard and the spike).

Each check is run when its step is reached, and its result is written here, under a heading `Results` with the date,
what was run and what came of it, so that this list becomes a record.

## Results

Dated records of the checks. Each says what was run and what came of it; "not run" stays "not run".

### 2026-11-21, step 0 (iPad), tag `v0.6.0` (`a8a4dd7`)

- `swift test`: 248 tests passed. `swift-format lint --strict`: clean after the formatter's pass over four files
  (`DetailWidth`, `KitbagRoot`, `TodayParts`, `ReminderScheduler`).
- Debug build for the iPad Pro 13-inch and the iPad mini simulators (dedicated ones, not shared). Screens captured with
  `tools/capture_screens.sh`: the five Today styles, Timetable, Calendar, Notes (list and editor), Weather, GPA and Settings in
  light on both; the 13-inch in dark for eight of them; the mini also in dark for Today and Timetable. All laid out as designed
  (looked at: the 13-inch light set, the 13-inch dark set, the mini light set).
- The iPad has the app (renewed by the hourly agent at 15:48 the same day, 0.5.2 plus the iPad work). **Not checked:** a launch
  of 0.6.0 on the real iPad (it and the iPhone were away from the Mac when asked), Split View on a real device, a hardware
  keyboard, landscape and large text on the mini.

### 2026-11-22, step 1 (guests out), version 0.7.0

What changed: `Guests/`, the two guest framework targets and the MapLibre package are out of `project.yml`; `App/Guests/*`,
`GuestShims.swift`, `GuestNotifications.swift`, `GuestVersionRule.swift` and their tests, `docs/guests.md` and the five guest
tools are deleted; `ModuleID` has the six tools only; `Info.plist` lost `UIBackgroundModes: fetch` and Routeline's task
identifier; the location purpose string now names the weather only; the notification budget is the whole 64; Settings > About
has no guest versions, and gains the privacy-policy, support and "More from the author" rows (each shown only when its address
or store number is set; none is today). Added: `LegacyGuestData` (KitbagCore) and `LegacyGuestCleanup` (app), run once.

- Checked: `swift test` passes; `swift-format lint --strict` clean; debug build for the simulators with no warnings of
  Kitbag's own; the iPhone and iPad simulators show Today (three styles), Timetable, Notes, Settings in English and Japanese
  with six tools, no guest tile, no "Opens full screen" arrow, and About with Version and Licences only.
- Checked: the cleanup, on a simulator that really held Routeline's leftovers (a 7.3 MB `mmt_gtfs.zip`, `angleUnit`,
  `dataUsage.v1`): after one launch the file and the keys are gone and `kitbag.legacyGuestCleanup.v1` is set. The identifier and
  key lists are unit-tested to contain nothing Kitbag owns.
- **Not checked:** the removal of pending and delivered notifications that start with `headway.` (no such notification existed
  to remove; only the prefix test is run); a Release build and the Release binary (step 4); the widgets in the simulator;
  the real devices. Mantissa's `history.json` is left in Application Support on purpose (the person's own history; Kitbag
  never reads it). The ignored `Guests/` folder (34 MB) is still on this machine; deleting it is the author's to do.

### 2026-11-22, step 2a (a chosen place, no location permission) and the hygiene part of step 4, version 0.8.0

2a: `PlaceSearch` (MapKit's `MKLocalSearch`) replaces Open-Meteo's place search; `LocationProvider`, the follow-my-location mode, the
Use my location buttons and the location purpose string (and its two translations, which still named bus stops) are gone.
`weather.followsLocation` is removed on launch; the last place found stays. The rules that turn a result into a place are in
`KitbagCore/PlaceCandidate`, tested.

- Checked: `swift test` (252 tests) and lint clean; in the iPhone simulator, Weather > Choose a place has no location button, a
  search for "Madison" lists "Madison, WI, United States" (Apple's search works in the Simulator with no key), choosing it loads
  the forecast, and the options menu has Change place and the units. Generated `Info.plist` has no `NS*UsageDescription` key.
- Not checked: a search on a real device, results in Japanese for a Japanese query (the search follows the phone's language, not
  Kitbag's own language choice), a failed search (no connection) on screen.

Step 4, what was run and found:

- 2.5.19: the 13 test launch arguments (`kitbagOpen`, `kitbagFakeExpiry`, `kitbagSnoozeTest` and the rest) are in no string of the
  Release binary built for a device (`strings`, with the Debug build as the positive control). `kitbag.theme`, `.style`,
  `.appearance` are ordinary settings.
- Privacy manifest: `nm` and `strings` over the Release app and the widget extension. The app reads a file's modification date
  (`ShareSheet`, in the app's own temporary folder): declared as `NSPrivacyAccessedAPICategoryFileTimestamp`, `C617.1`, next to
  UserDefaults `CA92.1`. The widget extension uses no required-reason API (it shares the App Group by files, not defaults), so it
  has no manifest. **This is a symbol and source scan, not Xcode's Privacy Report**, which is made from an archive and is still
  the reference before the submission.
- `ITSAppUsesNonExemptEncryption` is `false` in `project.yml` (only HTTPS, the keychain and Apple frameworks).
- Contrast: the small section headings of the Ivory and Slate light themes were below 4.5:1 and are darker now
  (`docs/accessibility.md`).
- Accessibility: `docs/accessibility.md` lists, feature by feature, what was checked and what was not. At present none of the seven
  features can honestly be claimed; the file says what each needs.
- Release bundle: 18 MB (about half of 0.6.0's). **Not run:** `tools/make_unsigned_ipa.sh` (the machine-path check of its payload);
  an archive and its Privacy Report; the Release app on a device.

### 2026-11-22, licence wording (GPL-3.0)

`LICENSE`, README and `THIRD_PARTY.md` came from the GitHub management thread (branch `docs/gpl-3.0-files`, one commit, merged without
conflict; the full GPL-3.0 text, 35 KB, with the copyright line above it). This thread changed the copyright string
(`NSHumanReadableCopyright`), the Licences screen (the "Kitbag" row says GPL-3.0 and shows the bundled `LICENSE`, the footer has the
licence sentence, the standard warranty notice, a link to the source, the Apple EULA sentence and the AI-assistance and privacy
sentence, English and Japanese) and AGENTS.md. Not checked: the Licences screen on a device, and the Japanese wording by anyone but
the author.

### 2026-11-22 (afternoon), the three small accessibility items and the Larger Text fix, after the master thread's plan

- Larger Text: 43 fixed-size fonts now scale (`scaledFont`); the weather screen, the term header, Today's due-soon rows and the note
  titles adapt at the accessibility sizes; the month page caps its numbers. Captured at AX3 and the largest size, and the default
  size compared with the earlier captures (Notes identical, Today the same). One regression found in the captures and fixed: the
  month page's day numbers turned into "..." in their 32 pt cells. A crash found on the first run (the replacement had rewritten
  the modifier's own body into a call to itself: infinite recursion) is fixed; the lesson is that a bulk rewrite of source needs a
  launch before it is trusted.
- Contrast: bright system colours used as small text were replaced (see `docs/accessibility.md`).
- Differentiate Without Color: run in the simulator with the setting on; the month page shows symbols.
- Dark: the deadline editor and the weather metric sheet were looked at in dark; the rest is listed in `docs/accessibility.md`.
- Not done: VoiceOver, Voice Control, and the screens listed as not looked at.

### 2026-11-22 (evening), the Privacy Report and 3B52.1

- An unsigned Release archive of 0.8.1 (build 16) was made, and is kept outside the repository
  (36 MB with the debug symbols; its app holds `PrivacyInfo.xcprivacy` with CA92.1 and C617.1). Xcode's Privacy Report can only be
  made in the Organizer window (Window > Organizer > Archives > Generate Privacy Report; there is no command-line tool for it, and
  an IDE is click-only for the computer-use tool), so **the report itself has not been run**. Opening the archive (double-click) puts
  it in the Organizer; the person who runs it should compare its list with the two declarations above.
- 3B52.1 (timestamps of files the person picks): the only timestamp read in the code is `ShareSheet`'s on its own temporary folder
  (C617.1). The backup folder is pruned by file name (`BackupNaming`), an imported calendar or timetable file is read for its bytes,
  and a note attachment is measured by size (`.fileSizeKey`, not a timestamp): so 3B52.1 is not needed on what the code does. Not
  checked by Xcode's report.
- Drafts of the store listing and the review notes are in `docs/store-listing.md` and `docs/app-review-notes.md`.

### 2026-11-22 (night), regression check of the 43 font replacements, the dark sweep, Reduce Motion

**Regression check of the font rewrite (the master thread asked for this to be on record).** The tag `v0.8.1` (before the rewrite) and the
build of the day (after it) were built for the same iPhone simulator and captured with `tools/capture_screens.sh` (fourteen screens:
the five Today styles, Today Bento in dark, Timetable in light and dark, Calendar, Notes list and editor, Weather, GPA, Settings), at
the default text size, light appearance, nothing else using the machine, then compared pixel by pixel with `tools/compare_screens.sh`.
Result: three screens identical (Settings, Today Compact, Today Editorial); on the other eleven between 8 and 270 pixels differ out of
about 2.9 million (under 0.01 %), all in two kinds of place: the system's round toolbar buttons, whose glass edge differs a little
from one capture to the next (the compare tool's own note says so), and the marks whose colour was changed on purpose that
afternoon (the orange pin in Notes, the cyan rain figure of the weather card). No line moved, no text size changed at the default
size. `swift test` (252) and the lint were run on the same tree. The images are kept outside the repository. Two earlier attempts at this
comparison are not evidence: simulator work done in parallel delayed the app's launch and some screenshots show the
phone's own Home Screen; they were discarded and the run was repeated alone.

**Dark sweep.** Added to the earlier list, on the iPad 13-inch simulator in dark: the Glass, Editorial and Compact Today styles,
Settings > Data usage and Settings > Reminders. All read well. Still not looked at in dark: the course, term and alert editors and
the widgets.

**Reduce Motion.** Run once, in the iPad simulator with Reduce Motion on: Calendar, Notes and Weather open, no crash, nothing different.
The code has no animation beyond a divider's fade and one disclosure.

**Contrast, the rest of the calculation.** The system secondary label (the grey of the 121 `.secondary` texts) is 3.2 to 3.4:1 on the light
themes' surfaces, so small secondary text in light mode is below 4.5:1; on the dark themes it is 4.3 to 5.9:1. The Sufficient Contrast
label therefore cannot be claimed yet (`docs/accessibility.md` says what would fix it).

### 2026-11-22 (afternoon), secondary text colour (the master thread's plan: one colour, 4.5:1 in light, Increase Contrast darker)

`Color.secondaryText` (in `App/Theme/Theme.swift`) replaces the system's secondary grey wherever Kitbag styles text or a symbol as
secondary: 116 `.foregroundStyle(.secondary)` uses in `App/` (the nine in `Widgets/` are left alone, a widget draws on the system's
vibrancy), six conditions that choose a secondary colour for text (done and overdue deadlines, the data-use limit, the notification
status, the weather day strip) and the headings of the System theme. Light mode: grey `5C5C61`, 4.9:1 or better on every light
surface of the app (white, the two cream backgrounds, the slate and grouped greys, the sticky note); Increase Contrast on: `3D3D42`
(7.9:1 or better); dark mode: the system's own secondary label, unchanged. Left as they were: translucent fills and rules, the
dimmed numbers of the days outside the month, the placeholder dashes of the weather table, the note editor's dimmed marks (all of
these were done afterwards, see "text the system styles, and faint text found while counting" below).

- Measured: in the real screenshot of Today, the due-soon dates had a darkest pixel of (136,136,138) on (250,248,246): **3.34:1** before;
  **6.27:1** after; **10.19:1** with Increase Contrast on (simulator setting).
- Regression check, same form as for the fonts: the build of the commit before (`f09d0d7`, in a worktree) against the build after, the
  same iPhone simulator, default text size, fourteen screens, light and dark, captured alone, a pixel comparison at 6 % tolerance with
  the changed pixels marked in red. **Light:** the red marks are only the secondary-styled texts and symbols (dates, course codes,
  captions such as "Credits counted", the weekday letters of the month page, "Nothing on this day.", the dashes of the feels-like
  line, the three menu symbols of the GPA screen, the weather figures under the chart); between 8 and 2,500 pixels per screen out of
  3.2 million; no line moved, no other text or colour changed. The two dark-only screens in the light run: 0 pixels. **Dark:** no
  text changed (0 to 430 pixels per screen, which are the home-indicator bar at the very bottom, the glass edge of the round buttons
  and the three menu symbols of the GPA screen, which differ in a shade; a likely cause, not checked, is that a symbol's hierarchical grey is not exactly the system label). A first dark run
  was thrown away: the first capture after switching appearance was black.
- Evidence: before and after images of Today, the GPA screen and Settings, a capture with Increase Contrast on, red-marked diffs of every
  screen and the changed-pixel counts were made and are kept outside the repository.
- `swift test` (252) and the lint were run on the same tree.
- Not changed in this step, and still the system's grey (about 3.4:1 in light mode): the 34 section footers, 17 labelled values and the
  21 text field placeholders that the system styles, and the dimmed marks of the note editor (done in the entry below).

### 2026-11-22 (night), text the system styles, and faint text found while counting, version 0.8.5 (the master thread's plan)

The system draws a section's header and footer, a labelled value, an empty-state description and a placeholder in its secondary grey
(3.3:1 on the light surfaces). Kitbag now colours each of them with `Color.secondaryText`, as it does its own text: a `Section`'s `header:`
and `footer:` closure, a `LabeledContent` value, a `ContentUnavailableView` description and a text field's `prompt:` are wrapped in
`Group { … }.foregroundStyle(Color.secondaryText)` (or the `Text` is styled directly), and the chart axis labels take it too. The count,
from `tools/check_text_colours.py` (new; it fails when one of these has no `secondaryText`, or when text uses `.secondary`, `.tertiary`,
`UIColor.tertiaryLabel` or a primary colour faded below 70 %): **35 headers, 34 footers, 17 labelled values, 7 descriptions, 24 prompts
(text fields and search fields), 0 left.** It is a script run by hand, not part of `swift test`; AGENTS.md says a new one must follow.

- **(1) Informational text, light.** Measured in the real screenshots: section header 3.35 to **6.16**, footer 3.32 to **6.01**; labelled
  values 6.4 (they were the system's grey, now `secondaryText`); with Increase Contrast the footer is 9.76. Dark is the system's own
  colour already, 6.0.
- **(2) Placeholders.** A `TextField`'s `prompt:` takes the style: 6.65:1 measured. **The system search bar does not**: `.searchable`
  ignores the style of its prompt (the placeholder of "Search notes" is still the system's, **2.92:1**, in the place picker too). That
  is the one thing left, see the decision below.
- **(3) The note editor.** The marks (`#`, `-`, `**`, the done item's strikethrough, the quote) were `tertiaryLabel` (1.71:1 in light,
  2.49:1 in dark). The rendering (bold, italic, heading size) carries the meaning, so they could have been called decoration, but a
  mark is text that the person types and has to read to edit, so they are **included**: `UIColor.kitbagSecondaryText`, **6.1:1** in
  light, 6.0 in dark.
- **Found while counting** (not system-styled; Kitbag had made them faint itself, so the earlier "116 uses" did not see them, because it
  searched for `.secondary`): the note list's date and course line (`.tertiary`, **1.85:1** light, 2.28 dark, now 6.54 and 5.37), the
  numbers of the days outside the month (1.82 and 2.76, now 5.82 and 5.92), the hint above the weather chart (1.74, now 6.26), the units
  and the dashes of the hourly table, the size of an attachment, the signature footer's three colours (below), and the dot of a day with
  only done deadlines (1.53, now 3.79) and the ring of an external calendar's day (changed, not measured: the demo data has none). Also, in dark, the text on the next-class card was
  white at 60 to 75 %: on the periwinkle block it is 4.55 (measured), but on the lightest dark course colour (butter) it is 3.72 for
  the "Next" label and 4.41 for the 70 % text, by arithmetic that gives 4.54 for periwinkle where 4.55 was measured. All of it is
  now 80 % (butter 5.22, periwinkle 6.9 measured).
- **(4) Regression check, same form as before:** the build of the commit before (`cf121f6`, version 0.8.4, a worktree; the commit after it only removes the Apps row's heading, and that row is hidden in these captures) against the build after, the same
  iPhone simulator, default text size, fourteen screens, light and dark, captured alone, a pixel comparison at 6 % tolerance with the
  changes marked in red; then a second run of the five screens that the last edits touched. **Light:** only text and marks changed (the
  settings footers and headers, the note list's date line, the weather hint and axis labels, the editor's marks, the days outside
  the month); 0 pixels on the timetable and the five Today styles, 4.6 on GPA, 24 on the dark-only timetable (the noise of the earlier
  runs: the home indicator and the glass edge of the round buttons). **Dark:** the same places; **0 changed pixels
  on every Today screen** except the next-class card's text in the second run (107 pixels), and 0 on Settings and GPA. The earlier dark
  run, which showed 100,000+ changed pixels on Today because the weather card had not loaded in the `before` capture, was thrown away.
  Evidence (before and after images, red-marked sheets, counts) is kept outside the repository.
- **The signature footer** (`SigningFooter`, the line at the bottom of Today that says when this build's signature runs out; it is hidden
  in the simulator unless `-kitbagFakeExpiry` is given, so it had never been looked at) used `Color.secondary.opacity(0.7)`, the bright
  system orange and the bright system red. Measured on the iPhone simulator with a faked expiry (5 days, 30 hours, 5 hours), light:
  **2.15, 1.95, 3.02:1**; now `secondaryText`, `textOrange`, `textRed`: **5.62, 5.29, 5.52** (dark 5.86, 9.27, 7.16). This is the line
  the author reads every day on the real phone to know when to reinstall, so it mattered.
- `swift test` (256), the lint and `tools/check_text_colours.py` are clean. A Release build (generic iOS Simulator) succeeds and is
  0.8.5 (20); none of the debug launch arguments (`kitbagShowApps`, `kitbagFakeExpiry`, `kitbagOpen`, `kitbagOpenNote`,
  `kitbagNoNotificationPrompt`, `kitbagSnoozeTest`, `kitbagExportPDF`, `kitbagImportTimetable`, `kitbagWeatherManual`) is in its binary
  (`strings`: 0 each; the debug build has them).

**What this means for "Sufficient Contrast" (the master thread's rule: zero left, or a justified exclusion list):** not zero. One item
cannot be coloured and is not decoration: the system search bar's placeholder (2 places, 2.92:1). The exclusions that are justified:
the disclosure chevrons (decorative), the tinted values of pickers and menus (the accent colour, measured 8.0:1), system alerts and
sheets. Not checked, so not claimed: the widgets in dark (not seen), and the weather symbol colours. **So the row stays "No, not
yet".** To pass it, the iPhone's search would have to use Kitbag's own `SearchField` instead of `.searchable` (the iPad and Mac already
do): **recommendation: do not**; the system search bar is a standard control, a copy of it is a workaround of the kind the author does
not want, and the claim is optional. **Decided by the master thread on 2026-11-22: the system search bar stays and "Sufficient Contrast"
is not claimed.** The accessibility work stops here; what remains is the VoiceOver pass before the 1.0 submission, the support and
privacy URLs, and WeatherKit and CloudKit after the membership. `docs/accessibility.md` has the row.

### 2026-12-06, readable text and 44 pt tap targets, version 0.8.8

Apple's accessibility audit (`performAccessibilityAudit`) was run on 28 screens in the simulator, from a scratch copy of the project with UI tests (not in
this repository), together with measuring each flagged element in its screenshot. It found no missing label, trait or description. It found what the
earlier contrast checks had missed (`docs/accessibility.md` had said that everything met 4.5:1, which was wrong): a course colour used as text, whole cells
faded with opacity, and the widgets. Fixed in 0.8.8, measured on the same screens before and after (light, then dark):

- the credits badge of a course card, 2.93 to 16.69 (dark 3.99 to 11.64);
- the low temperature of a past day in the weather, 2.96 to 6.28 (dark 3.23 to 5.67); the Feels row of a past hour, 2.65 to 6.27 (dark 2.91 to 5.37);
- the day numbers of the metric sheet's calendar, 3.89 to 12.30; a class that is over and a term outside the GPA are no longer faded as a whole;
- the widgets, which were photographed on a Home Screen in light and dark for the first time (the system's grey 3.3:1 in light, the faded labels 3.2 and
  3.9:1 in dark): now `Color.secondaryText` and 0.8 (0.9 for the Timetable widget's "Next" label, which measured 4.48:1 at 0.8 and is now 5.15).

Hit areas under 44 pt were found and enlarged: the month arrows (13x17 pt), "Add a course", "Term options", the GPA course rows and grade menus, and the
"mark as done" circle (20 pt, with a 44 pt target and no change of layout). The audit's hit-area issues on the calendar, GPA and timetable went from 21 to 0.
`tools/check_text_colours.py` now also fails on a view faded below 0.85, on a course's strong colour used as text, and on the system's faint greys in the
widgets (it failed on the tree before the fixes and passes after). Regression check as before: the same simulator, default text size, fourteen screens, light
and dark; Today in its five looks, the notes and Settings are unchanged (0 pixels); the calendar, GPA, timetable and weather differ where the heights and the
weather cells changed. `swift test` (256) and the lint are clean.

A growth test (the six tools opened and closed 150 times in one process) showed no new leaked object and a live heap that grows by about 1.1 MB per 50 cycles,
in SwiftUI's and UIKit's own bookkeeping; no class of Kitbag's grew. Not done: a listening pass with VoiceOver, Apple's audit of the main weather screen (it timed
out), Instruments, the Lock Screen widgets, and a test on an IPv6-only network.

### 2026-11-22 (evening), the rest of the dark sweep

On the iPhone simulator in dark: the course detail and the course editor, the term editor, and the new-deadline editor with its Reminder
sheet (the alert editor): all read well. With the iPad captures of the earlier sweep, every screen of the app that this thread can
open has now been looked at in dark. **Not looked at: the widgets in dark** (a widget is seen only on a Home Screen; setting one up was
not attempted). `docs/accessibility.md` is brought up to date.

### 2026-11-22 (evening), the "Apps" row (the author's decision, relayed by the master thread)

A fixed row under the tools, without a heading (Today in a narrow window; a sidebar section in a wide one), with the real icon and name of Routeline and
Mantissa (`AuthorAppsView`, `KitbagCore/AuthorApp`, icons in `Assets.xcassets/AuthorIcon*`, copied from the two apps' own `AppIcon` at
Mantissa `60fabdc` (branch `fix/store-readiness`) and Routeline `92c17a2` (branch `improve/stopped-buses-and-footer`): refresh when an icon
changes). It replaces the "More from the author" section of Settings > About (removed). A tap: the installed app if `canOpenURL`
says so, else its App Store page, else nothing; `LSApplicationQueriesSchemes` has only `dev.kosuke.routeline` and
`dev.kosuke.mantissa`; the row stays hidden until `AuthorApp.all` has a `storeID` (so it is hidden today); PRIVACY.md says the check is
made on the device and nothing is sent. The support and privacy-policy addresses (`AppLinks`) stay `nil` until the author decides
where the pages live (the author's decision: on the apps' own website, not on GitHub).

- Checked: `swift test` (256, with the action rules and the scheme checks), lint clean. In the simulators (iPhone and iPad Pro 13-inch),
  with the debug flag `-kitbagShowApps YES`: the row is under the tools, separate, real icons, in the sidebar as a section on the
  iPad. The first look was at a version with a heading; the heading was then removed, and the build of 0.8.5 was looked at again on the
  iPhone simulator: a divider, then the Routeline and Mantissa icons with their names, no heading. **Opening an installed app, run on the iPhone simulator with a stand-in**: an older Mantissa simulator build
  from the scratch folder, patched to register `dev.kosuke.mantissa` (a copy; no repository was touched). A tap on the Mantissa icon opened
  it, with iOS's "back to Kitbag" link; the stand-in was uninstalled afterwards. This shows the mechanism (query schemes, `canOpenURL`,
  `open`); **Not run:** the same with the real current Mantissa and with Routeline (Routeline's thread has still to register its scheme;
  Mantissa's current branch has it), and the App Store path (there is no App Store in the simulator; only the decision is tested).
- The simulator's screenshots lag one action behind, so a screenshot taken right after a tap may still show the old screen.
