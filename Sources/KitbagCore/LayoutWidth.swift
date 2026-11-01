import Foundation

/// How much room a pane has, in three steps. The iPad layouts of Kitbag follow the width of the pane they are drawn in (the
/// window, minus the sidebar), never the kind of device, so that an iPad in Split View at one third and an iPhone get the
/// same screens, and a Mac window that is resized gets the layout that fits.
public enum LayoutWidth: Int, Comparable, Sendable {
  /// Under 640 points: the iPhone layout of the tool.
  case narrow
  /// 640 up to 1000 points: two panes where a tool has them.
  case medium
  /// 1000 points and more: the same, with more room.
  case wide

  public static let mediumStart: Double = 640
  public static let wideStart: Double = 1000

  public init(width: Double) {
    if width >= Self.wideStart {
      self = .wide
    } else if width >= Self.mediumStart {
      self = .medium
    } else {
      self = .narrow
    }
  }

  public static func < (lhs: LayoutWidth, rhs: LayoutWidth) -> Bool { lhs.rawValue < rhs.rawValue }

  /// Whether a list and the page it leads to fit side by side.
  public var hasTwoPanes: Bool { self >= .medium }
}
