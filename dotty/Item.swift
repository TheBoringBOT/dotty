//
//  Item.swift
//  dotty
//
//  Created by Gareth Richards on 2025-10-18.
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
