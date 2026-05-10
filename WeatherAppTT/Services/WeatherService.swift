//
//  WeatherService.swift
//  WeatherAppTT
//
//  Created by Timothy Terrance on 5/4/26.
//

import Foundation

enum NetworkError: LocalizedError {
    case invalidURL
    case invalidResponse
    case badStatusCode(statusCode: Int)
    case noResults
    case decodingFailed

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "The request URL was invalid."
        case .invalidResponse:
            return "The server returned an invalid response."
        case .badStatusCode(let statusCode):
            return "The API request failed with status code \(statusCode)."
        case .noResults:
            return "No matching location was found."
        case .decodingFailed:
            return "The weather data could not be decoded."
        }
    }
}

final class NetworkClient {
    func getData(from url: URL) async throws -> Data {
        let (data, response) = try await URLSession.shared.data(from: url)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw NetworkError.invalidResponse
        }

        guard (200...299).contains(httpResponse.statusCode) else {
            throw NetworkError.badStatusCode(statusCode: httpResponse.statusCode)
        }

        return data
    }
}

final class GeocodingService {
    private let networkClient: NetworkClient

    init(networkClient: NetworkClient = NetworkClient()) {
        self.networkClient = networkClient
    }

    func fetchCoordinates(city: String) async throws -> GeocodingResult {
        guard var urlComponents = URLComponents(string: "https://geocoding-api.open-meteo.com/v1/search") else {
            throw NetworkError.invalidURL
        }

        urlComponents.queryItems = [
            URLQueryItem(name: "name", value: city),
            URLQueryItem(name: "count", value: "1"),
            URLQueryItem(name: "language", value: "en"),
            URLQueryItem(name: "format", value: "json")
        ]

        guard let url = urlComponents.url else {
            throw NetworkError.invalidURL
        }

        let data = try await networkClient.getData(from: url)
        let response: GeocodingResponse = try decode(from: data, url: url)

        if let results = response.results, let first = results.first {
            return first
        }

        throw NetworkError.noResults
    }
}

final class WeatherForecastService {
    private let networkClient: NetworkClient

    init(networkClient: NetworkClient = NetworkClient()) {
        self.networkClient = networkClient
    }

    func fetchWeather(latitude: Double, longitude: Double) async throws -> CurrentWeather {
        guard var urlComponents = URLComponents(string: "https://api.open-meteo.com/v1/forecast") else {
            throw NetworkError.invalidURL
        }

        urlComponents.queryItems = [
            URLQueryItem(name: "latitude", value: String(latitude)),
            URLQueryItem(name: "longitude", value: String(longitude)),
            URLQueryItem(name: "current", value: "temperature_2m,wind_speed_10m,weather_code"),
            URLQueryItem(name: "temperature_unit", value: "fahrenheit"),
            URLQueryItem(name: "wind_speed_unit", value: "mph"),
            URLQueryItem(name: "timezone", value: "auto"),
            URLQueryItem(name: "forecast_days", value: "1")
        ]

        guard let url = urlComponents.url else {
            throw NetworkError.invalidURL
        }

        let data = try await networkClient.getData(from: url)
        let response: ForecastResponse = try decode(from: data, url: url)
        return response.current
    }
}

final class WeatherService {
    private let geocodingService: GeocodingService
    private let forecastService: WeatherForecastService

    init(
        geocodingService: GeocodingService = GeocodingService(),
        forecastService: WeatherForecastService = WeatherForecastService()
    ) {
        self.geocodingService = geocodingService
        self.forecastService = forecastService
    }

    func searchLocation(named cityName: String) async throws -> GeocodingResult {
        try await geocodingService.fetchCoordinates(city: cityName)
    }

    func fetchCurrentWeather(for location: SavedLocation) async throws -> WeatherDisplay {
        let weather = try await forecastService.fetchWeather(
            latitude: location.latitude,
            longitude: location.longitude
        )

        return WeatherDisplay(
            id: location.id,
            locationName: location.name,
            temperature: weather.temperature,
            windSpeed: weather.windSpeed,
            weatherCode: weather.weatherCode,
            condition: WeatherService.conditionDescription(for: weather.weatherCode),
            time: weather.time,
            baselineTemp: location.baselineTemp,
            note: location.note
        )
    }

    static func conditionDescription(for code: Int) -> String {
        switch code {
        case 0:
            return "Clear sky"
        case 1, 2, 3:
            return "Partly cloudy"
        case 45, 48:
            return "Fog"
        case 51, 53, 55, 56, 57:
            return "Drizzle"
        case 61, 63, 65, 66, 67:
            return "Rain"
        case 71, 73, 75, 77:
            return "Snow"
        case 80, 81, 82:
            return "Rain showers"
        case 85, 86:
            return "Snow showers"
        case 95, 96, 99:
            return "Thunderstorm"
        default:
            return "Unknown"
        }
    }
}

private func decode<T: Decodable>(_ type: T.Type = T.self, from data: Data, url: URL) throws -> T {
    do {
        return try JSONDecoder().decode(T.self, from: data)
    } catch {
        throw NetworkError.decodingFailed
    }
}
