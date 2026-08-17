//
//  TodoDTO.swift
//  ToDo
//

import Foundation

/// Data Transfer Object for list of todos from API
public struct TodoListResponseDTO: Codable {
    public let todos: [TodoDTO]
    public let total: Int
    public let skip: Int
    public let limit: Int

    public init(todos: [TodoDTO], total: Int, skip: Int, limit: Int) {
        self.todos = todos
        self.total = total
        self.skip = skip
        self.limit = limit
    }
}

/// Data Transfer Object for a single todo from API
public struct TodoDTO: Codable {
    public let id: Int
    public let todo: String
    public let completed: Bool
    public let userId: Int

    public init(id: Int, todo: String, completed: Bool, userId: Int) {
        self.id = id
        self.todo = todo
        self.completed = completed
        self.userId = userId
    }

    /// Converts API DTO to TaskItem domain model
    public func toDomain() -> TaskItem {
        TaskItem(
            id: UUID(),
            title: todo,
            taskDescription: nil,
            createdAt: Date(),
            isCompleted: completed
        )
    }
}
