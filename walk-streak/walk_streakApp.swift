//
//  walk_streakApp.swift
//  walk-streak
//
//  Created by Simon Manzler on 10/26/25.
//

import SwiftUI
import SwiftData
import HealthKit

@main
struct WalkStreakApp: App {
    let healthStore: HKHealthStore?
    let sharedModelContainer: ModelContainer
    
    init() {
        if HKHealthStore.isHealthDataAvailable() {
            healthStore = HKHealthStore()
        } else {
            healthStore = nil
        }
        
        let schema = Schema([Item.self])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        do {
            sharedModelContainer = try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }
    
    var body: some Scene {
        WindowGroup {
            if let healthStore = healthStore {
                MainTabView(healthStore: healthStore)
            } else {
                Text("HealthKit is not available on this device.")
                    .padding()
            }
        }
        .modelContainer(sharedModelContainer)
    }
}
