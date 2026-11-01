import KitbagCore
import SwiftUI

extension EnvironmentValues {
  /// How much room the pane that a tool is drawn in has (the iPad's detail, which is the window minus the sidebar). In a
  /// narrow window it is `.narrow`, which is the iPhone layout.
  @Entry var detailWidth: LayoutWidth = .narrow
}

private struct DetailWidthKey: PreferenceKey {
  static let defaultValue: CGFloat = 0
  static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) { value = nextValue() }
}

extension View {
  /// Measures the room this view has and tells the views inside it (`detailWidth`), so that a tool can choose between one
  /// pane and two by the width it really has, not by the window's.
  func measuresDetailWidth() -> some View {
    modifier(MeasuresDetailWidth())
  }
}

private struct MeasuresDetailWidth: ViewModifier {
  @State private var width: CGFloat = 0

  func body(content: Content) -> some View {
    content
      .environment(\.detailWidth, LayoutWidth(width: width))
      .background {
        GeometryReader { proxy in
          Color.clear.preference(key: DetailWidthKey.self, value: proxy.size.width)
        }
      }
      .onPreferenceChange(DetailWidthKey.self) { width = $0 }
  }
}
