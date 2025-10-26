//
//  Item.swift
//  walk-streak
//
//  Created by Simon Manzler on 10/26/25.
//

import Foundation
import SwiftData

@Model
final class Item {
    var timestamp: Date
    
    init(timestamp: Date) {
        self.timestamp = timestamp
    }
}
