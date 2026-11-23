import KitbagCore
import SwiftUI
import UIKit

/// The author's other apps, as a fixed row of two under the tools: the real icon and the name of each. It is not part of the list
/// of tools (it cannot be reordered or hidden with them, and a person cannot add to it): a tap leaves Kitbag, to the installed app
/// or to its App Store page (App Review 2.5.8: Kitbag is not a place that gathers other apps). Whether an app is installed is
/// asked of iOS on the device (`canOpenURL`, with the two schemes in `LSApplicationQueriesSchemes`); nothing is sent anywhere
/// (5.1.2). A row is shown only once the app has an App Store address (`AuthorApp.storeID`).
enum AuthorApps {
  /// The apps to show now.
  static var visible: [AuthorApp] {
    #if DEBUG
      // For looking at the row and the tap before the apps are on the App Store: launch with `-kitbagShowApps YES`.
      if UserDefaults.standard.bool(forKey: "kitbagShowApps") { return AuthorApp.all }
    #endif
    return AuthorApp.live(in: AuthorApp.all)
  }

  /// What a tap does, now: open the app if iOS says it is installed, else its App Store page.
  @MainActor static func open(_ app: AuthorApp) {
    let installed = app.openURL.map { UIApplication.shared.canOpenURL($0) } ?? false
    switch app.action(installed: installed) {
    case .open(let url), .store(let url): UIApplication.shared.open(url)
    case .nothing: break
    }
  }

  static func icon(_ app: AuthorApp) -> UIImage? { UIImage(named: "AuthorIcon\(app.name)") }
}

/// The row on Today's screen of a narrow window: the icons with their names, apart from the tools by a rule. It has no heading of
/// its own: it is two apps named by their names, not a list of "other apps".
struct AuthorAppsRow: View {
  private let apps = AuthorApps.visible

  var body: some View {
    if !apps.isEmpty {
      VStack(alignment: .leading, spacing: 18) {
        Divider()
        HStack(alignment: .top, spacing: 24) {
          ForEach(apps) { app in
            Button {
              AuthorApps.open(app)
            } label: {
              VStack(spacing: 6) {
                AppIconImage(image: AuthorApps.icon(app), size: 56)
                Text(verbatim: app.name).font(.caption).foregroundStyle(.primary).lineLimit(1)
              }
            }
            .buttonStyle(.plain)
            .accessibilityLabel(Text(verbatim: app.name))
            .accessibilityHint(Text("Opens the app, or its App Store page if it is not installed", tableName: "Shell"))
          }
          Spacer(minLength: 0)
        }
      }
    }
  }
}
