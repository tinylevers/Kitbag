import SwiftUI

/// A search field of Kitbag's own, in the theme's colours.
struct SearchField: View {
  @Environment(\.palette) private var palette
  @Binding var text: String
  let prompt: Text

  var body: some View {
    HStack(spacing: 8) {
      Image(systemName: "magnifyingglass").foregroundStyle(Color.secondaryText)
      TextField(text: $text, prompt: prompt.foregroundStyle(Color.secondaryText)) {
        prompt
      }
      .textFieldStyle(.plain)
      .submitLabel(.search)
      if !text.isEmpty {
        Button {
          text = ""
        } label: {
          Image(systemName: "xmark.circle.fill").foregroundStyle(Color.secondaryText)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text("Clear", tableName: "Notes"))
      }
    }
    .padding(.horizontal, 12)
    .padding(.vertical, 9)
    .background(palette.card, in: Capsule())
    .overlay(Capsule().strokeBorder(palette.cardStroke, lineWidth: 1))
    .padding(.horizontal, 16)
    .padding(.vertical, 8)
  }
}

extension View {
  /// The system's search bar (`searchable`), except on a Mac, where it is a field of Kitbag's own at the top: on a Mac (an
  /// app Designed for iPad, observed on macOS 26.6) UIKit raises an exception, "Accessing the focus system through UIScreen
  /// is no longer supported", from the layout of the search bar's presentation the moment it opens, and the app stops.
  /// `onSubmit` runs when the search is submitted, from the keyboard's search key or the Return key.
  func kitbagSearchable(text: Binding<String>, prompt: Text, onSubmit: (() -> Void)? = nil) -> some View {
    modifier(KitbagSearchable(text: text, prompt: prompt, onSubmit: onSubmit))
  }
}

private struct KitbagSearchable: ViewModifier {
  @Binding var text: String
  let prompt: Text
  let onSubmit: (() -> Void)?

  func body(content: Content) -> some View {
    if ProcessInfo.processInfo.isiOSAppOnMac {
      content
        .safeAreaInset(edge: .top, spacing: 0) {
          SearchField(text: $text, prompt: prompt).onSubmit { onSubmit?() }
        }
    } else {
      content
        .searchable(text: $text, prompt: prompt)
        .onSubmit(of: .search) { onSubmit?() }
    }
  }
}
