//
//  TaskListPresenter.swift
//  ToDo
//
//  Created by br3nd4nt on 17.08.2026.
//

import Foundation

final class TaskListPresenter: TaskListPresenterProtocol {
    // MARK: - Properties
    weak var view: TaskListViewProtocol?
    var interactor: TaskListInteractorInputProtocol?
    var router: TaskListRouterProtocol?

    private(set) var tasks: [TaskItem] = []
    private var currentSearchQuery = ""

    // MARK: - Initializer
    init(
        view: TaskListViewProtocol? = nil,
        interactor: TaskListInteractorInputProtocol? = nil,
        router: TaskListRouterProtocol? = nil
    ) {
        self.view = view
        self.interactor = interactor
        self.router = router
    }

    // MARK: - TaskListPresenterProtocol
    func viewDidLoad() {
        view?.showLoading()
        interactor?.fetchTasks()
    }

    func viewWillAppear() {
        if currentSearchQuery.isEmpty {
            interactor?.fetchTasks()
        } else {
            interactor?.searchTasks(query: currentSearchQuery)
        }
    }

    func didSelectTask(_ task: TaskItem) {
        router?.presentTaskDetailScreen(from: view, task: task, delegate: self)
    }

    func didTapAddTask() {
        router?.presentCreateTaskScreen(from: view, delegate: self)
    }

    func didToggleCompleteTask(_ task: TaskItem) {
        interactor?.toggleTaskCompletion(task: task)
    }

    func didDeleteTask(_ task: TaskItem) {
        interactor?.deleteTask(task: task)
    }

    func didSearch(query: String) {
        currentSearchQuery = query
        if query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            interactor?.fetchTasks()
        } else {
            interactor?.searchTasks(query: query)
        }
    }

    func didRefresh() {
        if currentSearchQuery.isEmpty {
            interactor?.fetchTasks()
        } else {
            interactor?.searchTasks(query: currentSearchQuery)
        }
    }
}

// MARK: - TaskListInteractorOutputProtocol
extension TaskListPresenter: TaskListInteractorOutputProtocol {
    func didFetchTasks(_ tasks: [TaskItem]) {
        self.tasks = tasks
        view?.hideLoading()
        view?.showTasks(tasks)
        view?.updateTaskCount(String.localizedTasksCount(for: tasks.count))
    }

    func didFailToFetchTasks(with error: Error) {
        view?.hideLoading()
        view?.showError(message: error.localizedDescription)
    }

    func didUpdateTask(_ task: TaskItem) {
        if let index = tasks.firstIndex(where: { $0.id == task.id }) {
            tasks[index] = task
        } else {
            tasks.insert(task, at: 0)
        }
        view?.showTasks(tasks)
        view?.updateTaskCount(String.localizedTasksCount(for: tasks.count))
    }

    func didDeleteTask(id: UUID) {
        tasks.removeAll { $0.id == id }
        view?.showTasks(tasks)
        view?.updateTaskCount(String.localizedTasksCount(for: tasks.count))
    }

    func didFailToPerformOperation(with error: Error) {
        view?.showError(message: error.localizedDescription)
    }
}

// MARK: - TaskDetailDelegate
extension TaskListPresenter: TaskDetailDelegate {
    func didSaveTask(_ task: TaskItem) {
        didUpdateTask(task)
    }

    // didDeleteTask(id:) requirement is satisfied by the TaskListInteractorOutputProtocol conformance above.
}
