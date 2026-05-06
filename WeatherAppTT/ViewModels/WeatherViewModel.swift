//
//  WeatherViewModel.swift
//  WeatherAppTT
//
//  Created by Timothy Terrance on 5/4/26.
//

import Foundation
import Combine

class WeatherViewModel: ObservableObject {
    
    @Published var searchText: String = ""
    @Published var cityName: String = ""
    @Published var tempText: String = ""
    @Published var windText: String = ""
    @Published var timeText: String = ""
    
    @Published var isLoading: Bool = false
    @Published var errorMessage: String = ""
    
    private let weatherService = WeatherService()
    
    func searchWeather() {
        self.errorMessage = ""
        self.isLoading = true
        
        let trimmedText: String = self.searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        
        if trimmedText.isEmpty {
            self.errorMessage = "Please search a city before calling the api"
            self.isLoading = false
            return
        }
        
        Task {
            do {
                let weather = try await weatherService.fetchCurrentWeather(cityName: trimmedText)
                
                self.cityName = trimmedText
                self.tempText = "\(weather.temperature)°"
                self.windText = "\(weather.windspeed) mph"
                self.timeText = weather.time
                self.isLoading = false
            } catch {
                self.errorMessage = "Could not load weather."
                self.isLoading = false
            }
        }
    }
    
}
