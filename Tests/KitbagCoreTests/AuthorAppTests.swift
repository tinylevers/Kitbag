import Testing

@testable import KitbagCore

@Suite("AuthorApp")
struct AuthorAppTests {
  @Test func noPageUntilTheAppIsLive() {
    let app = AuthorApp(id: "x", name: "X", storeID: nil)
    #expect(app.storeURL == nil)
    #expect(AuthorApp.live(in: [app]).isEmpty)
  }

  @Test func buildsTheStoreAddressFromANumber() {
    let app = AuthorApp(id: "x", name: "X", storeID: "1234567890")
    #expect(app.storeURL?.absoluteString == "https://apps.apple.com/app/id1234567890")
    #expect(AuthorApp.live(in: [app]) == [app])
  }

  @Test func refusesAnythingThatIsNotAPlainNumber() {
    for bad in ["", "id123", "12 34", "123/456", "１２３", "123?x=1"] {
      #expect(AuthorApp(id: "x", name: "X", storeID: bad).storeURL == nil, "\(bad)")
    }
  }

  @Test func nothingIsShownBeforeTheFirstSubmissions() {
    // When an app goes live, set its storeID in AuthorApp.all and update this test.
    #expect(AuthorApp.live(in: AuthorApp.all).isEmpty)
  }
}
