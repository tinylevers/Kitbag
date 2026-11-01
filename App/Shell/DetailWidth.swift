import KitbagCore
import SwiftUI

extension EnvironmentValues {
  /// How much room the pane that a tool is drawn in has (the iPad's detail, which is the window minus the sidebar). In a
  /// narrow window it is `.narrow`, which is the iPhone layout.
  @Entry var detailWidth: LayoutWidth = .narrow
}

extension View {
  /// Measures the room this view has and tells the views inside it (`detailWidth`), so that a tool can choose between one
  /// pane and two by the width it really has, not by the window's.
  func measuresDetailWidth() -> some View {
    modifier(MeasuresDetailWidth())
  }
}

private struct MeasuresDetailWidth: ViewModifier {
  @State private var width: Double = 0

  func body(content: Content) -> some View {
    // The tool is built once the width is known (a frame later), so that it does not start as a narrow one and then change
    // into the wide one with a screen already pushed.
    ZStack {
      if width > 0 { content.environment(\.detailWidth, LayoutWidth(width: width)) }
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .onGeometryChange(for: Double.self) { Double($0.size.width) } action: { width = $0 }
  }
}
