import KitbagCore
import PhotosUI
import QuickLook
import SwiftUI

/// The notes tool: a list with search, pinned notes first, and an editor for each note.
struct NotesView: View {
  @Environment(NoteStore.self) private var store
  @Environment(\.palette) private var palette

  /// A note to open straight away (from the Today screen).
  let initialNoteID: UUID?

  @Environment(\.detailWidth) private var detailWidth
  @Environment(Shell.self) private var shell
  /// The note that is open: pushed onto the stack in a narrow pane, shown beside the list in a wider one.
  @State private var selected: UUID?
  @State private var query = ""

  private var twoPanes: Bool { detailWidth.hasTwoPanes }

  var body: some View {
    // One navigation stack for both layouts: a second one inside the first would draw its bar across the whole pane.
    NavigationStack(path: pushed) {
      Group {
        if twoPanes { twoPaneBody } else { stackedBody }
      }
      .navigationTitle(Text("Notes", tableName: "Notes"))
      .navigationBarTitleDisplayMode(.inline)
      .navigationDestination(for: UUID.self) { NoteEditor(noteID: $0) }
    }
    .onAppear {
      // A note asked for (from Today, or a link) wins over the one that was open before the window changed size.
      let wanted = initialNoteID ?? shell.openNote
      if let id = wanted, selected == nil, store.book.note(id: id) != nil { selected = id }
    }
    .onChange(of: selected) { _, id in shell.openNote = id }
  }

  /// The iPhone's way: the list, and the editor pushed over it.
  private var stackedBody: some View {
    List {
      listContent
    }
    .modifier(ListChrome())
    .kitbagSearchable(
      text: $query, prompt: Text("Search notes", tableName: "Notes").foregroundStyle(Color.secondaryText)
    )
    .overlay(alignment: .bottomTrailing) { newNoteButton }
  }

  /// A wider pane: the list at the left and the open note at the right.
  private var twoPaneBody: some View {
    HStack(spacing: 0) {
      VStack(spacing: 0) {
        searchField
        List {
          listContent
        }
        .modifier(ListChrome())
      }
      .overlay(alignment: .bottomTrailing) { newNoteButton }
      .frame(width: 340)
      Divider()
      if let selected, store.book.note(id: selected) != nil {
        NoteEditor(noteID: selected).id(selected)
      } else {
        ContentUnavailableView {
          Label {
            Text("Select a note", tableName: "Notes")
          } icon: {
            Image(systemName: "note.text")
          }
        }
        .themedScreen()
      }
    }
  }

  /// A search field at the top of the list, where the bar is shared with the open note.
  private var searchField: some View {
    SearchField(text: $query, prompt: Text("Search notes", tableName: "Notes").foregroundStyle(Color.secondaryText))
  }

  /// The stack's path: the note that is pushed in a narrow pane. With two panes nothing is pushed; the note is shown beside the
  /// list. Either way it is kept in `selected`, so that it carries over when the pane changes size.
  private var pushed: Binding<[UUID]> {
    Binding(
      get: { twoPanes ? [] : selected.map { [$0] } ?? [] },
      set: { if !twoPanes { selected = $0.last } })
  }

  @ViewBuilder private var listContent: some View {
    notices
    let results = store.book.search(query)
    if results.isEmpty {
      emptyState.listRowBackground(Color.clear)
    } else if query.isEmpty, !store.book.pinned.isEmpty {
      Section {
        ForEach(store.book.pinned) { row($0) }
      } header: {
        Group {
          Text("Pinned", tableName: "Notes")
        }
        .foregroundStyle(Color.secondaryText)
      }
      .listRowBackground(palette.card)
      Section {
        ForEach(results.filter { !$0.isPinned }) { row($0) }
      } header: {
        Group {
          Text("Notes", tableName: "Notes")
        }
        .foregroundStyle(Color.secondaryText)
      }
      .listRowBackground(palette.card)
    } else {
      ForEach(results) { row($0) }
        .listRowBackground(palette.card)
    }
  }

  // MARK: Parts

  private func row(_ note: Note) -> some View {
    Group {
      if twoPanes {
        // A button and not the list's own selection: the system draws the chosen row's text in white, which the pale
        // background of the themes cannot take.
        Button {
          selected = note.id
        } label: {
          NoteRow(note: note).contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .listRowBackground(note.id == selected ? palette.accent.opacity(0.16) : palette.card)
      } else {
        NavigationLink(value: note.id) {
          NoteRow(note: note)
        }
      }
    }
    .swipeActions(edge: .leading) {
      Button {
        store.setPinned(id: note.id, !note.isPinned)
      } label: {
        Label {
          note.isPinned ? Text("Unpin", tableName: "Notes") : Text("Pin", tableName: "Notes")
        } icon: {
          Image(systemName: note.isPinned ? "pin.slash" : "pin")
        }
      }
      .tint(.orange)
    }
    .swipeActions(edge: .trailing) {
      Button(role: .destructive) {
        store.remove(id: note.id)
      } label: {
        Label {
          Text("Delete", tableName: "Notes")
        } icon: {
          Image(systemName: "trash")
        }
      }
    }
  }

  @ViewBuilder private var emptyState: some View {
    if query.isEmpty {
      ContentUnavailableView {
        Label {
          Text("No notes yet", tableName: "Notes")
        } icon: {
          Image(systemName: "note.text")
        }
      } description: {
        Group {
          Text("Write down what you want to keep. Pin a note to show it on Today.", tableName: "Notes")
        }
        .foregroundStyle(Color.secondaryText)
      }
    } else {
      // Not the system's search result view: its grey text is not Kitbag's secondary colour.
      ContentUnavailableView {
        Label {
          Text("No notes found", tableName: "Notes")
        } icon: {
          Image(systemName: "magnifyingglass")
        }
      } description: {
        Group {
          Text("Nothing matches “\(query)”. Try another word.", tableName: "Notes")
        }
        .foregroundStyle(Color.secondaryText)
      }
    }
  }

  @ViewBuilder private var notices: some View {
    if store.setAsideUnreadableFile {
      Text(
        "The saved notes could not be read. They were kept as a separate file and a new list was started.",
        tableName: "Notes"
      )
      .font(.footnote)
      .listRowBackground(Color.yellow.opacity(0.25))
    }
    if store.saveFailed {
      Text("The notes could not be saved.", tableName: "Notes")
        .font(.footnote)
        .listRowBackground(Color.yellow.opacity(0.25))
    }
  }

  private var newNoteButton: some View {
    Button {
      query = ""
      selected = store.create().id
    } label: {
      Image(systemName: "square.and.pencil")
        .font(.system(size: 22, weight: .semibold))
        .foregroundStyle(.white)
        .frame(width: 56, height: 56)
        .background(Color.accentColor, in: Circle())
        .shadow(color: .black.opacity(0.2), radius: 8, y: 3)
    }
    .accessibilityLabel(Text("New note", tableName: "Notes"))
    .padding(20)
    .padding(.bottom, 44)
  }
}

/// A note in a list: its title, the start of its text, when it changed, and a pin if it is pinned.
struct NoteRow: View {
  @Environment(TimetableStore.self) private var timetable
  @Environment(\.dynamicTypeSize) private var typeSize
  let note: Note

  var body: some View {
    let course = note.courseID.flatMap { timetable.course(id: $0) }
    VStack(alignment: .leading, spacing: 3) {
      HStack {
        Text(note.title.isEmpty ? L10n.string("New note", table: "Notes") : note.title)
          .font(.headline)
          .lineLimit(typeSize.isAccessibilitySize ? 3 : 1)
        if note.isPinned {
          Image(systemName: "pin.fill").font(.caption).foregroundStyle(Color.textOrange)
        }
        if !note.attachments.isEmpty {
          Label("\(note.attachments.count)", systemImage: "paperclip")
            .font(.caption)
            .foregroundStyle(Color.secondaryText)
            .accessibilityLabel(Text("\(note.attachments.count) attachments", tableName: "Notes"))
        }
      }
      if !note.preview.isEmpty {
        Text(note.preview).font(.subheadline).foregroundStyle(Color.secondaryText).lineLimit(2)
      }
      HStack(spacing: 6) {
        Text(note.modifiedAt, format: .dateTime.month(.abbreviated).day().hour().minute())
        if let course {
          Circle().fill(course.color.blockColor).frame(width: 9, height: 9)
            .overlay(Circle().stroke(Color.primary.opacity(0.25), lineWidth: 0.5))
          Text(course.code)
        }
      }
      .font(.caption)
      .foregroundStyle(Color.secondaryText)
    }
    .padding(.vertical, 2)
  }
}

/// How the list of notes looks, the same beside the editor and under it.
private struct ListChrome: ViewModifier {
  func body(content: Content) -> some View {
    content
      .listStyle(.insetGrouped)
      .scrollContentBackground(.hidden)
      .themedScreen()
      .contentMargins(.bottom, 80, for: .scrollContent)
  }
}

/// The text of one note, with its photos and files. It saves as you type, and an empty note is dropped when you leave.
struct NoteEditor: View {
  @Environment(NoteStore.self) private var store
  @Environment(TimetableStore.self) private var timetable
  @Environment(\.dismiss) private var dismiss
  @Environment(\.detailWidth) private var detailWidth

  let noteID: UUID

  @State private var text = ""
  @State private var confirmingDelete = false
  @State private var showingPhotos = false
  @State private var showingFiles = false
  @State private var pickedPhotos: [PhotosPickerItem] = []
  @State private var preview: URL?
  @State private var attachFailed = false

  var body: some View {
    let note = store.book.note(id: noteID)
    VStack(spacing: 0) {
      MarkdownEditor(
        text: $text, autofocus: note?.body.isEmpty ?? false,
        onPhoto: { showingPhotos = true }, onFile: { showingFiles = true }
      )
      if let note, !note.attachments.isEmpty {
        Divider()
        AttachmentStrip(noteID: noteID, attachments: note.attachments, preview: $preview)
      }
    }
    .themedScreen()
    .navigationBarTitleDisplayMode(.inline)
    .toolbar {
      ToolbarItemGroup(placement: detailWidth.hasTwoPanes ? .topBarTrailing : .bottomBar) {
        Button {
          store.setPinned(id: noteID, !(note?.isPinned ?? false))
        } label: {
          Image(systemName: note?.isPinned == true ? "pin.slash" : "pin")
        }
        .accessibilityLabel(
          note?.isPinned == true ? Text("Unpin", tableName: "Notes") : Text("Pin", tableName: "Notes"))
        courseMenu(note: note)
        attachMenu
        ShareLink(item: text) { Image(systemName: "square.and.arrow.up") }
          .disabled(text.isEmpty)
        if !detailWidth.hasTwoPanes { Spacer() }
        Button(role: .destructive) {
          confirmingDelete = true
        } label: {
          Image(systemName: "trash")
        }
        .accessibilityLabel(Text("Delete", tableName: "Notes"))
      }
    }
    .confirmationDialog(
      Text("Delete this note?", tableName: "Notes"), isPresented: $confirmingDelete, titleVisibility: .visible
    ) {
      Button(role: .destructive) {
        store.remove(id: noteID)
        dismiss()
      } label: {
        Text("Delete", tableName: "Notes")
      }
    }
    .photosPicker(isPresented: $showingPhotos, selection: $pickedPhotos, maxSelectionCount: 10, matching: .images)
    .fileImporter(isPresented: $showingFiles, allowedContentTypes: [.item], allowsMultipleSelection: true) { result in
      attachFiles(result)
    }
    .quickLookPreview($preview)
    .alert(Text("Could not attach that.", tableName: "Notes"), isPresented: $attachFailed) {
      Button {
      } label: {
        Text("OK", tableName: "Notes")
      }
    }
    .onAppear { text = note?.body ?? "" }
    .onChange(of: text) { _, new in store.updateBody(id: noteID, new) }
    .onChange(of: pickedPhotos) { _, items in
      guard !items.isEmpty else { return }
      Task { await attachPhotos(items) }
    }
    .onDisappear { store.finish(id: noteID) }
  }

  private var attachMenu: some View {
    Menu {
      Button {
        showingPhotos = true
      } label: {
        Label {
          Text("Add a photo", tableName: "Notes")
        } icon: {
          Image(systemName: "photo")
        }
      }
      Button {
        showingFiles = true
      } label: {
        Label {
          Text("Attach a file", tableName: "Notes")
        } icon: {
          Image(systemName: "paperclip")
        }
      }
    } label: {
      Image(systemName: "paperclip")
    }
    .accessibilityLabel(Text("Attach", tableName: "Notes"))
  }

  private func attachPhotos(_ items: [PhotosPickerItem]) async {
    pickedPhotos = []
    let formatter = DateFormatter()
    formatter.locale = Locale(identifier: "en_US_POSIX")
    formatter.dateFormat = "yyyy-MM-dd HH.mm.ss"
    let stamp = formatter.string(from: Date())
    for (offset, item) in items.enumerated() {
      guard let data = try? await item.loadTransferable(type: Data.self) else {
        attachFailed = true
        continue
      }
      let ext = item.supportedContentTypes.first?.preferredFilenameExtension ?? "jpg"
      let suffix = items.count > 1 ? " (\(offset + 1))" : ""
      do {
        try store.attach(data: data, name: "Photo \(stamp)\(suffix).\(ext)", to: noteID)
      } catch {
        attachFailed = true
      }
    }
  }

  private func attachFiles(_ result: Result<[URL], Error>) {
    guard case .success(let urls) = result else {
      if case .failure = result { attachFailed = true }
      return
    }
    for url in urls {
      let scoped = url.startAccessingSecurityScopedResource()
      defer { if scoped { url.stopAccessingSecurityScopedResource() } }
      do {
        try store.attach(fileAt: url, to: noteID)
      } catch {
        attachFailed = true
      }
    }
  }

  private func courseMenu(note: Note?) -> some View {
    Menu {
      Button {
        store.setCourse(id: noteID, nil)
      } label: {
        Text("No course", tableName: "Notes")
      }
      ForEach(timetable.timetable.courses) { course in
        Button {
          store.setCourse(id: noteID, course.id)
        } label: {
          if note?.courseID == course.id {
            Label(course.code, systemImage: "checkmark")
          } else {
            Text(course.code)
          }
        }
      }
    } label: {
      Image(systemName: "tag")
    }
    .accessibilityLabel(Text("Course", tableName: "Notes"))
  }
}
