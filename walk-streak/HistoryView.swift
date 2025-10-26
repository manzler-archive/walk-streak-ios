//
//  HistoryView.swift
//  walk-streak
//
//  Created by Simon Manzler on 10/26/25.
//

import SwiftUI

struct HistoryView: View {
    @State private var history: [DailyStepData] = []
    @State private var isLoading = true
    @StateObject var hkManager: HealthKitManager
    @AppStorage("dailyGoal") private var dailyGoal: Double = 10000
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            List {
                if isLoading {
                    ProgressView("Loading step history...")
                } else {
                    ForEach(history.reversed()) { day in
                        HStack {
                            Text(day.date, style: .date)
                            Spacer()
                            Text("\(day.steps) steps")
                                .fontWeight(.medium)
                            if day.steps >= dailyGoal {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.green)
                            }
                        }
                    }
                }
            }
            .navigationTitle("History")
            .onAppear {
                loadData()
            }
        }
    }
    
    private func loadData() {
        hkManager.fetchSteps(forLast: 14) { steps in
            history = steps
            isLoading = false
        }
    }
}
