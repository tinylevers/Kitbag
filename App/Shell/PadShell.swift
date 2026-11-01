import KitbagCore
import SwiftUI

/// The layout of a window that is wide: a sidebar with Today and the tools, and the tool you chose beside it. The apps inside
/// Kitbag (Headway, Mantissa) are not shown in the detail; choosing one covers the whole window, as on the iPhone, because
/// each has a layout of its own that needs all of it.
struct PadShell: View {
  @Environment(Shell.self) private var shell
  @State private var visibility: NavigationSplitViewVisibility = .automatic

  var body: some View {
    NavigationSplitView(columnVisibility: $visibility) {
      PadSidebar()
    } detail: {
      PadDetail()
    }
    .navigationSplitViewStyle(.balanced)
    .themedScreen()
  }
}

// MARK: Sidebar

private struct PadSidebar: View {
  @Environment(Shell.self) private var shell
  @Environment(LayoutStore.self) private var layout
  @Environment(\.palette) private var palette

  /// The row that is selected is the tool in the detail. Choosing a guest does not select it (it covers the window), so
  /// the highlight stays where the detail is.
  private var selection: Binding<SidebarItem?> {
    Binding(
      get: { shell.detail.map { .tool($0.module) } ?? .today },
      set: { item in
        switch item {
        case .today: shell.showToday()
        case .tool(let module): shell.open(ModuleRoute(module))
        case nil: break
        }
      })
  }

  /// The chosen row is tinted with the theme's accent; the others show the theme's background.
  private func rowBackground(for item: SidebarItem) -> some View {
    let chosen = shell.detail.map { SidebarItem.tool($0.module) } ?? .today
    return RoundedRectangle(cornerRadius: 10, style: .continuous)
      .fill(chosen == item ? palette.accent.opacity(0.16) : Color.clear)
      .padding(.horizontal, 6)
  }

  var body: some View {
    List(selection: selection) {
      Label {
        Text("Today", tableName: "Today")
      } icon: {
        Image(systemName: "sun.max.fill").foregroundStyle(palette.accent)
      }
      .tag(SidebarItem.today)
      .listRowBackground(rowBackground(for: .today))

      ForEach(layout.visibleTools) { module in
        HStack(spacing: 12) {
          ToolIconView(module: module, size: 28)
          Text(module.title)
          if !module.isKitbagTool {
            Spacer(minLength: 0)
            Image(systemName: "arrow.up.left.and.arrow.down.right")
              .font(.caption)
              .foregroundStyle(.secondary)
              .accessibilityLabel(Text("Opens full screen", tableName: "Shell"))
          }
        }
        .tag(SidebarItem.tool(module))
        .listRowBackground(rowBackground(for: .tool(module)))
      }
    }
    .listStyle(.sidebar)
    .scrollContentBackground(.hidden)
    .themedScreen()
    .navigationTitle("Kitbag")
    .safeAreaInset(edge: .bottom, spacing: 0) {
      SigningFooter { shell.open(ModuleRoute(.settings)) }
        .padding(.horizontal, 12)
        .padding(.bottom, 8)
    }
  }
}

// MARK: Detail

/// The tool that is chosen, or Today.
private struct PadDetail: View {
  @Environment(Shell.self) private var shell
  @Environment(GuestRuntimes.self) private var guests

  var body: some View {
    Group {
      if let route = shell.detail {
        // A route that carries a day or a note is a different screen, so the tool starts again for it.
        route.module.content(guests: guests, route: route).id(route.id)
      } else {
        PadToday()
      }
    }
    .measuresDetailWidth()
  }
}

/// Today in the detail: the same parts as on the iPhone's home screen, with the date pinned above them.
private struct PadToday: View {
  @Environment(Shell.self) private var shell
  /// Today is not stretched across a very wide window; its columns stay a comfortable size and the rest is margin.
  private static let contentWidth: CGFloat = 1100

  var body: some View {
    NavigationStack {
      ScrollView {
        TodayView { shell.open($0) }
          .frame(maxWidth: Self.contentWidth)
          .frame(maxWidth: .infinity)
          .padding(.horizontal, 20)
          .padding(.top, 8)
          .padding(.bottom, 40)
      }
      .safeAreaInset(edge: .top, spacing: 0) {
        TodayHeader { shell.open($0) }
          .frame(maxWidth: Self.contentWidth)
          .frame(maxWidth: .infinity)
          .padding(.horizontal, 20)
          .padding(.vertical, 8)
      }
      .themedScreen()
      .navigationBarTitleDisplayMode(.inline)
    }
  }
}
