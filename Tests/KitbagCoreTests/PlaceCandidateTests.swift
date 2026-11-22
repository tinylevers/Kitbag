import Testing

@testable import KitbagCore

@Suite("PlaceCandidate")
struct PlaceCandidateTests {
  private func candidate(
    _ name: String?, locality: String? = nil, area: String? = nil, country: String? = nil, lat: Double = 43.07,
    lon: Double = -89.4
  ) -> PlaceCandidate {
    PlaceCandidate(
      name: name, locality: locality, administrativeArea: area, country: country, latitude: lat, longitude: lon)
  }

  @Test func aCityIsNamedAndLocatedByItsRegionAndCountry() throws {
    let place = try #require(
      Place.make(from: candidate("Madison", locality: "Madison", area: "WI", country: "United States")))
    #expect(place.name == "Madison")
    #expect(place.detail == "WI, United States")
    #expect(place.latitude == 43.07)
  }

  @Test func aCampusKeepsItsNameAndSaysWhichCityItIsIn() throws {
    let place = try #require(
      Place.make(
        from: candidate("University of Wisconsin–Madison", locality: "Madison", area: "WI", country: "United States")))
    #expect(place.name == "University of Wisconsin–Madison")
    #expect(place.detail == "Madison, WI, United States")
  }

  @Test func withoutANameTheCityIsUsed() throws {
    let place = try #require(Place.make(from: candidate(nil, locality: "Sendai", area: "Miyagi", country: "Japan")))
    #expect(place.name == "Sendai")
    #expect(place.detail == "Miyagi, Japan")
    let blank = try #require(Place.make(from: candidate("  ", locality: "Sendai")))
    #expect(blank.name == "Sendai")
  }

  @Test func anythingWithoutAUsableNameOrPositionIsDropped() {
    #expect(Place.make(from: candidate(nil)) == nil)
    #expect(Place.make(from: candidate("")) == nil)
    #expect(Place.make(from: candidate("X", lat: 91)) == nil)
    #expect(Place.make(from: candidate("X", lon: -181)) == nil)
    #expect(Place.make(from: candidate("X", lat: .nan)) == nil)
    #expect(Place.make(from: candidate("X", lon: .infinity)) == nil)
  }

  @Test func theSameRegionIsNotRepeatedInTheDetail() throws {
    let place = try #require(Place.make(from: candidate("Tokyo", locality: "Tokyo", area: "Tokyo", country: "Japan")))
    #expect(place.detail == "Japan")
  }

  @Test func listsKeepTheOrderAndDropRepeatsAndStopAtTheLimit() {
    let results = Place.results(
      from: [
        candidate("Madison", locality: "Madison", area: "WI", country: "US", lat: 43.07, lon: -89.40),
        candidate("Madison", locality: "Madison", area: "WI", country: "US", lat: 43.08, lon: -89.38),
        candidate("Madison", locality: "Madison", area: "AL", country: "US", lat: 34.7, lon: -86.7),
        candidate(nil),
        candidate("Madison", locality: "Madison", area: "WI", country: "United States", lat: 43.071, lon: -89.401),
        candidate("Madison Heights", locality: "Madison Heights", area: "MI", country: "US", lat: 42.5, lon: -83.1),
      ], limit: 3)
    #expect(results.map(\.name) == ["Madison", "Madison", "Madison Heights"])
    #expect(results.map(\.detail) == ["WI, US", "AL, US", "MI, US"])
  }
}
