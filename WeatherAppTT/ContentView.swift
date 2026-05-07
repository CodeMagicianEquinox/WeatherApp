//
//  ContentView.swift
//  WeatherAppTT
//
//  Created by Timothy Terrance on 5/4/26.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = WeatherViewModel()

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                VStack(spacing: 12) {
                    Image(systemName: "cloud.sun.fill")
                        .font(.system(size: 64))
                        .foregroundStyle(.yellow, .blue)

                    Text("Weather App")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                }

                HStack {
                    TextField("Enter a city", text: $viewModel.searchText)
                        .textFieldStyle(.roundedBorder)
                        .textInputAutocapitalization(.words)
                        .submitLabel(.search)
                        .onSubmit {
                            viewModel.searchWeather()
                        }

                    Button {
                        viewModel.searchWeather()
                    } label: {
                        Image(systemName: "magnifyingglass")
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(viewModel.isLoading)
                }

                if viewModel.isLoading {
                    ProgressView("Loading weather...")
                } else if !viewModel.errorMessage.isEmpty {
                    Text(viewModel.errorMessage)
                        .foregroundStyle(.red)
                        .multilineTextAlignment(.center)
                } else if !viewModel.cityName.isEmpty {
                    VStack(spacing: 16) {
                        Text(viewModel.cityName)
                            .font(.title)
                            .fontWeight(.semibold)

                        Text(viewModel.tempText)
                            .font(.system(size: 72, weight: .thin))

                        Text(viewModel.conditionText)
                            .font(.title3)
                            .foregroundStyle(.secondary)

                        Grid(horizontalSpacing: 16, verticalSpacing: 16) {
                            GridRow {
                                WeatherInfoView(title: "Humidity", value: viewModel.humidityText)
                                WeatherInfoView(title: "Wind", value: viewModel.windText)
                            }

                            GridRow {
                                WeatherInfoView(title: "Updated", value: viewModel.timeText)
                                    .gridCellColumns(2)
                            }
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(.thinMaterial)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }

                Spacer()
            }
            .padding()
            .navigationTitle("Current Weather")
        }
    }
}

struct WeatherInfoView: View {
    let title: String
    let value: String

    var body: some View {
        VStack(spacing: 6) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)

            Text(value)
                .font(.headline)
        }
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    ContentView()
}
