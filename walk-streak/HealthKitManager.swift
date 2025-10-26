//
//  HealthKitManager.swift
//  walk-streak
//
//  Created by Simon Manzler on 10/26/25.
//

import Foundation
import HealthKit
import SwiftUI
import Combine

struct DailyStepData: Identifiable {
    let id = UUID()
    let date: Date
    let steps: Double
}

class HealthKitManager: ObservableObject {
    private let healthStore: HKHealthStore
    private let stepType = HKQuantityType.quantityType(forIdentifier: .stepCount)!
    
    @Published var stepsToday: Double = 0
    
    init(healthStore: HKHealthStore) {
        self.healthStore = healthStore
    }
    
    func requestAuthorization(completion: @escaping (Bool) -> Void) {
        healthStore.requestAuthorization(toShare: [], read: [stepType]) { success, _ in
            DispatchQueue.main.async {
                completion(success)
            }
        }
    }
    
    func fetchTodaySteps() {
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: Date())
        let now = Date()
        
        let predicate = HKQuery.predicateForSamples(withStart: startOfDay, end: now)
        let query = HKStatisticsQuery(quantityType: stepType, quantitySamplePredicate: predicate, options: .cumulativeSum) { _, result, _ in
            DispatchQueue.main.async {
                self.stepsToday = result?.sumQuantity()?.doubleValue(for: HKUnit.count()) ?? 0
            }
        }
        
        healthStore.execute(query)
    }
    
    func fetchSteps(forLast numberOfDays: Int, completion: @escaping ([DailyStepData]) -> Void) {
        guard let stepType = HKQuantityType.quantityType(forIdentifier: .stepCount) else {
            completion([])
            return
        }
        
        let now = Date()
        let startDate = Calendar.current.date(byAdding: .day, value: -numberOfDays, to: now)!
        
        var interval = DateComponents()
        interval.day = 1
        
        let predicate = HKQuery.predicateForSamples(withStart: startDate, end: now, options: .strictStartDate)
        
        let query = HKStatisticsCollectionQuery(
            quantityType: stepType,
            quantitySamplePredicate: predicate,
            options: .cumulativeSum,
            anchorDate: Calendar.current.startOfDay(for: now),
            intervalComponents: interval
        )
        
        query.initialResultsHandler = { _, results, error in
            var dailyData: [DailyStepData] = []
            
            if let statsCollection = results {
                statsCollection.enumerateStatistics(from: startDate, to: now) { stats, _ in
                    let steps = stats.sumQuantity()?.doubleValue(for: .count()) ?? 0
                    dailyData.append(DailyStepData(date: stats.startDate, steps: Double(steps)))
                }
            }
            
            DispatchQueue.main.async {
                completion(dailyData)
            }
        }
        
        healthStore.execute(query)
    }
}
