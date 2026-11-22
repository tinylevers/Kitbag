import KitbagCore
import SwiftUI

/// The first view of the app: Today and the tools in a window that is narrow (an iPhone, an iPad at one third of the screen) and
/// the split view in one that is wide. What is open lives in `Shell`, so that a window that changes size keeps the person in
/// the same tool. The cover for a tool, the links that open tools and the question about a backup file are here once,
/// whichever layout is showing.
struct KitbagRoot: View {
  @Environment(\.horizontalSizeClass) private var sizeClass
  @State private var shell = Shell()
  #if DEBUG
    @Environment(NoteStore.self) private var notes
  #endif

  var body: some View {
    @Bindable var shell = shell
    Group {
      if sizeClass == .regular {
        PadShell()
      } else {
        HomeView()
      }
    }
    .onChange(of: sizeClass, initial: true) { _, new in shell.windowBecame(regular: new == .regular) }
    .onOpenURL { shell.receive($0) }
    .restoreBackup($shell.backupToRestore)
    #if DEBUG
      .task { openFromLaunchArguments() }
      .overlay(alignment: .bottomLeading) { widthBadge }
    #endif
    .fullScreenCover(item: $shell.route) { route in
      ModuleScreen(close: { shell.route = nil }) {
        route.module.content(route: route)
      }
    }
    // Last, so that the cover above sees them too: a presented view gets the environment of the place it is presented from,
    // not of what is inside it.
    .environment(shell)
    .environment(\.openModule) { shell.open($0) }
  }

  #if DEBUG
    /// With `-kitbagShowWidth YES`: the width of the window and its size class in a corner, for recording what a split of the
    /// screen gives. Only in debug builds.
    @ViewBuilder private var widthBadge: some View {
      if UserDefaults.standard.bool(forKey: "kitbagShowWidth") {
        GeometryReader { proxy in
          Text(
            verbatim:
              "w \(Int(proxy.size.width.rounded())) \(sizeClass == .regular ? "regular" : "compact") d=\(shell.detail?.module.rawValue ?? "-") r=\(shell.route?.module.rawValue ?? "-") n=\(shell.openNote?.uuidString.prefix(4) ?? "-")"
          )
          .font(.caption2.monospaced())
          .padding(4)
          .background(.black.opacity(0.6), in: RoundedRectangle(cornerRadius: 4))
          .foregroundStyle(.white)
          .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
          .allowsHitTesting(false)
        }
      }
    }

    /// For taking screenshots of each tool without tapping: launch with `-kitbagOpen timetable` (any tool's raw name), and
    /// with `-kitbagOpenNote YES` as well for the first note's editor. Only in debug builds.
    @MainActor private func openFromLaunchArguments() {
      guard let name = UserDefaults.standard.string(forKey: "kitbagOpen"), let module = ModuleID(rawValue: name) else {
        return
      }
      var noteID: UUID?
      if module == .notes, UserDefaults.standard.bool(forKey: "kitbagOpenNote") {
        noteID = (notes.book.pinned.first ?? notes.book.notes.first)?.id
      }
      shell.open(ModuleRoute(module, noteID: noteID))
    }
  #endif
}
