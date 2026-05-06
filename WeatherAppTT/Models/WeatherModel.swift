//
//  WeatherModel.swift
//  WeatherAppTT
//
//  Created by Timothy Terrance on 5/4/26.
//

import Foundation

// API #1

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

// API #2
// MARK: Weather -> (Latitude/Longitude) -> Current Weather
struct CurrentWeather: Codable {
    let temperature: Double
    let windspeed: Double
    let winddirection: Double
    let weathercode: Int
    let is_day: Int
    let time: String
    
}

struct ForecastResponse: Codable {
    let current_weather: CurrentWeather
}

// call API
// APP --> API --> Returns JSON of data

// APP(SWIFT) -> API(JSON) -> PARSE JSON INTO A MODEL
