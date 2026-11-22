import Foundation

/// One of the author's other apps, which Settings > About links to once it is on the App Store. The link is all there is:
/// no tile, no embedded content and no use of the other app's data.
public struct AuthorApp: Identifiable, Equatable, Sendable {
  public let id: String
  public let name: String
  /// The number in the app's App Store address (`https://apps.apple.com/app/id<number>`), or nil while it is not live. A
  /// row exists only when this is set, so nothing points at a page that does not exist.
  public let storeID: String?

  public init(id: String, name: String, storeID: String?) {
    self.id = id
    self.name = name
    self.storeID = storeID
  }

  /// The App Store page, or nil when the app is not live (or the number is not a number).
  public var storeURL: URL? {
    guard let storeID, !storeID.isEmpty, storeID.allSatisfy(\.isASCII), storeID.allSatisfy(\.isNumber) else {
      return nil
    }
    return URL(string: "https://apps.apple.com/app/id\(storeID)")
  }

  /// The apps to show: the ones that have a page.
  public static func live(in apps: [AuthorApp]) -> [AuthorApp] {
    apps.filter { $0.storeURL != nil }
  }

  /// The author's other apps. Set `storeID` when an app is published.
  public static let all: [AuthorApp] = [
    AuthorApp(id: "routeline", name: "Routeline", storeID: nil),
    AuthorApp(id: "mantissa", name: "Mantissa", storeID: nil),
  ]
}
