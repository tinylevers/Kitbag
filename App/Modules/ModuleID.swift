import KitbagCore
import SwiftUI

/// How a tool's icon is drawn: an SF Symbol in white on a coloured rounded square.
struct ModuleIcon {
  let symbol: String
  let color: Color
}

/// A tool to open, and where in it to start: the Today screen opens the calendar on a day, or the notes on a note.
struct ModuleRoute: Identifiable {
  let module: ModuleID
  var day: LocalDate?
  var noteID: UUID?

  init(_ module: ModuleID, day: LocalDate? = nil, noteID: UUID? = nil) {
    self.module = module
    self.day = day
    self.noteID = noteID
  }

  var id: String { "\(module.rawValue)|\(day?.text ?? "")|\(noteID?.uuidString ?? "")" }
}

/// The tools, in the order they appear.
enum ModuleID: String, CaseIterable, Identifiable {
  case timetable
  case calendar
  case notes
  case weather
  case gpa
  case settings

  var id: String { rawValue }

  var title: LocalizedStringResource {
    switch self {
    case .timetable: LocalizedStringResource("Timetable", table: "Shell")
    case .calendar: LocalizedStringResource("Calendar", table: "Shell")
    case .notes: LocalizedStringResource("Notes", table: "Shell")
    case .weather: LocalizedStringResource("Weather", table: "Shell")
    case .gpa: LocalizedStringResource("GPA", table: "Shell")
    case .settings: LocalizedStringResource("Settings", table: "Shell")
    }
  }

  var icon: ModuleIcon {
    switch self {
    case .timetable: ModuleIcon(symbol: "tablecells.fill", color: Color(red: 0.36, green: 0.34, blue: 0.84))
    case .calendar: ModuleIcon(symbol: "calendar", color: Color(red: 0.93, green: 0.31, blue: 0.30))
    case .notes: ModuleIcon(symbol: "note.text", color: Color(red: 0.96, green: 0.68, blue: 0.10))
    case .weather: ModuleIcon(symbol: "cloud.sun.fill", color: Color(red: 0.22, green: 0.52, blue: 0.95))
    case .gpa: ModuleIcon(symbol: "graduationcap.fill", color: Color(red: 0.16, green: 0.62, blue: 0.45))
    case .settings: ModuleIcon(symbol: "gearshape.fill", color: Color(red: 0.45, green: 0.47, blue: 0.53))
    }
  }

  /// The tool itself, shown full screen when its tile is tapped.
  @MainActor @ViewBuilder
  func content(route: ModuleRoute) -> some View {
    switch self {
    case .timetable: TimetableView()
    case .calendar: CalendarView(initialDay: route.day)
    case .notes: NotesView(initialNoteID: route.noteID)
    case .weather: WeatherView()
    case .gpa: GPAView()
    case .settings: SettingsView()
    }
  }
}
