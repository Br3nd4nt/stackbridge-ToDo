//
//  TaskItem.swift
//  ToDo
//

import Foundation

/// Domain entity representing a ToDo task.
public struct TaskItem: Identifiable, Codable, Equatable, Hashable {
    // MARK: - Properties
    public let id: UUID
    public var title: String
    public var taskDescription: String?
    public var createdAt: Date
    public var isCompleted: Bool

    // MARK: - Initializer
    public init(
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
