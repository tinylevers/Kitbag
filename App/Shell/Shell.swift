import KitbagCore
import Observation
import SwiftUI

/// What is open in Kitbag, kept outside both layouts so that it survives the window changing between them (an iPad turned,
/// or put into Split View). The compact layout (`HomeView`) shows a tool as a full-screen cover; the regular layout
/// (`PadShell`) shows it in the detail of a split view and keeps the cover for the apps inside Kitbag.
@MainActor
@Observable
final class Shell {
  /// The last tool of Kitbag that was opened, shown in the detail of the regular layout; nil means Today.
  var detail: ModuleRoute?
  /// What is shown full screen: any tool in the compact layout, a guest app in the regular one.
  var route: ModuleRoute?
  /// A backup file that was opened in Kitbag (AirDrop, Files); the person is asked before it is restored.
  var backupToRestore: URL?
  /// The note that is open in Notes, so that it stays open when the window changes size (the notes screen is built again).
  var openNote: UUID?
  /// Whether the window is wide enough for the regular layout (set from the size class by `KitbagRoot`).
  private(set) var isRegular = false

  /// Opens a tool. A tool of Kitbag becomes the detail (and, in a compact window, also covers the screen); a guest always
  /// covers the screen.
  func open(_ route: ModuleRoute) {
    if route.module.isKitbagTool {
      detail = route
      if !isRegular { self.route = route }
    } else {
      self.route = route
    }
  }

  func showToday() { detail = nil }

  /// The window became wide or narrow. Narrowing keeps the person in the tool they were in, as a cover; widening takes a
  /// tool that was a cover back into the detail. Whatever was open inside the tool (a sheet, a pushed page) is rebuilt from
  /// the tool's first screen: a view cannot move from one layout to the other. Notes are saved when an editor goes away.
  func windowBecame(regular: Bool) {
    guard regular != isRegular else { return }
    isRegular = regular
    if regular {
      if let route, route.module.isKitbagTool { self.route = nil }
    } else if route == nil, let detail {
      // The cover is shown a moment after the compact layout has taken the window: presenting it in the same update that
      // swaps the layouts is dropped by the system.
      Task { @MainActor in
        try? await Task.sleep(for: .milliseconds(450))
        if !isRegular, route == nil { route = detail }
      }
    }
  }

  /// A backup file sent to Kitbag, or a `kitbag://<tool>` link (the widgets use those).
  func receive(_ url: URL) {
    if url.isFileURL {
      // Close any open tool first, so that the question can be shown.
      route = nil
      DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { self.backupToRestore = url }
      return
    }
    guard url.scheme == "kitbag", let host = url.host, let module = ModuleID(rawValue: host) else { return }
    open(ModuleRoute(module))
  }
}

/// A row of the sidebar of the regular layout.
enum SidebarItem: Hashable {
  case today
  case tool(ModuleID)
}
