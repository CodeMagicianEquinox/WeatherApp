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
    
    @Published var searchText: String = ""
    @Published var cityName: String = ""
    @Published var tempText: String = ""
    @Published var humidityText: String = ""
    @Published var windText: String = ""
    @Published var conditionText: String = ""
    @Published var timeText: String = ""
    
    @Published var isLoading: Bool = false
    @Published var errorMessage: String = ""
    
    private let weatherService = WeatherService()
    
    func searchWeather() {
        self.errorMessage = ""
        self.isLoading = true
        
        let trimmedText: String = self.searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        
        if trimmedText.isEmpty {
            self.errorMessage = "Please enter a city before searching."
            self.isLoading = false
            return
        }
        
        Task {
            do {
                let weather = try await weatherService.fetchCurrentWeather(cityName: trimmedText)
                
                self.cityName = weather.locationName
                self.tempText = "\(weather.temperature.formatted(.number.precision(.fractionLength(0))))°F"
                self.humidityText = "\(weather.humidity)%"
                self.windText = "\(weather.windSpeed.formatted(.number.precision(.fractionLength(0)))) mph"
                self.conditionText = weather.condition
                self.timeText = weather.time
                self.isLoading = false
            } catch {
                self.errorMessage = (error as? LocalizedError)?.errorDescription ?? "Could not load weather."
                self.isLoading = false
            }
        }
    }
    
}
