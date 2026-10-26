import Foundation
import Testing

@testable import KitbagCore

struct GuestVersionRuleTests {
  private func system() -> NSMutableDictionary {
    ["CFBundleShortVersionString": "0.5.1", "CFBundleVersion": "11", "NSPrincipalClass": "Example"]
  }

  @Test func withoutAGuestTheSystemsOwnObjectIsReturned() {
    // The system writes to the dictionary it gets from the bundle; a copy or a Swift wrapper would crash it (see the type).
    let info = system()
    let result = GuestVersionRule.adjusted(info, version: nil, build: nil)
    #expect(result === info)
  }

  @Test func theVersionOfAGuestReplacesKitbagsInAMutableCopy() throws {
    let info = system()
    let result = try #require(GuestVersionRule.adjusted(info, version: "0.7.5", build: "11"))
    #expect(result !== info)
    #expect(result["CFBundleShortVersionString"] as? String == "0.7.5")
    #expect(result["CFBundleVersion"] as? String == "11")
    #expect(result["NSPrincipalClass"] as? String == "Example")
    #expect(result is NSMutableDictionary)
    // The original is not changed.
    #expect(info["CFBundleShortVersionString"] as? String == "0.5.1")
  }

  @Test func aMissingDictionaryStaysMissing() {
    #expect(GuestVersionRule.adjusted(nil, version: "1", build: "1") == nil)
    #expect(GuestVersionRule.adjusted(nil, version: nil, build: nil) == nil)
  }
}
