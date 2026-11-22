import KitbagCore
import SwiftUI
import UserNotifications

@main
struct KitbagApp: App {
  @State private var timetable: TimetableStore
  @State private var deadlines: DeadlineStore
  @State private var notes = NoteStore()
  @State private var dataUse: DataUseStore
  @State private var weather: WeatherStore
  @State private var subscriptions: SubscriptionStore
  @State private var themes = ThemeStore()
  @State private var layout = LayoutStore()
  @State private var notificationPreferences: NotificationPreferencesStore
  @State private var gradeScales: GradeScaleStore
  @State private var backupFolder = BackupFolderStore()
  @Environment(\.scenePhase) private var scenePhase

  /// Wires up what a notification button needs. iOS can start Kitbag in the background only to carry out a button of a
  /// reminder (Done, Snooze), without any screen, so this cannot wait for a view to appear: the handler has to be in
  /// place, and the deadlines must know the terms and the preferences, before the app has finished launching.
  init() {
    // What is downloaded is counted and decided by one store, which watches the connection from the start.
    let dataUse = DataUseStore()
    let timetable = TimetableStore()
    let deadlines = DeadlineStore()
    let preferences = NotificationPreferencesStore()
    deadlines.courseCode = { [timetable] in timetable.course(id: $0)?.code }
    deadlines.library = { [timetable] in timetable.library }
    deadlines.preferences = { [preferences] in preferences.preferences }
    // The scales that terms and the GPA screen refer to by id are part of the person's own (see GradeScaleStore).
    let gradeScales = GradeScaleStore()
    gradeScales.terms = { [timetable] in timetable.terms }
    gradeScales.adoptInUse()
    _gradeScales = State(initialValue: gradeScales)
    _dataUse = State(initialValue: dataUse)
    _weather = State(initialValue: WeatherStore(dataUse: dataUse))
    _subscriptions = State(initialValue: SubscriptionStore(dataUse: dataUse))
    _timetable = State(initialValue: timetable)
    _deadlines = State(initialValue: deadlines)
    _notificationPreferences = State(initialValue: preferences)
    UNUserNotificationCenter.current().delegate = KitbagNotificationDelegate.shared
  }

  var body: some Scene {
    WindowGroup {
      LanguageRoot {
        ThemeRoot {
          KitbagRoot()
        }
      }
      .environment(timetable)
      .environment(deadlines)
      .environment(notes)
      .environment(weather)
      .environment(subscriptions)
      .environment(themes)
      .environment(layout)
      .environment(notificationPreferences)
      .environment(dataUse)
      .environment(gradeScales)
      .environment(backupFolder)
      .task { await LegacyGuestCleanup.removeOnce() }
      .task { deadlines.syncReminders() }
      .task { await weather.refresh() }
      .task { await subscriptions.refreshStale() }
      #if DEBUG
        .task { exportPDFIfAsked() }
        .task { backupIfAsked() }
        .task { importTimetableIfAsked() }
        .task { await backupFolderIfAsked() }
        .task { await weatherManualIfAsked() }
        .task { await weatherCancelTestIfAsked() }
        .task { await snoozeTestIfAsked() }
      #endif
      .task {
        deadlines.applyWidgetActions()
        WidgetBridge.sync(theme: themes.themeID)
      }
      .onChange(of: themes.themeID) { _, id in WidgetBridge.sync(theme: id) }
      .onChange(of: timetable.library) { _, _ in deadlines.syncReminders() }
      .onChange(of: notificationPreferences.preferences) { _, _ in deadlines.syncReminders() }
      .onChange(of: scenePhase) { _, phase in
        // The widgets read a copy of the data; bring it up to date when the app is left as well as when it is entered.
        // What a widget queued (a deadline ticked off) is applied first, so that the copy does not undo it.
        deadlines.applyWidgetActions()
        WidgetBridge.sync(theme: themes.themeID)
        if phase == .active {
          deadlines.syncReminders()
          Task { await weather.refresh() }
          Task { await subscriptions.refreshStale() }
        }
        // The automatic backup into the chosen folder, at most once a day (see BackupNaming.isDue).
        if phase == .active || phase == .background { Task { await backupFolder.backUpIfDue() } }
      }
    }
  }
}

#if DEBUG
  extension KitbagApp {
    /// For putting a timetable file on a phone from the Mac without touching it: copy the file into the app's folder with
    /// `devicectl device copy to`, then launch with `-kitbagImportTimetable <file name>` (a file in the app's Documents folder). Only in debug builds.
    @MainActor fileprivate func importTimetableIfAsked() {
      guard let name = UserDefaults.standard.string(forKey: "kitbagImportTimetable") else { return }
      _ = try? timetable.importFile(at: URL.documentsDirectory.appending(path: name))
      WidgetBridge.sync(theme: themes.themeID)
    }

    /// For trying the weather in manual mode without the settings screens: launch with `-kitbagWeatherManual YES` and the
    /// weather is updated only on request, on every kind of connection, for a place that is chosen if none is (Madison, a
    /// fixed test place). Only in debug builds.
    @MainActor fileprivate func weatherManualIfAsked() async {
      guard UserDefaults.standard.bool(forKey: "kitbagWeatherManual") else { return }
      dataUse.settings.weatherOnWiFi = .manual
      dataUse.settings.weatherOnMobile = .manual
      if weather.place == nil {
        await weather.choose(
          Place(name: "Madison", detail: "Wisconsin, United States", latitude: 43.073, longitude: -89.401))
      }
    }

    /// For checking the buttons of a deadline's notification without waiting for one: it delivers a notification built like a
    /// deadline's (with its category and the calendar's picture), takes what the phone says was delivered and puts it off the
    /// three ways the buttons do, then logs whether each snooze is waiting. Launch with `-kitbagSnoozeTest YES`. Only in debug
    /// builds.
    @MainActor fileprivate func snoozeTestIfAsked() async {
      guard UserDefaults.standard.bool(forKey: "kitbagSnoozeTest") else { return }
      let center = UNUserNotificationCenter.current()
      // One notification for each button, as in use: a button works on the one notification it was pressed on.
      for action in [DeadlineAction.snoozeTenMinutes, .snoozeHour, .remindTomorrow] {
        let deadlineID = UUID()
        let identifier = "kitbag.test.snooze.\(action.rawValue)"
        let content = UNMutableNotificationContent()
        content.title = "Snooze test"
        content.body = "Delivered with a picture, like a deadline's"
        content.sound = .default
        content.categoryIdentifier = ReminderScheduler.categoryID
        content.userInfo = ["deadlineID": deadlineID.uuidString, "morning": 540]
        content.attachments = [NotificationIcon.attachment(for: .calendar)].compactMap { $0 }
        try? await center.add(
          UNNotificationRequest(
            identifier: identifier, content: content,
            trigger: UNTimeIntervalNotificationTrigger(timeInterval: 2, repeats: false)))
        try? await Task.sleep(for: .seconds(4))
        let delivered = await center.deliveredNotifications().first { $0.request.identifier == identifier }
        guard let delivered else {
          NSLog("kitbag-test: snooze %@ not delivered", action.rawValue)
          continue
        }
        await ReminderScheduler().snooze(
          deadlineID, content: delivered.request.content, action: action, morning: TimeOfDay(minutes: 540))
        let pending = await center.pendingNotificationRequests().first {
          $0.identifier == ReminderScheduler.snoozePrefix + deadlineID.uuidString
        }
        NSLog(
          "kitbag-test: snooze %@ attachments=%d waiting=%@", action.rawValue,
          delivered.request.content.attachments.count, "\(pending != nil)")
      }
    }

    /// For checking that a cancelled refresh is not a failed one: SwiftUI cancels the task of a pull to refresh when the screen
    /// redraws, so this starts five refreshes and cancels each after 40 ms, then logs how each ended. Launch with
    /// `-kitbagWeatherCancelTest YES`. Only in debug builds.
    @MainActor fileprivate func weatherCancelTestIfAsked() async {
      guard UserDefaults.standard.bool(forKey: "kitbagWeatherCancelTest"), weather.place != nil else { return }
      try? await Task.sleep(for: .seconds(3))
      for round in 1...5 {
        let before = weather.forecast?.fetchedAt
        let task = Task { await weather.refresh(force: true) }
        try? await Task.sleep(for: .milliseconds(40))
        task.cancel()
        await task.value
        let updated = weather.forecast?.fetchedAt != before
        NSLog("kitbag-test: weather round %d phase=%@ updated=%@", round, "\(weather.phase)", "\(updated)")
        try? await Task.sleep(for: .seconds(1))
      }
    }

    /// For checking the backup folder without the picker: `-kitbagBackupFolder <name>` makes a folder of that name in the app's
    /// Documents, chooses it and backs up into it at once. Only in debug builds.
    @MainActor fileprivate func backupFolderIfAsked() async {
      guard let name = UserDefaults.standard.string(forKey: "kitbagBackupFolder") else { return }
      let url = URL.documentsDirectory.appending(path: name)
      try? FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
      backupFolder.choose(url)
      await backupFolder.backUpIfDue(force: true)
    }

    /// For checking backups from the command line: `-kitbagBackupTo <path>` writes a backup there, and
    /// `-kitbagRestoreFrom <path>` restores one. Only in debug builds.
    @MainActor fileprivate func backupIfAsked() {
      if let path = UserDefaults.standard.string(forKey: "kitbagBackupTo"),
        let file = try? BackupManager().makeTemporaryBackup()
      {
        try? FileManager.default.removeItem(atPath: path)
        try? FileManager.default.copyItem(at: file, to: URL(fileURLWithPath: path))
      }
      if let path = UserDefaults.standard.string(forKey: "kitbagRestoreFrom"),
        (try? BackupManager().restore(from: URL(fileURLWithPath: path))) != nil
      {
        timetable.reload()
        deadlines.reload()
        notes.reload()
        themes.reload()
        layout.reload()
        notificationPreferences.reload()
        dataUse.reload()
        gradeScales.reload()
        WidgetBridge.sync(theme: themes.themeID)
      }
    }

    /// For checking the PDF from the command line: launch with `-kitbagExportPDF <path>` and the current term's page is
    /// written there. Only in debug builds.
    @MainActor fileprivate func exportPDFIfAsked() {
      guard let path = UserDefaults.standard.string(forKey: "kitbagExportPDF") else { return }
      let term = timetable.timetable
      if let data = TimetablePDF.data(for: term, heading: term.pageHeading) {
        try? data.write(to: URL(fileURLWithPath: path))
      }
    }
  }
#endif
