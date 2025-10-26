//
//  ContentView.swift
//  walk-streak
//
//  Created by Simon Manzler on 10/26/25.
//

import SwiftUI
import SwiftData
import SwiftUI
import HealthKit

struct HomeView: View {
    @StateObject var hkManager: HealthKitManager
    @State private var dailyGoal: Double = 10000
    
    var body: some View {
        VStack(spacing: 40) {
            Text("Today’s Steps")
                .font(.title)
            
            ZStack {
                Circle()
                    .stroke(lineWidth: 20)
                    .opacity(0.2)
                    .foregroundColor(.blue)
                
                Circle()
                    .trim(from: 0, to: min(hkManager.stepsToday / dailyGoal, 1.0))
                    .stroke(style: StrokeStyle(lineWidth: 20, lineCap: .round))
                    .foregroundColor(.blue)
                    .rotationEffect(.degrees(-90))
                    .animation(.easeOut, value: hkManager.stepsToday)
                
                Text("\(Int(hkManager.stepsToday))/\(Int(dailyGoal))")
                    .font(.title2)
                    .bold()
            }
            .frame(width: 200, height: 200)
        }
        .padding()
        .onAppear {
            hkManager.requestAuthorization { success in
                if success {
                    hkManager.fetchTodaySteps()
                }
            }
        }
    }
}

class MockHealthKitManager: HealthKitManager {
    override init(healthStore: HKHealthStore) {
        super.init(healthStore: healthStore)
        self.stepsToday = 7423
    }

    override func fetchTodaySteps() { /* do nothing */ }
    override func requestAuthorization(completion: @escaping (Bool) -> Void) { completion(true) }
}

#Preview {
    HomeView(hkManager: MockHealthKitManager(healthStore: HKHealthStore()))
}
