//
//  TaskDetailPresenter.swift
//  ToDo
//

import Foundation

public final class TaskDetailPresenter: TaskDetailPresenterProtocol {
    // MARK: - Properties
    public weak var view: TaskDetailViewProtocol?
    public var interactor: TaskDetailInteractorInputProtocol?
    public var router: TaskDetailRouterProtocol?
    public weak var delegate: TaskDetailDelegate?

    public private(set) var task: TaskItem?

    // MARK: - Initializer
    public init(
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
    public func viewDidLoad() {
        if let task = task {
            view?.showTaskDetails(task)
            view?.setSaveButtonEnabled(true)
        } else {
            view?.setSaveButtonEnabled(false)
        }
    }

    public func didChangeTitle(_ title: String) {
        let isValid = !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        view?.setSaveButtonEnabled(isValid)
    }

    public func didTapSave(title: String, description: String?) {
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

    public func didTapCancel() {
        router?.navigateBack(from: view)
    }

    public func didTapDelete() {
        if let id = task?.id {
            interactor?.deleteTask(id: id)
        } else {
            router?.navigateBack(from: view)
        }
    }
}

// MARK: - TaskDetailInteractorOutputProtocol
extension TaskDetailPresenter: TaskDetailInteractorOutputProtocol {
    public func didSaveTask(_ task: TaskItem) {
        delegate?.didSaveTask(task)
        router?.navigateBack(from: view)
    }

    public func didDeleteTask(id: UUID) {
        delegate?.didDeleteTask(id: id)
        router?.navigateBack(from: view)
    }

    public func didFailToSaveTask(with error: Error) {
        view?.showError(message: error.localizedDescription)
    }

    public func didFailToDeleteTask(with error: Error) {
        view?.showError(message: error.localizedDescription)
    }
}
