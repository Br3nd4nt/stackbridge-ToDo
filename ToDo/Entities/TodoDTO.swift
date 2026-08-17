//
//  TodoDTO.swift
//  ToDo
//
//  Created by br3nd4nt on 17.08.2026.
//

import Foundation

/// Data Transfer Object for list of todos from API
nonisolated
struct TodoListResponseDTO: Codable {
    let todos: [TodoDTO]
    let total: Int
    let skip: Int
    let limit: Int
}

/// Data Transfer Object for a single todo from API
struct TodoDTO: Codable {
    let id: Int
    let todo: String
    let completed: Bool
    let userId: Int

    /// Converts API DTO to TaskItem domain model
    func toDomain() -> TaskItem {
        TaskItem(
            id: UUID(),
            title: todo,
            taskDescription: nil,
            createdAt: Date(),
            isCompleted: completed
        )
    }
}
