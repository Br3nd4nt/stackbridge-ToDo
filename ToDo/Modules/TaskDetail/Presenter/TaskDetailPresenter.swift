//
//  TaskDetailPresenter.swift
//  ToDo
//
//  Created by br3nd4nt on 17.08.2026.
//

import Foundation

final class TaskDetailPresenter: TaskDetailPresenterProtocol {
    // MARK: - Properties
    weak var view: TaskDetailViewProtocol?
    var interactor: TaskDetailInteractorInputProtocol?
    var router: TaskDetailRouterProtocol?
    weak var delegate: TaskDetailDelegate?

    private(set) var task: TaskItem?

    // MARK: - Initializer
    init(
        view: TaskDetailViewProtocol? = nil,
        interactor: TaskDetailInteractorInputProtocol? = nil,
        router: TaskDetailRouterProtocol? = nil,
        delegate: TaskDetailDelegate? = nil,
        task: TaskItem? = nil
    ) {
        self.view = view
        self.interactor = interactor
        self.router = router
        self.delegate = delegate
        self.task = task
    }

    // MARK: - TaskDetailPresenterProtocol
    func viewDidLoad() {
        if let task {
            view?.showTaskDetails(task)
            view?.setSaveButtonEnabled(true)
        } else {
            view?.setSaveButtonEnabled(false)
        }
    }

    func didChangeTitle(_ title: String) {
        let isValid = !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        view?.setSaveButtonEnabled(isValid)
    }

    func didTapSave(title: String, description: String?) {
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedTitle.isEmpty else {
            view?.showError(message: "Название задачи не может быть пустым")
            return
        }

        let trimmedDesc = description?.trimmingCharacters(in: .whitespacesAndNewlines)
        let finalDesc = (trimmedDesc?.isEmpty ?? true) ? nil : trimmedDesc

        let taskToSave = TaskItem(
            id: task?.id ?? UUID(),
            title: trimmedTitle,
            taskDescription: finalDesc,
            createdAt: task?.createdAt ?? Date(),
            isCompleted: task?.isCompleted ?? false
        )

        interactor?.saveTask(taskToSave)
    }

    func didTapCancel() {
        router?.navigateBack(from: view)
    }

    func didTapDelete() {
        if let id = task?.id {
            interactor?.deleteTask(id: id)
        } else {
            router?.navigateBack(from: view)
        }
    }
}

// MARK: - TaskDetailInteractorOutputProtocol
extension TaskDetailPresenter: TaskDetailInteractorOutputProtocol {
    func didSaveTask(_ task: TaskItem) {
        delegate?.didSaveTask(task)
        router?.navigateBack(from: view)
    }

    func didDeleteTask(id: UUID) {
        delegate?.didDeleteTask(id: id)
        router?.navigateBack(from: view)
    }

    func didFailToSaveTask(with error: Error) {
        view?.showError(message: error.localizedDescription)
    }

    func didFailToDeleteTask(with error: Error) {
        view?.showError(message: error.localizedDescription)
    }
}
