//
//  WeatherService.swift
//  WeatherAppTT
//
//  Created by Timothy Terrance on 5/4/26.
//

// This is the main function we will call from the ViewModel.
// It does TWO GET requests:
// 1) Geocoding: city name -> coordinates
// 2) Forecast: coordinates -> weather

import Foundation

// ERROR MENU
enum NetworkError: Error {
    case invalidURL
    case invalidResponse
    case badStatusCode(statusCode: Int)
    case noResults
}

final class WeatherService {

    // MARK: - Generic GET
    private func performGetRequest(url: URL) async throws -> Data {
        let session = URLSession.shared
        let (data, response) = try await session.data(from: url)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw NetworkError.invalidResponse
        }

        guard (200...299).contains(httpResponse.statusCode) else {
            throw NetworkError.badStatusCode(statusCode: httpResponse.statusCode)
        }

        return data
    }

    // MARK: - API #1: Geocoding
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

        let data = try await performGetRequest(url: url)
        let decoder = JSONDecoder()
        let response = try decoder.decode(GeocodingResponse.self, from: data)

        if let results = response.results, let first = results.first {
            return first
        }

        throw NetworkError.noResults
    }

    // MARK: - API #2: Forecast
    private func fetchWeather(latitude: Double, longitude: Double) async throws -> CurrentWeather {
        guard var urlComponents = URLComponents(string: "https://api.open-meteo.com/v1/forecast") else {
            throw NetworkError.invalidURL
        }

        urlComponents.queryItems = [
            URLQueryItem(name: "latitude", value: String(latitude)),
            URLQueryItem(name: "longitude", value: String(longitude)),
            URLQueryItem(name: "current_weather", value: "true"),
            URLQueryItem(name: "timezone", value: "auto")
        ]

        guard let url = urlComponents.url else {
            throw NetworkError.invalidURL
        }

        let data = try await performGetRequest(url: url)
        let decoder = JSONDecoder()
        let response = try decoder.decode(ForecastResponse.self, from: data)
        return response.current_weather
    }

    // MARK: - 
    func fetchCurrentWeather(cityName: String) async throws -> CurrentWeather {
        let geo = try await fetchCoordinates(city: cityName)
        let current = try await fetchWeather(latitude: geo.latitude, longitude: geo.longitude)
        return current
    }
}
