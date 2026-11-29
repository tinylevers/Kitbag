import Foundation

/// Addresses the app points to, in one place. A row that needs one is shown only when it is set, so the app never links to
/// a page that does not exist yet. Set them when the pages are published.
enum AppLinks {
  /// The source code, which the GNU General Public License asks to be offered with every copy. The app never connects to it:
  /// the address is opened in the browser only when the person taps it.
  static let source = URL(string: "https://github.com/tinylevers/Kitbag")!
  /// The privacy policy (App Review Guidelines 5.1.1(i): a link in the app as well as in the store listing).
  static let privacyPolicy: URL? = URL(string: "https://tinylevers.pages.dev/kitbag/privacy/")
  /// Where a person can get help or report a problem (guideline 1.5).
  static let support: URL? = URL(string: "https://tinylevers.pages.dev/kitbag/support/")
}
