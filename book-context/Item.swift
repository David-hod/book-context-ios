//
//  Item.swift
//  book-context
//
//  Created by David Hodeffi on 08/09/2025.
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
