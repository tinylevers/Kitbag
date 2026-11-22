import Testing

@testable import KitbagCore

@Suite("LegacyGuestData")
struct LegacyGuestDataTests {
  @Test func neverNamesAnythingKitbagOwns() {
    for key in LegacyGuestData.defaultsKeys {
      #expect(!key.hasPrefix("kitbag."), "\(key) looks like a Kitbag setting")
      #expect(!key.hasPrefix("weather."), "\(key) looks like a Kitbag setting")
    }
    for name in LegacyGuestData.applicationSupportFiles {
      // Kitbag's own data is in a folder of its own, never loose in Application Support.
      #expect(!name.contains("/"))
      #expect(name != "Kitbag")
    }
  }

  @Test func recognisesOnlyHeadwaysNotifications() {
    #expect(LegacyGuestData.isGuestNotification("headway.reminder.1234"))
    #expect(LegacyGuestData.isGuestNotification("headway.watch.late"))
    #expect(!LegacyGuestData.isGuestNotification("kitbag.deadline.abc.def"))
    #expect(!LegacyGuestData.isGuestNotification("kitbag.signing.3"))
    #expect(!LegacyGuestData.isGuestNotification("1E5A62A3-5A10-4C54-9B35-3CC50DC47E1D"))
  }

  @Test func leavesMantissasHistoryAlone() {
    #expect(!LegacyGuestData.applicationSupportFiles.contains("history.json"))
  }
}
