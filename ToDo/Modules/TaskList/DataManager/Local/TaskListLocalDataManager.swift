//
//  TaskListLocalDataManager.swift
//  ToDo
//

import Foundation

public final class TaskListLocalDataManager: TaskListLocalDataManagerInputProtocol {
    // MARK: - Properties
    private let coreDataStore: CoreDataStoreProtocol

    // MARK: - Initializer
    public init(coreDataStore: CoreDataStoreProtocol = CoreDataStore.shared) {
        self.coreDataStore = coreDataStore
    }

    // MARK: - Public Methods
    public func fetchTasks(completion: @escaping (Result<[TaskItem], Error>) -> Void) {
        coreDataStore.fetchTasks(completion: completion)
    }

    public func searchTasks(query: String, completion: @escaping (Result<[TaskItem], Error>) -> Void) {
        coreDataStore.searchTasks(query: query, completion: completion)
    }

    public func saveTasks(_ tasks: [TaskItem], completion: @escaping (Result<[TaskItem], Error>) -> Void) {
        coreDataStore.saveTasks(tasks, completion: completion)
    }

    public func saveTask(_ task: TaskItem, completion: @escaping (Result<TaskItem, Error>) -> Void) {
        coreDataStore.saveTask(task, completion: completion)
    }

    public func toggleTaskCompletion(id: UUID, completion: @escaping (Result<TaskItem, Error>) -> Void) {
        coreDataStore.toggleTaskCompletion(id: id, completion: completion)
    }

    public func deleteTask(id: UUID, completion: @escaping (Result<Void, Error>) -> Void) {
        coreDataStore.deleteTask(id: id, completion: completion)
    }

    public func countTasks(completion: @escaping (Int) -> Void) {
        coreDataStore.countTasks(completion: completion)
    }
}
