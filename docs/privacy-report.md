# Xcode's Privacy Report: one run before each submission

The reference for the privacy manifest is the report Xcode makes from a **Release archive** (not a scan of the source). There is no
command-line tool for it, so it is one short job in Xcode. Written 2026-11-22 for the Mac app master thread; the lists below were read
from the repositories that day and are re-read before the run.

## The steps (three or four lines per archive)

1. In Xcode, build the submission candidate: set the destination to "Any iOS Device (arm64)" and choose Product > Archive.
2. Window > Organizer > Archives. Select the archive, control-click it and choose **Generate Privacy Report**; save the PDF.
3. Compare the PDF with the list of the app below: every required-reason API category it names must be declared (with a reason that
   fits what the code does); a declared category the report does not name can stay or go.
4. Put a line with the date and the result in the app's own log (Kitbag: `Results` of `docs/store-direction.md`).

Where the archive ends up: Xcode keeps it in `~/Library/Developer/Xcode/Archives/<date>/` and lists it in the Organizer. A candidate made
on the command line instead (unsigned, for a first look) was built on 2026-11-22 from commit bf95477 (version string 0.8.1 build 16, one commit before tag `v0.8.2`, 36 MB) and is kept outside the repository; it is **not** the submission archive, which is signed by the paid team.

## What each app declares today (to compare with its report)

| App | Declared in its manifest | Source and date read | Notes |
|---|---|---|---|
| Kitbag (app) | no tracking, no collected data; UserDefaults `CA92.1`; file timestamps `C617.1` | `App/Resources/PrivacyInfo.xcprivacy`, tag v0.8.2 | `C617.1` is for `ShareSheet` reading the dates of its own temporary folders. A symbol scan of the Release binary found no other required-reason API. |
| Kitbag (widget extension) | no manifest file | tag v0.8.2 | A symbol scan of the Release extension found no required-reason API (it shares the App Group by files, not by defaults). If the report names one, add `Widgets/PrivacyInfo.xcprivacy`. |
| Mantissa | no tracking, no collected data; UserDefaults `CA92.1` | `Mantissa/App/Resources/PrivacyInfo.xcprivacy`, branch `fix/store-readiness` (7dc5855) | Whether it reads any file date is not known to this thread; its report answers that. |
| Routeline | **no manifest file found** | working tree on branch `improve/stopped-buses-and-footer` (66d8e3e) | Its thread must add `PrivacyInfo.xcprivacy` before an archive; the report will name the categories it needs (it uses UserDefaults and a map library, which may carry its own manifest). |

## When the report and the manifest disagree

- Named but not declared: find the call in the source (`grep` for the API), pick the reason code from Apple's list that matches
  what it does, add it, rebuild the archive, run the report again.
- Declared but not named: harmless; remove it only if the code no longer calls the API.
- The 3B52.1 reason (timestamps of files the person picked) is not used by Kitbag: the code reads no date of a picked file.
