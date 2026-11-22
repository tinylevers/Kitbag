import KitbagCore
import UserNotifications

/// Removes what Headway and Mantissa left behind while they ran inside Kitbag (see `LegacyGuestData`), once per install.
/// Without it a 7 MB bus timetable would stay in Application Support for good, and a departure reminder that Headway had
/// scheduled would still come, with nothing behind it to open.
@MainActor
enum LegacyGuestCleanup {
  /// Device-only: a backup carries no copy of it (see `BackupManager`), so restoring one on another phone cannot skip this.
  nonisolated static let doneKey = "kitbag.legacyGuestCleanup.v1"

  static func removeOnce(defaults: UserDefaults = .standard) async {
    guard !defaults.bool(forKey: doneKey) else { return }
    let files = FileManager.default
    if let support = try? files.url(
      for: .applicationSupportDirectory, in: .userDomainMask, appropriateFor: nil, create: false)
    {
      for name in LegacyGuestData.applicationSupportFiles {
        try? files.removeItem(at: support.appending(path: name))
      }
    }
    for key in LegacyGuestData.defaultsKeys { defaults.removeObject(forKey: key) }
    let center = UNUserNotificationCenter.current()
    let pending = await center.pendingNotificationRequests().map(\.identifier).filter(
      LegacyGuestData.isGuestNotification)
    center.removePendingNotificationRequests(withIdentifiers: pending)
    let delivered = await center.deliveredNotifications().map(\.request.identifier).filter(
      LegacyGuestData.isGuestNotification)
    center.removeDeliveredNotifications(withIdentifiers: delivered)
    defaults.set(true, forKey: doneKey)
  }
}
