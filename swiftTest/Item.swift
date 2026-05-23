//
//  Item.swift
//  swiftTest
//
//  Created by ByteDance on 2026/5/23.
//

import Foundation
import SwiftData

@Model
final class Item {
    var title: String
    var isCompleted: Bool
    var createdAt: Date
    var completedAt: Date?
    var dueDate: Date?
    var priority: Int

    init(
        title: String,
        isCompleted: Bool = false,
        createdAt: Date = .now,
        completedAt: Date? = nil,
        dueDate: Date? = nil,
        priority: Int = 1
    ) {
        self.title = title
        self.isCompleted = isCompleted
        self.createdAt = createdAt
        self.completedAt = completedAt
        self.dueDate = dueDate
        self.priority = priority
    }
}
