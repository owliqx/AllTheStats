//
//  AllTheStatsApp.swift
//  AllTheStats
//
//  Created by Robin Stahl on 25.11.26.
//

import SwiftUI
import SwiftData

@main
struct AllTheStatsApp: App {
    var body: some Scene {
        MenuBarExtra("AllTheStats",
                     systemImage: "chart.bar.fill") {
            MenuBarView()
        }
                     .menuBarExtraStyle(.window)
    }
}
