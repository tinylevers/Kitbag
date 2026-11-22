import Foundation

/// What Headway and Mantissa left in Kitbag's storage while they ran inside it (before 0.7.0). Both are separate apps now
/// and cannot read it, so the first launch of a version without them removes what is only a cache or a setting of theirs.
///
/// Mantissa's `history.json` in the same folder is the person's own calculation history. It is small, and Kitbag never reads
/// it, but it is not Kitbag's to delete, so it is left where it is.
///
/// Every name here is one the guests used and Kitbag never has: Kitbag's own files live in `Application Support/Kitbag/`,
/// its settings start with `kitbag.` or `weather.`, its notifications with `kitbag.` (the tests keep it so).
public enum LegacyGuestData {
  /// Files directly in the Application Support folder: Headway's cached bus timetable (7 MB, seeded from the app) and the
  /// map overlay it drew from it (both are fetched or computed again by Headway itself).
  public static let applicationSupportFiles = ["mmt_gtfs.zip", "map-overlay.plist"]

  /// Settings in the app's UserDefaults: Headway's preferences, its departure-reminder ledger, its data meter and the cache
  /// validators of its timetable download; Mantissa's angle unit, digits and language.
  public static let defaultsKeys = [
    "preferences.v1", "watch.ledger.v1", "dataUsage.v1", "timetable.etag", "timetable.lastModified",
    "angleUnit", "decimalDigits", "language",
  ]

  /// Headway's notifications (departure reminders, late-route alerts) all have an identifier that starts like this.
  public static let notificationPrefix = "headway."

  public static func isGuestNotification(_ identifier: String) -> Bool {
    identifier.hasPrefix(notificationPrefix)
  }
}
