//
//  LocationEditorViewModel.swift
//  WeatherAppTT
//
//  Created by Timothy Terrance on 5/4/26.
//

import Foundation
import Combine

@MainActor
final class LocationEditorViewModel: ObservableObject {
    @Published var searchText: String
    @Published var name: String
    @Published var latitudeText: String
    @Published var longitudeText: String
    @Published var baselineText: String
    @Published var note: String
    @Published var isSearching = false
    @Published var errorMessage: String?

    private let weatherService = WeatherService()
    private var searchTask: Task<Void, Never>?

    init(location: SavedLocation? = nil) {
        self.searchText = location?.name ?? ""
        self.name = location?.name ?? ""
        self.latitudeText = location.map { String($0.latitude) } ?? ""
        self.longitudeText = location.map { String($0.longitude) } ?? ""
        self.baselineText = location.map { String($0.baselineTemp) } ?? ""
        self.note = location?.note ?? ""
    }

    deinit {
        searchTask?.cancel()
    }

    var latitude: Double? {
        Double(latitudeText)
    }

    var longitude: Double? {
        Double(longitudeText)
    }

    var baselineTemp: Double? {
        Double(baselineText)
    }

    var trimmedNote: String? {
        let value = note.trimmingCharacters(in: .whitespacesAndNewlines)
        return value.isEmpty ? nil : value
    }

    var canSave: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        latitude != nil &&
        longitude != nil &&
        baselineTemp != nil
    }

    func searchCoordinates() {
        searchTask?.cancel()
        errorMessage = nil

        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else {
            errorMessage = "Enter a city name first."
            return
        }

        isSearching = true
        let service = weatherService

        searchTask = Task {
            do {
                let result = try await service.searchLocation(named: query)
                try Task.checkCancellation()

                name = result.displayName
                latitudeText = String(result.latitude)
                longitudeText = String(result.longitude)
                isSearching = false
            } catch {
                if Task.isCancelled {
                    return
                }

                errorMessage = (error as? LocalizedError)?.errorDescription ?? "Could not find that location."
                isSearching = false
            }
        }
    }
}

extension GeocodingResult {
    var displayName: String {
        [name, admin1, country]
            .compactMap { $0 }
            .joined(separator: ", ")
    }
}
