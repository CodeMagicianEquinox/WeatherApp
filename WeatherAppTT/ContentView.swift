//
//  ContentView.swift
//  WeatherAppTT
//
//  Created by Timothy Terrance on 5/4/26.
//

import SwiftData
import SwiftUI

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \SavedLocation.createdAt, order: .forward) private var savedLocations: [SavedLocation]
    @StateObject private var viewModel = WeatherViewModel()
    @State private var isShowingAddLocation = false
    @State private var editingLocation: SavedLocation?

    private let maxLocations = 4

    var body: some View {
        NavigationStack {
            Group {
                if savedLocations.isEmpty {
                    ContentUnavailableView(
                        "No Saved Locations",
                        systemImage: "mappin.and.ellipse",
                        description: Text("Add up to four locations and set a baseline temperature for each one.")
                    )
                } else {
                    List {
                        if viewModel.isLoading {
                            HStack {
                                ProgressView()
                                Text("Refreshing weather...")
                                    .foregroundStyle(.secondary)
                            }
                        }

                        if let errorMessage = viewModel.errorMessage {
                            Section {
                                VStack(alignment: .leading, spacing: 12) {
                                    Text(errorMessage)
                                        .foregroundStyle(.red)

                                    Button("Retry") {
                                        viewModel.refreshWeather(for: savedLocations)
                                    }
                                    .buttonStyle(.borderedProminent)
                                }
                                .padding(.vertical, 4)
                            }
                        }

                        Section("Saved Locations") {
                            ForEach(savedLocations) { location in
                                NavigationLink {
                                    LocationDetailView(
                                        location: location,
                                        weather: viewModel.weather(for: location),
                                        viewModel: viewModel
                                    )
                                } label: {
                                    LocationRowView(
                                        location: location,
                                        weather: viewModel.weather(for: location),
                                        viewModel: viewModel
                                    )
                                }
                                .swipeActions(edge: .leading) {
                                    Button {
                                        editingLocation = location
                                    } label: {
                                        Label("Edit", systemImage: "pencil")
                                    }
                                    .tint(.blue)
                                }
                            }
                            .onDelete(perform: deleteLocations)
                        }
                    }
                    .refreshable {
                        viewModel.refreshWeather(for: savedLocations)
                    }
                }
            }
            .navigationTitle("Weather Tracker")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        isShowingAddLocation = true
                    } label: {
                        Label("Add Location", systemImage: "plus")
                    }
                    .disabled(savedLocations.count >= maxLocations)
                }
            }
            .overlay(alignment: .bottom) {
                if savedLocations.count >= maxLocations {
                    Text("Maximum of 4 saved locations reached.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .padding(.bottom, 8)
                }
            }
            .sheet(isPresented: $isShowingAddLocation) {
                LocationEditorView(
                    title: "Add Location",
                    existingLocation: nil,
                    savedCount: savedLocations.count,
                    maxLocations: maxLocations
                ) { draft in
                    addLocation(from: draft)
                }
            }
            .sheet(item: $editingLocation) { location in
                LocationEditorView(
                    title: "Edit Location",
                    existingLocation: location,
                    savedCount: savedLocations.count,
                    maxLocations: maxLocations
                ) { draft in
                    update(location, from: draft)
                }
            }
            .onAppear {
                viewModel.refreshWeather(for: savedLocations)
            }
            .onChange(of: savedLocations.map(\.id)) {
                viewModel.refreshWeather(for: savedLocations)
            }
        }
    }

    private func addLocation(from draft: LocationDraft) {
        guard savedLocations.count < maxLocations else {
            return
        }

        let location = SavedLocation(
            name: draft.name,
            latitude: draft.latitude,
            longitude: draft.longitude,
            baselineTemp: draft.baselineTemp,
            note: draft.note
        )

        modelContext.insert(location)
        try? modelContext.save()
        viewModel.refreshWeather(for: savedLocations + [location])
    }

    private func update(_ location: SavedLocation, from draft: LocationDraft) {
        location.name = draft.name
        location.latitude = draft.latitude
        location.longitude = draft.longitude
        location.baselineTemp = draft.baselineTemp
        location.note = draft.note

        try? modelContext.save()
        viewModel.refreshWeather(for: savedLocations)
    }

    private func deleteLocations(at offsets: IndexSet) {
        let deletedIDs = Set(offsets.map { savedLocations[$0].id })

        for index in offsets {
            modelContext.delete(savedLocations[index])
        }

        try? modelContext.save()
        let remainingLocations = savedLocations.filter { !deletedIDs.contains($0.id) }
        viewModel.refreshWeather(for: remainingLocations)
    }
}

struct LocationRowView: View {
    let location: SavedLocation
    let weather: WeatherDisplay?
    @ObservedObject var viewModel: WeatherViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text(location.name)
                        .font(.headline)

                    Text("Baseline \(viewModel.formattedTemperature(location.baselineTemp))")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                if let weather {
                    VStack(alignment: .trailing, spacing: 3) {
                        Text(viewModel.formattedTemperature(weather.temperature))
                            .font(.title3)
                            .fontWeight(.semibold)

                        TrendLabel(weather: weather, viewModel: viewModel)
                    }
                } else {
                    Text("No data yet")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            if let weather {
                Text("\(weather.condition) • Wind \(weather.windSpeed.formatted(.number.precision(.fractionLength(0)))) mph")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}

struct LocationDetailView: View {
    let location: SavedLocation
    let weather: WeatherDisplay?
    @ObservedObject var viewModel: WeatherViewModel

    var body: some View {
        List {
            if let weather {
                Section(location.name) {
                    MetricRow(title: "Current temperature", value: viewModel.formattedTemperature(weather.temperature))
                    MetricRow(title: "Baseline temperature", value: viewModel.formattedTemperature(weather.baselineTemp))
                    MetricRow(title: "Delta", value: viewModel.formattedDelta(weather.delta))
                    MetricRow(title: "Percent change", value: viewModel.formattedPercent(weather.percentChange))
                    MetricRow(title: "Wind speed", value: "\(weather.windSpeed.formatted(.number.precision(.fractionLength(0)))) mph")
                    MetricRow(title: "Weather code", value: "\(weather.weatherCode) - \(weather.condition)")
                    MetricRow(title: "Updated", value: weather.time)
                }
            } else {
                ContentUnavailableView(
                    "No Weather Data",
                    systemImage: "cloud",
                    description: Text("Refresh to load the latest current weather.")
                )
            }

            if let note = location.note, !note.isEmpty {
                Section("Note") {
                    Text(note)
                }
            }
        }
        .navigationTitle(location.name)
        .toolbar {
            Button {
                viewModel.refreshWeather(for: location)
            } label: {
                Label("Refresh", systemImage: "arrow.clockwise")
            }
        }
    }
}

struct TrendLabel: View {
    let weather: WeatherDisplay
    @ObservedObject var viewModel: WeatherViewModel

    private var trendColor: Color {
        if weather.delta > 0 {
            return .red
        } else if weather.delta < 0 {
            return .blue
        }

        return .secondary
    }

    var body: some View {
        Label {
            Text("\(viewModel.formattedDelta(weather.delta)) (\(viewModel.formattedPercent(weather.percentChange)))")
        } icon: {
            Image(systemName: weather.trendSymbol)
        }
        .font(.caption)
        .foregroundStyle(trendColor)
    }
}

struct MetricRow: View {
    let title: String
    let value: String

    var body: some View {
        HStack {
            Text(title)
                .foregroundStyle(.secondary)

            Spacer()

            Text(value)
                .multilineTextAlignment(.trailing)
        }
    }
}

struct LocationDraft {
    let name: String
    let latitude: Double
    let longitude: Double
    let baselineTemp: Double
    let note: String?
}

struct LocationEditorView: View {
    let title: String
    let existingLocation: SavedLocation?
    let savedCount: Int
    let maxLocations: Int
    let onSave: (LocationDraft) -> Void

    @Environment(\.dismiss) private var dismiss
    @StateObject private var editor: LocationEditorViewModel

    init(
        title: String,
        existingLocation: SavedLocation?,
        savedCount: Int,
        maxLocations: Int,
        onSave: @escaping (LocationDraft) -> Void
    ) {
        self.title = title
        self.existingLocation = existingLocation
        self.savedCount = savedCount
        self.maxLocations = maxLocations
        self.onSave = onSave
        _editor = StateObject(wrappedValue: LocationEditorViewModel(location: existingLocation))
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Find Coordinates") {
                    HStack {
                        TextField("City name", text: $editor.searchText)
                            .textInputAutocapitalization(.words)
                            .submitLabel(.search)
                            .onSubmit {
                                editor.searchCoordinates()
                            }

                        Button {
                            editor.searchCoordinates()
                        } label: {
                            if editor.isSearching {
                                ProgressView()
                            } else {
                                Image(systemName: "magnifyingglass")
                            }
                        }
                        .disabled(editor.isSearching)
                    }

                    if let errorMessage = editor.errorMessage {
                        Text(errorMessage)
                            .font(.footnote)
                            .foregroundStyle(.red)
                    }
                }

                Section("Saved Location") {
                    TextField("Display name", text: $editor.name)
                    TextField("Latitude", text: $editor.latitudeText)
                        .keyboardType(.decimalPad)
                    TextField("Longitude", text: $editor.longitudeText)
                        .keyboardType(.numbersAndPunctuation)
                    TextField("Baseline temp (F)", text: $editor.baselineText)
                        .keyboardType(.numbersAndPunctuation)
                }

                Section("Optional Note") {
                    TextField("Example: Home, vacation spot, etc.", text: $editor.note, axis: .vertical)
                        .lineLimit(3, reservesSpace: true)
                }

                if existingLocation == nil && savedCount >= maxLocations {
                    Text("Delete a saved location before adding another one.")
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle(title)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        save()
                    }
                    .disabled(!editor.canSave || (existingLocation == nil && savedCount >= maxLocations))
                }
            }
        }
    }

    private func save() {
        guard
            let latitude = editor.latitude,
            let longitude = editor.longitude,
            let baselineTemp = editor.baselineTemp
        else {
            return
        }

        let draft = LocationDraft(
            name: editor.name.trimmingCharacters(in: .whitespacesAndNewlines),
            latitude: latitude,
            longitude: longitude,
            baselineTemp: baselineTemp,
            note: editor.trimmedNote
        )

        onSave(draft)
        dismiss()
    }
}

#Preview {
    ContentView()
        .modelContainer(for: SavedLocation.self, inMemory: true)
}
