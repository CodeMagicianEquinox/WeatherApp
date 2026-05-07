//
//  WeatherModel.swift
//  WeatherAppTT
//
//  Created by Timothy Terrance on 5/4/26.
//

import Foundation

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
    let humidity: Int
    let windSpeed: Double
    let weatherCode: Int

    enum CodingKeys: String, CodingKey {
        case time
        case temperature = "temperature_2m"
        case humidity = "relative_humidity_2m"
        case windSpeed = "wind_speed_10m"
        case weatherCode = "weather_code"
    }
}

struct WeatherDisplay {
    let locationName: String
    let temperature: Double
    let humidity: Int
    let windSpeed: Double
    let condition: String
    let time: String
}
