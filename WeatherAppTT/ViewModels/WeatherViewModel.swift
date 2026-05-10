//
//  WeatherViewModel.swift
//  WeatherAppTT
//
//  Created by Timothy Terrance on 5/4/26.
//

import Foundation
import Combine

@MainActor
class WeatherViewModel: ObservableObject {
    @Published var weatherByLocationID: [UUID: WeatherDisplay] = [:]
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?

    private let weatherService = WeatherService()
    private var refreshTask: Task<Void, Never>?

    deinit {
        refreshTask?.cancel()
    }

    func refreshWeather(for locations: [SavedLocation]) {
        refreshTask?.cancel()
        errorMessage = nil

        guard !locations.isEmpty else {
            weatherByLocationID = [:]
            isLoading = false
            return
        }

        isLoading = true

        let service = weatherService
        refreshTask = Task {
            do {
                var loadedWeather: [UUID: WeatherDisplay] = [:]

                // The app only stores up to four locations, so sequential requests stay simple and predictable.
                for location in locations {
                    try Task.checkCancellation()
                    let weather = try await service.fetchCurrentWeather(for: location)
                    loadedWeather[location.id] = weather
                }

                try Task.checkCancellation()
                weatherByLocationID = loadedWeather
                isLoading = false
            } catch {
                if Task.isCancelled {
                    return
                }

                errorMessage = (error as? LocalizedError)?.errorDescription ?? "Could not load weather. Please try again."
                isLoading = false
            }
        }
    }

    func weather(for location: SavedLocation) -> WeatherDisplay? {
        weatherByLocationID[location.id]
    }

    func refreshWeather(for location: SavedLocation) {
        refreshTask?.cancel()
        errorMessage = nil
        isLoading = true

        let service = weatherService
        refreshTask = Task {
            do {
                let weather = try await service.fetchCurrentWeather(for: location)
                try Task.checkCancellation()
                weatherByLocationID[location.id] = weather
                isLoading = false
            } catch {
                if Task.isCancelled {
                    return
                }

                errorMessage = (error as? LocalizedError)?.errorDescription ?? "Could not load weather. Please try again."
                isLoading = false
            }
        }
    }

    func formattedTemperature(_ value: Double) -> String {
        "\(value.formatted(.number.precision(.fractionLength(0))))°F"
    }

    func formattedDelta(_ value: Double) -> String {
        let sign = value > 0 ? "+" : ""
        return "\(sign)\(value.formatted(.number.precision(.fractionLength(1))))°F"
    }

    func formattedPercent(_ value: Double?) -> String {
        guard let value else {
            return "N/A"
        }

        let sign = value > 0 ? "+" : ""
        return "\(sign)\(value.formatted(.number.precision(.fractionLength(1))))%"
    }
}
