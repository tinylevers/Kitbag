import UIKit

/// What the person's device is called in a sentence: "Connect your iPhone to your Mac…". The layouts follow the width of
/// the window, never this; it is only for words.
enum DeviceName {
  static var current: String {
    if ProcessInfo.processInfo.isiOSAppOnMac { return "Mac" }
    return UIDevice.current.userInterfaceIdiom == .pad ? "iPad" : "iPhone"
  }
}
