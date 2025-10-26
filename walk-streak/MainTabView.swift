//
//  MainTabView.swift
//  walk-streak
//
//  Created by Simon Manzler on 10/26/25.
//

import SwiftUI
import HealthKit

struct MainTabView: View {
    let healthStore: HKHealthStore
    @State private var showSettings = false
    
    var body: some View {
        NavigationStack {
            TabView {
                HomeView(hkManager: HealthKitManager(healthStore: healthStore))
                    .tabItem {
                        Label("Home", systemImage: "figure.walk")
                    }
                
                HistoryView()
                    .tabItem {
                        Label("History", systemImage: "clock.arrow.circlepath")
                    }
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showSettings = true
                    } label: {
                        Image(systemName: "gearshape.fill")
                    }
                }
            }
            .sheet(isPresented: $showSettings) {
                SettingsView()
            }
        }
    }
}
