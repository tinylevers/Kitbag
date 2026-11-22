import KitbagCore
import OSLog
import Observation
import SwiftUI

private let log = Logger(subsystem: "dev.kosuke.kitbag", category: "weather")

/// The weather for one place that the person chose, fetched from Open-Meteo and kept in a file so that the last forecast
/// shows at once. Kitbag never asks where the phone is.
@MainActor
@Observable
final class WeatherStore {
  enum Phase: Equatable {
    case idle
    case loading
    case failed
  }

  private(set) var forecast: Forecast?
  private(set) var phase: Phase = .idle
  /// The place that was chosen; nil until one is.
  private(set) var place: Place?

  private let cacheURL = AppFiles.url("weather-v3.json")
  private let defaults: UserDefaults
  private let session: URLSession
  private let dataUse: DataUseStore

  /// Why the forecast was not brought up to date by itself, when the choices about data kept it from being (shown on the
  /// weather screen, with how to update it anyway).
  private(set) var blocked: FetchBlock?
  /// The same for a search for a place.
  private(set) var searchBlocked: FetchBlock?
  /// True when the last search could not reach the service, which is not the same as finding nothing.
  private(set) var searchFailed = false

  /// The shortest a forecast is called fresh, whatever the rhythm.
  private let freshFor: TimeInterval = 15 * 60

  /// A session that keeps nothing on disk and always asks the server: a forecast must not come from an old answer.
  nonisolated static func makeSession() -> URLSession {
    let configuration = URLSessionConfiguration.ephemeral
    configuration.requestCachePolicy = .reloadIgnoringLocalAndRemoteCacheData
    configuration.timeoutIntervalForRequest = 20
    return URLSession(configuration: configuration)
  }

  init(dataUse: DataUseStore, defaults: UserDefaults = .standard, session: URLSession = WeatherStore.makeSession()) {
    self.defaults = defaults
    self.session = session
    self.dataUse = dataUse
    let saved = defaults.data(forKey: "weather.place").flatMap { try? JSONDecoder().decode(Place.self, from: $0) }
    let cached = (try? Data(contentsOf: cacheURL)).flatMap { try? JSONDecoder().decode(Forecast.self, from: $0) }
    // The first versions started with a fixed place and kept the last forecast: a phone that never chose a place keeps showing
    // the place of that forecast, instead of asking.
    place = saved ?? cached?.place
    // Before 0.8.0 a place could follow the phone's location; the last place it found is the one kept (`weather.place`).
    defaults.removeObject(forKey: "weather.followsLocation")
    if let cached, cached.place == place { forecast = cached }
  }

  // MARK: Fetching

  /// Fetches the forecast when the choices about data say it is time (see `DataUsePolicy`), or when asked (`force`: pulling
  /// the screen down, a button, a new place). A failure keeps the old forecast.
  func refresh(force: Bool = false) async {
    guard let place else { return }
    let last = forecast.flatMap { $0.place == place ? $0.fetchedAt : nil }
    switch dataUse.decide(.weather, byRequest: force, lastFetched: last) {
    case .tooSoon:
      return
    case .blocked(let reason):
      blocked = reason
      return
    case .fetch:
      blocked = nil
    }
    guard phase != .loading else {
      log.info("refresh skipped: one is already running")
      return
    }
    phase = .loading
    log.info("refresh started (force: \(force))")
    do {
      let (data, _) = try await dataUse.fetch(
        URLRequest(url: OpenMeteo.forecastURL(for: place)), source: .weather, session: session,
        survivesCancellation: true)
      let fetched = try OpenMeteo.decodeForecast(data, place: place, fetchedAt: Date())
      forecast = fetched
      phase = .idle
      if let encoded = try? JSONEncoder().encode(fetched) { try? AppFiles.write(encoded, to: cacheURL) }
      log.info("refresh done")
    } catch {
      let nsError = error as NSError
      log.error("refresh failed: \(nsError.domain) \(nsError.code) \(error.localizedDescription)")
      // Being cancelled (the app was closed under it) is not a failure of the service: the old forecast stays as it was.
      phase = (error is CancellationError || (error as? URLError)?.code == .cancelled) ? .idle : .failed
    }
  }

  /// The age of the forecast, for "Updated" text: old by the rhythm of the connection now (never, when updates are manual).
  var isStale: Bool {
    guard let forecast else { return true }
    let limit = max(dataUse.interval(.weather) ?? .infinity, freshFor)
    return Date().timeIntervalSince(forecast.fetchedAt) > limit
  }

  // MARK: Places

  func choose(_ chosen: Place) async {
    place = chosen
    forecast = nil
    persist()
    await refresh(force: true)
  }

  /// The places that match `query` (Apple's search, see `PlaceSearch`). The choices about data still apply: with "not on
  /// mobile data" a search waits for Wi-Fi. The search is made by the system, so what it costs is not counted.
  func search(_ query: String) async -> [Place] {
    if case .blocked(let reason) = dataUse.decide(.places, byRequest: true, lastFetched: nil) {
      searchBlocked = reason
      return []
    }
    searchBlocked = nil
    searchFailed = false
    do {
      return try await PlaceSearch.search(query)
    } catch {
      searchFailed = !(error is CancellationError)
      return []
    }
  }

  private func persist() {
    if let place, let data = try? JSONEncoder().encode(place) { defaults.set(data, forKey: "weather.place") }
  }
}
