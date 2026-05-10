//
//  WeatherModel.swift
//  WeatherAppTT
//
//  Created by Timothy Terrance on 5/4/26.
//

import Foundation
import SwiftData

@Model
final class SavedLocation {
    @Attribute(.unique) var id: UUID
    var name: String
    var latitude: Double
    var longitude: Double
    var baselineTemp: Double
    var note: String?
    var createdAt: Date

    init(
        id: UUID = UUID(),
        name: String,
        latitude: Double,
        longitude: Double,
        baselineTemp: Double,
        note: String? = nil,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.latitude = latitude
        self.longitude = longitude
        self.baselineTemp = baselineTemp
        self.note = note
        self.createdAt = createdAt
    }
}

struct GeocodingResult: Codable {
    let id: Int?
    let name: String
    let latitude: Double
    let longitude: Double
    let country: String?
    let admin1: String?
    let timezone: String?
}

struct GeocodingResponse: Codable {
    let results: [GeocodingResult]?
}

struct ForecastResponse: Codable {
    let current: CurrentWeather
}

struct CurrentWeather: Codable {
    let time: String
    let temperature: Double
    let windSpeed: Double
    let weatherCode: Int

    enum CodingKeys: String, CodingKey {
        case time
        case temperature = "temperature_2m"
        case windSpeed = "wind_speed_10m"
        case weatherCode = "weather_code"
    }
}

struct WeatherDisplay: Identifiable {
    let id: UUID
    let locationName: String
    let temperature: Double
    let windSpeed: Double
    let weatherCode: Int
    let condition: String
    let time: String
    let baselineTemp: Double
    let note: String?

    var delta: Double {
        temperature - baselineTemp
    }

    var percentChange: Double? {
        guard baselineTemp != 0 else {
            return nil
        }

        return (delta / baselineTemp) * 100
    }

    var trendSymbol: String {
        if delta > 0 {
            return "arrow.up"
        } else if delta < 0 {
            return "arrow.down"
        }

        return "minus"
    }
}
