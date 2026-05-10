//
//  WeatherAppTTApp.swift
//  WeatherAppTT
//
//  Created by Timothy Terrance on 5/4/26.
//

import SwiftUI
import SwiftData

@main
struct WeatherAppTTApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: SavedLocation.self)
    }
}
