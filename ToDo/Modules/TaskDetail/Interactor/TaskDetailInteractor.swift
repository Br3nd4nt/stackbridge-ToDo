//
//  TaskDetailInteractor.swift
//  ToDo
//

import Foundation

public final class TaskDetailInteractor: TaskDetailInteractorInputProtocol {
    // MARK: - Properties
    public weak var presenter: TaskDetailInteractorOutputProtocol?
    public var localDataManager: TaskDetailLocalDataManagerInputProtocol?

    // MARK: - Initializer
    public init(localDataManager: TaskDetailLocalDataManagerInputProtocol? = nil) {
        self.localDataManager = localDataManager
    }

    // MARK: - TaskDetailInteractorInputProtocol
    public func saveTask(_ task: TaskItem) {
        localDataManager?.saveTask(task) { [weak self] result in
            guard let self = self else { return }
            switch result {
            case .success(let savedTask):
                self.presenter?.didSaveTask(savedTask)
            case .failure(let error):
                self.presenter?.didFailToSaveTask(with: error)
            }
        }
    }

    public func deleteTask(id: UUID) {
        localDataManager?.deleteTask(id: id) { [weak self] result in
            guard let self = self else { return }
            switch result {
            case .success:
                self.presenter?.didDeleteTask(id: id)
            case .failure(let error):
                self.presenter?.didFailToDeleteTask(with: error)
            }
        }
    }
}
