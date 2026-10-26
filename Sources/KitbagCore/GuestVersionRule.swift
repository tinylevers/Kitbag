import Foundation

/// How the version a guest shows for itself is put into an Info dictionary (`GuestVersionShim`).
///
/// The dictionary is handed back to the system as the very object it came from whenever nothing is to be changed. That
/// matters: `-[NSBundle infoDictionary]` returns a mutable dictionary, and the system writes to it itself (UIKit's
/// accessibility loader sets the principal class in it when the keyboard comes up). A Swift `[String: Any]` is turned into a
/// read-only wrapper on the way back to Objective-C, which has no `setObject:forKey:`, so the app was terminated the moment
/// a text field was edited. The types here are `NSDictionary` on purpose; do not change them to Swift dictionaries.
public enum GuestVersionRule {
  public static let versionKey = "CFBundleShortVersionString"
  public static let buildKey = "CFBundleVersion"

  /// The Info dictionary to return: the original object itself, or, when a guest's version is to show, a mutable copy of it
  /// with that version and build in place of the original ones.
  public static func adjusted(_ info: NSDictionary?, version: String?, build: String?) -> NSDictionary? {
    guard let info, let version, let build else { return info }
    let copy = NSMutableDictionary(dictionary: info)
    copy[versionKey] = version
    copy[buildKey] = build
    return copy
  }
}
