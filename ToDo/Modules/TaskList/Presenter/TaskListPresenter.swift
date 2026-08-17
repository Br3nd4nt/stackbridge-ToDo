//
//  TaskListPresenter.swift
//  ToDo
//

import Foundation

public final class TaskListPresenter: TaskListPresenterProtocol {
    // MARK: - Properties
    public weak var view: TaskListViewProtocol?
    public var interactor: TaskListInteractorInputProtocol?
    public var router: TaskListRouterProtocol?

    private(set) var tasks: [TaskItem] = []
    private var currentSearchQuery: String = ""

    // MARK: - Initializer
    public init(
        view: TaskListViewProtocol? = nil,
        interactor: TaskListInteractorInputProtocol? = nil,
        router: TaskListRouterProtocol? = nil
    ) {
        self.view = view
        self.interactor = interactor
        self.router = router
    }

    // MARK: - TaskListPresenterProtocol
    public func viewDidLoad() {
        view?.showLoading()
        interactor?.fetchTasks()
    }

    public func viewWillAppear() {
        if currentSearchQuery.isEmpty {
            interactor?.fetchTasks()
        } else {
            interactor?.searchTasks(query: currentSearchQuery)
        }
    }

    public func didSelectTask(_ task: TaskItem) {
        router?.presentTaskDetailScreen(from: view, task: task, delegate: self)
    }

    public func didTapAddTask() {
        router?.presentCreateTaskScreen(from: view, delegate: self)
    }

    public func didToggleCompleteTask(_ task: TaskItem) {
        interactor?.toggleTaskCompletion(task: task)
    }

    public func didDeleteTask(_ task: TaskItem) {
        interactor?.deleteTask(task: task)
    }

    public func didSearch(query: String) {
        currentSearchQuery = query
        if query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            interactor?.fetchTasks()
        } else {
            interactor?.searchTasks(query: query)
        }
    }

    public func didRefresh() {
        if currentSearchQuery.isEmpty {
            interactor?.fetchTasks()
        } else {
            interactor?.searchTasks(query: currentSearchQuery)
        }
    }
}

// MARK: - TaskListInteractorOutputProtocol
extension TaskListPresenter: TaskListInteractorOutputProtocol {
    public func didFetchTasks(_ tasks: [TaskItem]) {
        self.tasks = tasks
        view?.hideLoading()
        view?.showTasks(tasks)
        view?.updateTaskCount(String.localizedTasksCount(for: tasks.count))
    }

    public func didFailToFetchTasks(with error: Error) {
        view?.hideLoading()
        view?.showError(message: error.localizedDescription)
    }

    public func didUpdateTask(_ task: TaskItem) {
        if let index = tasks.firstIndex(where: { $0.id == task.id }) {
            tasks[index] = task
        } else {
            tasks.insert(task, at: 0)
        }
        view?.showTasks(tasks)
        view?.updateTaskCount(String.localizedTasksCount(for: tasks.count))
    }

    public func didDeleteTask(id: UUID) {
        tasks.removeAll(where: { $0.id == id })
        view?.showTasks(tasks)
        view?.updateTaskCount(String.localizedTasksCount(for: tasks.count))
    }

    public func didFailToPerformOperation(with error: Error) {
        view?.showError(message: error.localizedDescription)
    }
}

// MARK: - TaskDetailDelegate
extension TaskListPresenter: TaskDetailDelegate {
    public func didSaveTask(_ task: TaskItem) {
        didUpdateTask(task)
    }

    func didDeleteTaskDelegate(id: UUID) {
        didDeleteTask(id: id)
    }
}
