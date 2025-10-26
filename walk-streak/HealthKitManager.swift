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
}
