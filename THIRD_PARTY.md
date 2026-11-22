# Third-party material

Kitbag's own code is under the GNU General Public License, version 3 (`LICENSE`, Copyright (c) 2026 Kosuke Satake);
everything published before the switch (version 0.5.2 and the commits before the one that replaced `LICENSE`) stays under the MIT licence. Kitbag has no dependency of its own. Apple's frameworks (SwiftUI, UIKit, Charts, WidgetKit, AppIntents, QuickLook, PhotosUI, MapKit, Security,
UserNotifications) are part of the system and need no entry. The licences and data credits are also shown
in the app (Settings > About > Licences); keep that screen, `LICENSE` and this file in step.

## Shipped in the app

Kitbag ships no third-party code, library, font or image. What it draws on over the network is:

| What | Where | Licence |
|---|---|---|
| [Open-Meteo](https://open-meteo.com/) (weather forecasts over the network) | `Sources/KitbagCore/Weather.swift`, `App/Weather/` | Data CC BY 4.0 (credited in the Weather screen and in Licences). The free API is for non-commercial use: its terms (open-meteo.com/en/terms, read on 2026-10-19) count an app as commercial when it has advertising or a subscription, and allow donations; they say nothing about open-source apps. Kitbag stays within them because it is free, with no advertising, no subscription and no price. If Kitbag were ever sold, carried advertising or charged for anything, an Open-Meteo commercial API subscription (with a key) would be needed first. The free tier allows under 10,000 calls a day per IP address, and Kitbag makes a few a day, which Settings > Data usage shows. |

## Used to build, not shipped

| What | Where | Licence |
|---|---|---|
| XcodeGen | command-line tool named in the README | MIT |
