import SwiftUI

/// A tool shown full screen, with the house button that returns to Today. The button floats at the top right,
/// over the tool's own screen, so a tool keeps that corner free and puts its own buttons on the leading side.
struct ModuleScreen<Content: View>: View {
  let close: () -> Void
  @ViewBuilder var content: Content

  var body: some View {
    content
      .overlay(alignment: .topTrailing) {
        HomeButton(action: close)
          .padding(.trailing, 14)
          .padding(.top, 1)
      }
  }
}

/// A round house button, in the same shape as the round buttons a tool draws on its map. The glyph takes the accent
/// colour so that it stands out without shouting.
struct HomeButton: View {
  let action: () -> Void

  var body: some View {
    Button(action: action) {
      Image(systemName: "house.fill")
        // A glyph in a 44 pt circle (a touch target): it stays that size.
        .font(.system(size: 18, weight: .semibold))
        .frame(width: 44, height: 44)
        .background(.regularMaterial, in: Circle())
        .overlay(Circle().strokeBorder(.separator, lineWidth: 0.5))
        .shadow(color: .black.opacity(0.12), radius: 6, y: 2)
        .contentShape(Circle())
    }
    .accessibilityLabel(Text("Today", tableName: "Shell"))
  }
}
