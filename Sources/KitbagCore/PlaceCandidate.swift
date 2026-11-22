import Foundation

/// What a place search (Apple's `MKLocalSearch`, which the app calls) knows about one result, in plain values so that the
/// rules below are tested on the Mac with `swift test`.
public struct PlaceCandidate: Equatable, Sendable {
  public var name: String?
  public var locality: String?
  public var administrativeArea: String?
  public var country: String?
  public var latitude: Double
  public var longitude: Double

  public init(
    name: String?, locality: String? = nil, administrativeArea: String? = nil, country: String? = nil,
    latitude: Double, longitude: Double
  ) {
    self.name = name
    self.locality = locality
    self.administrativeArea = administrativeArea
    self.country = country
    self.latitude = latitude
    self.longitude = longitude
  }
}

extension Place {
  /// The place a search result stands for, or nil when it cannot be used for a forecast: no name at all, or coordinates that
  /// are not on the Earth. The name is the result's own (a city, a campus); the detail is what tells two of one name apart:
  /// the city it is in (when the name is not the city), the region and the country.
  public static func make(from candidate: PlaceCandidate) -> Place? {
    guard candidate.latitude.isFinite, candidate.longitude.isFinite, abs(candidate.latitude) <= 90,
      abs(candidate.longitude) <= 180
    else { return nil }
    let name = clean(candidate.name) ?? clean(candidate.locality)
    guard let name else { return nil }
    var parts: [String] = []
    for part in [candidate.locality, candidate.administrativeArea, candidate.country] {
      guard let part = clean(part), part != name, !parts.contains(part) else { continue }
      parts.append(part)
    }
    return Place(
      name: name, detail: parts.joined(separator: ", "), latitude: candidate.latitude, longitude: candidate.longitude)
  }

  /// The places for a list of results, in the order given, without two that are the same place (the same name and detail, or
  /// the same name within about a kilometre), and at most `limit`.
  public static func results(from candidates: [PlaceCandidate], limit: Int = 8) -> [Place] {
    var places: [Place] = []
    for candidate in candidates {
      guard let place = make(from: candidate) else { continue }
      let duplicate = places.contains {
        $0.name == place.name
          && ($0.detail == place.detail
            || (abs($0.latitude - place.latitude) < 0.01 && abs($0.longitude - place.longitude) < 0.01))
      }
      if !duplicate { places.append(place) }
      if places.count == limit { break }
    }
    return places
  }

  private static func clean(_ text: String?) -> String? {
    guard let trimmed = text?.trimmingCharacters(in: .whitespacesAndNewlines), !trimmed.isEmpty else { return nil }
    return trimmed
  }
}
