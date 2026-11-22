import Testing

@testable import KitbagCore

@Suite("AuthorApp")
struct AuthorAppTests {
  private func app(store: String? = nil, scheme: String = "dev.kosuke.example") -> AuthorApp {
    AuthorApp(id: "x", name: "X", scheme: scheme, storeID: store)
  }

  @Test func noPageUntilTheAppIsLive() {
    #expect(app().storeURL == nil)
    #expect(AuthorApp.live(in: [app()]).isEmpty)
  }

  @Test func buildsTheStoreAddressFromANumber() {
    let live = app(store: "1234567890")
    #expect(live.storeURL?.absoluteString == "https://apps.apple.com/app/id1234567890")
    #expect(AuthorApp.live(in: [live]) == [live])
  }

  @Test func refusesAnythingThatIsNotAPlainNumber() {
    for bad in ["", "id123", "12 34", "123/456", "１２３", "123?x=1"] {
      #expect(app(store: bad).storeURL == nil, "\(bad)")
    }
  }

  @Test func opensTheAppByItsReverseDomainScheme() {
    #expect(app().openURL?.absoluteString == "dev.kosuke.example://")
    #expect(app().openURL?.scheme == "dev.kosuke.example")
  }

  @Test func refusesASchemeThatIsNotPlain() {
    for bad in ["", "1abc", "has space", "a://b", "a/b", "é.app", "a?b"] {
      #expect(app(scheme: bad).openURL == nil, "\(bad)")
    }
  }

  @Test func aTapOpensTheInstalledAppElseItsStorePageElseNothing() {
    let live = app(store: "42")
    #expect(live.action(installed: true) == .open(live.openURL!))
    #expect(live.action(installed: false) == .store(live.storeURL!))
    #expect(app().action(installed: false) == .nothing)
    // Installed, but the scheme is unusable and there is no page: nothing.
    #expect(app(scheme: "no way").action(installed: true) == .nothing)
  }

  @Test func theTwoFixedAppsAreTheOnlyOnesAndTheirSchemesAreReverseDomain() {
    #expect(AuthorApp.all.map(\.name) == ["Routeline", "Mantissa"])
    #expect(AuthorApp.querySchemes == ["dev.kosuke.routeline", "dev.kosuke.mantissa"])
    for app in AuthorApp.all { #expect(app.scheme.hasPrefix("dev.kosuke."), "\(app.scheme)") }
  }

  @Test func nothingIsShownBeforeTheFirstSubmissions() {
    // When an app goes live, set its storeID in AuthorApp.all and update this test.
    #expect(AuthorApp.live(in: AuthorApp.all).isEmpty)
  }
}
