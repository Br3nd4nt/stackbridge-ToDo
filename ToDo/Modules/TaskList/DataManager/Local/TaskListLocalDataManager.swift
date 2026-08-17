//
//  TaskListLocalDataManager.swift
//  ToDo
//
//  Created by br3nd4nt on 17.08.2026.
//

import Foundation

final class TaskListLocalDataManager: TaskListLocalDataManagerInputProtocol {
    // MARK: - Properties
    private let coreDataStore: CoreDataStoreProtocol

    // MARK: - Initializer
    init(coreDataStore: CoreDataStoreProtocol = CoreDataStore.shared) {
        self.coreDataStore = coreDataStore
    }

    // MARK: - Public Methods
    func fetchTasks(completion: @escaping (Result<[TaskItem], Error>) -> Void) {
        coreDataStore.fetchTasks(completion: completion)
    }

    func searchTasks(query: String, completion: @escaping (Result<[TaskItem], Error>) -> Void) {
        coreDataStore.searchTasks(query: query, completion: completion)
    }

    func saveTasks(_ tasks: [TaskItem], completion: @escaping (Result<[TaskItem], Error>) -> Void) {
        coreDataStore.saveTasks(tasks, completion: completion)
    }

    func saveTask(_ task: TaskItem, completion: @escaping (Result<TaskItem, Error>) -> Void) {
        coreDataStore.saveTask(task, completion: completion)
    }

    func toggleTaskCompletion(id: UUID, completion: @escaping (Result<TaskItem, Error>) -> Void) {
        coreDataStore.toggleTaskCompletion(id: id, completion: completion)
    }

    func deleteTask(id: UUID, completion: @escaping (Result<Void, Error>) -> Void) {
        coreDataStore.deleteTask(id: id, completion: completion)
    }

    func countTasks(completion: @escaping (Int) -> Void) {
        coreDataStore.countTasks(completion: completion)
    }
}
