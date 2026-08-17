//
//  CoreDataStoreTests.swift
//  ToDoTests
//
//  Created by br3nd4nt on 17.08.2026.
//

import Testing
@testable import ToDo
import Foundation

struct CoreDataStoreTests {
    let sut: CoreDataStore

    init() {
        let inMemoryStack = CoreDataStack(inMemory: true)
        sut = CoreDataStore(coreDataStack: inMemoryStack)
    }

    @Test("saveTask persists a task that can be fetched back")
    func saveAndFetch() async throws {
        let task = TaskItem(title: "Test Note", taskDescription: "Details here")

        let saved = try await withCheckedThrowingContinuation { continuation in
            sut.saveTask(task) { continuation.resume(with: $0) }
        }
        #expect(saved.title == "Test Note")

        let tasks = try await withCheckedThrowingContinuation { continuation in
            sut.fetchTasks { continuation.resume(with: $0) }
        }
        #expect(tasks.count == 1)
        #expect(tasks.first?.title == "Test Note")
        #expect(tasks.first?.taskDescription == "Details here")
    }

    @Test("searchTasks returns only the tasks matching the query")
    func searchTasks() async throws {
        let task1 = TaskItem(title: "Swift VIPER")
        let task2 = TaskItem(title: "Kotlin Compose")

        _ = try await withCheckedThrowingContinuation { continuation in
            sut.saveTasks([task1, task2]) { continuation.resume(with: $0) }
        }

        let found = try await withCheckedThrowingContinuation { continuation in
            sut.searchTasks(query: "VIPER") { continuation.resume(with: $0) }
        }
        #expect(found.count == 1)
        #expect(found.first?.title == "Swift VIPER")
    }

    @Test("toggleTaskCompletion inverts the completed state")
    func toggleTaskCompletion() async throws {
        let task = TaskItem(title: "Unfinished", isCompleted: false)

        _ = try await withCheckedThrowingContinuation { continuation in
            sut.saveTask(task) { continuation.resume(with: $0) }
        }

        let updated = try await withCheckedThrowingContinuation { continuation in
            sut.toggleTaskCompletion(id: task.id) { continuation.resume(with: $0) }
        }
        #expect(updated.isCompleted)
    }

    @Test("deleteTask removes the task from the store")
    func deleteTask() async throws {
        let task = TaskItem(title: "To Be Deleted")

        _ = try await withCheckedThrowingContinuation { continuation in
            sut.saveTask(task) { continuation.resume(with: $0) }
        }

        _ = try await withCheckedThrowingContinuation { continuation in
            sut.deleteTask(id: task.id) { continuation.resume(with: $0) }
        }

        let count = await withCheckedContinuation { continuation in
            sut.countTasks { continuation.resume(returning: $0) }
        }
        #expect(count == 0)
    }
}
