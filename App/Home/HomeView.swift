import SwiftUI

/// Today and the tools in a narrow window: the date pinned at the top, then today below it and the tools as icons (or tiles,
/// or a list, by the style). Tapping a tool opens it. Only the part under the date scrolls: it slides beneath the
/// date, which keeps its place. A wide window shows `PadShell` instead; what is open is kept in `Shell` (`KitbagRoot` covers
/// the screen with a tool).
struct HomeView: View {
  @Environment(\.kitbagStyle) private var style
  @Environment(Shell.self) private var shell
  /// Whether anything has scrolled under the date, which is when the date gets an edge to sit on.
  @State private var scrolledUnder = false
  @State private var restingOffset: CGFloat?

  var body: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: style.todayLayout == .editorial ? 24 : 30) {
        TodayView { shell.open($0) }
        ToolsView { shell.open(ModuleRoute($0)) }
        AuthorAppsRow()
        SigningFooter { shell.open(ModuleRoute(.settings)) }
      }
      .padding(.horizontal, 20)
      .padding(.top, 8)
      .padding(.bottom, 40)
      .background {
        GeometryReader { proxy in
          Color.clear.preference(key: HomeScrollKey.self, value: proxy.frame(in: .named("homeScroll")).minY)
        }
      }
    }
    .coordinateSpace(name: "homeScroll")
    .onPreferenceChange(HomeScrollKey.self) { offset in
      if restingOffset == nil { restingOffset = offset }
      scrolledUnder = offset < (restingOffset ?? offset) - 2
    }
    .safeAreaInset(edge: .top, spacing: 0) {
      TodayHeader { shell.open($0) }
        .padding(.horizontal, 20)
        .padding(.top, 6)
        .padding(.bottom, 8)
        .background {
          Rectangle().fill(.bar).ignoresSafeArea(.container, edges: .top)
        }
        .overlay(alignment: .bottom) {
          Divider().opacity(scrolledUnder ? 1 : 0).animation(.easeInOut(duration: 0.15), value: scrolledUnder)
        }
    }
    .themedScreen()
  }
}

/// Where the top of the scrolled content is, so that the date can tell whether something is passing under it.
private struct HomeScrollKey: PreferenceKey {
  static let defaultValue: CGFloat = 0

  static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
    value = nextValue()
  }
}
