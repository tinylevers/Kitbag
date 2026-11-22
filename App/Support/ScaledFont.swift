import SwiftUI

/// A font of a fixed point size at the default text size that grows and shrinks with the person's text size (Dynamic Type), the
/// way a text style does. Kitbag's dense screens (the weather table, the day strip, the large figures) were drawn with
/// `.font(.system(size:))`, which ignores the setting; this keeps their look at the default size and scales them from there.
///
/// How fast it scales follows the size: small captions and figures scale like captions, ordinary text like body text and big
/// display numbers like large titles, which Apple scales least.
private struct ScaledFont: ViewModifier {
  @ScaledMetric private var size: CGFloat
  let weight: Font.Weight
  let design: Font.Design

  init(size: CGFloat, weight: Font.Weight, design: Font.Design) {
    let style: Font.TextStyle =
      switch size {
      case ..<14: .caption
      case ..<22: .body
      default: .largeTitle
      }
    _size = ScaledMetric(wrappedValue: size, relativeTo: style)
    self.weight = weight
    self.design = design
  }

  func body(content: Content) -> some View {
    content.font(.system(size: size, weight: weight, design: design))
  }
}

extension View {
  /// `font(.system(size:weight:design:))` that follows Dynamic Type.
  func scaledFont(_ size: CGFloat, weight: Font.Weight = .regular, design: Font.Design = .default) -> some View {
    modifier(ScaledFont(size: size, weight: weight, design: design))
  }
}
