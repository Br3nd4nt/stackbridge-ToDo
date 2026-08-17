//
//  TaskItem.swift
//  ToDo
//
//  Created by br3nd4nt on 17.08.2026.
//

import Foundation

/// Domain entity representing a ToDo task.
struct TaskItem: Identifiable, Codable, Equatable, Hashable {
    // MARK: - Properties
    let id: UUID
    var title: String
    var taskDescription: String?
    var createdAt: Date
    var isCompleted: Bool

    // MARK: - Initializer
    init(
        id: UUID = UUID(),
        title: String,
        taskDescription: String? = nil,
        createdAt: Date = Date(),
        isCompleted: Bool = false
    ) {
        self.id = id
        self.title = title
        self.taskDescription = taskDescription
        self.createdAt = createdAt
        self.isCompleted = isCompleted
    }
}
