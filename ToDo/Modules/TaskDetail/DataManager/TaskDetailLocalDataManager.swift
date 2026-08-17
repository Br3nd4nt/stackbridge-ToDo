//
//  TaskDetailLocalDataManager.swift
//  ToDo
//

import Foundation

public final class TaskDetailLocalDataManager: TaskDetailLocalDataManagerInputProtocol {
    // MARK: - Properties
    private let coreDataStore: CoreDataStoreProtocol

    // MARK: - Initializer
    public init(coreDataStore: CoreDataStoreProtocol = CoreDataStore.shared) {
        self.coreDataStore = coreDataStore
    }

    // MARK: - Public Methods
    public func saveTask(_ task: TaskItem, completion: @escaping (Result<TaskItem, Error>) -> Void) {
        coreDataStore.saveTask(task, completion: completion)
    }

    public func deleteTask(id: UUID, completion: @escaping (Result<Void, Error>) -> Void) {
        coreDataStore.deleteTask(id: id, completion: completion)
    }
}
