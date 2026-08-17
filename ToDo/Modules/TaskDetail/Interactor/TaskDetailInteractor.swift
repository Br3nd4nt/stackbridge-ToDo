//
//  TaskDetailInteractor.swift
//  ToDo
//
//  Created by br3nd4nt on 17.08.2026.
//

import Foundation

final class TaskDetailInteractor: TaskDetailInteractorInputProtocol {
    // MARK: - Properties
    weak var presenter: TaskDetailInteractorOutputProtocol?
    var localDataManager: TaskDetailLocalDataManagerInputProtocol?

    // MARK: - Initializer
    init(localDataManager: TaskDetailLocalDataManagerInputProtocol? = nil) {
        self.localDataManager = localDataManager
    }

    // MARK: - TaskDetailInteractorInputProtocol
    func saveTask(_ task: TaskItem) {
        localDataManager?.saveTask(task) { [weak self] result in
            guard let self else { return }
            switch result {
            case .success(let savedTask):
                self.presenter?.didSaveTask(savedTask)
            case .failure(let error):
                self.presenter?.didFailToSaveTask(with: error)
            }
        }
    }

    func deleteTask(id: UUID) {
        localDataManager?.deleteTask(id: id) { [weak self] result in
            guard let self else { return }
            switch result {
            case .success:
                self.presenter?.didDeleteTask(id: id)
            case .failure(let error):
                self.presenter?.didFailToDeleteTask(with: error)
            }
        }
    }
}
