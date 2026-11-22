import Foundation

/// One of the author's other apps. Kitbag shows a fixed row of them ("Apps", under the tools, with the real icon and name): a
/// tap opens the app if it is installed, otherwise its App Store page. Nothing of theirs runs inside Kitbag, a person cannot add to
/// the row, and nothing is sent anywhere to find out whether an app is installed (iOS answers on the device).
public struct AuthorApp: Identifiable, Equatable, Sendable {
  public let id: String
  public let name: String
  /// The reverse-domain URL scheme the app registers (`dev.kosuke.mantissa`), which opens it and does nothing else. It is also
  /// listed in `LSApplicationQueriesSchemes`, which is what lets Kitbag ask iOS whether the app is installed.
  public let scheme: String
  /// The number in the app's App Store address (`https://apps.apple.com/app/id<number>`), or nil while it is not live. The row is
  /// shown only when this is set, so nothing points at a page that does not exist.
  public let storeID: String?

  public init(id: String, name: String, scheme: String, storeID: String?) {
    self.id = id
    self.name = name
    self.scheme = scheme
    self.storeID = storeID
  }

  /// The address that opens the app, or nil if the scheme is not a plain one (letters, digits, dot, plus and hyphen).
  public var openURL: URL? {
    guard let first = scheme.first, first.isASCII, first.isLetter,
      scheme.allSatisfy({ $0.isASCII && ($0.isLetter || $0.isNumber || $0 == "." || $0 == "+" || $0 == "-") })
    else { return nil }
    return URL(string: "\(scheme)://")
  }

  /// The App Store page, or nil when the app is not live (or the number is not a number).
  public var storeURL: URL? {
    guard let storeID, !storeID.isEmpty, storeID.allSatisfy(\.isASCII), storeID.allSatisfy(\.isNumber) else {
      return nil
    }
    return URL(string: "https://apps.apple.com/app/id\(storeID)")
  }

  /// What a tap does.
  public enum Action: Equatable, Sendable {
    case open(URL)
    case store(URL)
    case nothing
  }

  /// Open the app when it is installed, otherwise its App Store page, otherwise nothing.
  public func action(installed: Bool) -> Action {
    if installed, let openURL { return .open(openURL) }
    if let storeURL { return .store(storeURL) }
    return .nothing
  }

  /// The apps to show: the ones that have an App Store page.
  public static func live(in apps: [AuthorApp]) -> [AuthorApp] {
    apps.filter { $0.storeURL != nil }
  }

  /// The author's other apps. Set `storeID` when an app is published.
  public static let all: [AuthorApp] = [
    AuthorApp(id: "routeline", name: "Routeline", scheme: "dev.kosuke.routeline", storeID: nil),
    AuthorApp(id: "mantissa", name: "Mantissa", scheme: "dev.kosuke.mantissa", storeID: nil),
  ]

  /// The schemes for `LSApplicationQueriesSchemes`: only these two, so that Kitbag can ask about these two apps and no others.
  public static var querySchemes: [String] { all.map(\.scheme) }
}
