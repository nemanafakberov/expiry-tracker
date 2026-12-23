//
//  Product.swift
//  ExpiryTracker
//
//  Created by Manaf Akberov on 20.10.26.
//

import Foundation

nonisolated struct Product: Codable, Hashable {
    var id = UUID()
    var name: String
    var expiryDate: Date
}
