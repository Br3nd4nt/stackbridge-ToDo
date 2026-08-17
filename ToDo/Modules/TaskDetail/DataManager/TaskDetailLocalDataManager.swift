//
//  TaskDetailLocalDataManager.swift
//  ToDo
//
//  Created by br3nd4nt on 17.08.2026.
//

import Foundation

final class TaskDetailLocalDataManager: TaskDetailLocalDataManagerInputProtocol {
    // MARK: - Properties
    private let coreDataStore: CoreDataStoreProtocol

    // MARK: - Initializer
    init(coreDataStore: CoreDataStoreProtocol = CoreDataStore.shared) {
        self.coreDataStore = coreDataStore
    }

    // MARK: - Public Methods
    func saveTask(_ task: TaskItem, completion: @escaping (Result<TaskItem, Error>) -> Void) {
        coreDataStore.saveTask(task, completion: completion)
    }

    func deleteTask(id: UUID, completion: @escaping (Result<Void, Error>) -> Void) {
        coreDataStore.deleteTask(id: id, completion: completion)
    }
}
