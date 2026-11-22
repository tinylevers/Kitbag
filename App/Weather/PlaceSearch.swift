import KitbagCore
import MapKit

/// Finds a place by name with Apple's own search (MapKit). It needs no key and no permission, and Kitbag never learns where
/// the phone is: the text typed goes to Apple's Maps service through the system, and what comes back are places to pick from.
enum PlaceSearch {
  enum Failure: Error {
    /// The search could not be completed (no connection, or the service refused).
    case unavailable
  }

  /// The places for `query`, best match first. A search that finds nothing is an empty list, not a failure.
  static func search(_ query: String) async throws -> [Place] {
    let request = MKLocalSearch.Request()
    request.naturalLanguageQuery = query
    request.resultTypes = [.address, .pointOfInterest]
    do {
      let response = try await MKLocalSearch(request: request).start()
      return Place.results(from: response.mapItems.map(candidate))
    } catch let error as MKError where error.code == .placemarkNotFound {
      return []
    } catch is CancellationError {
      throw CancellationError()
    } catch {
      throw Failure.unavailable
    }
  }

  private static func candidate(_ item: MKMapItem) -> PlaceCandidate {
    let mark = item.placemark
    return PlaceCandidate(
      name: item.name, locality: mark.locality, administrativeArea: mark.administrativeArea, country: mark.country,
      latitude: mark.coordinate.latitude, longitude: mark.coordinate.longitude)
  }
}
