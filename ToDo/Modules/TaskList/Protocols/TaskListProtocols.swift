//
//  TaskListProtocols.swift
//  ToDo
//
//  Created by br3nd4nt on 17.08.2026.
//

import UIKit

// MARK: - View Protocol
protocol TaskListViewProtocol: AnyObject {
    var presenter: TaskListPresenterProtocol? { get set }

    // PRESENTER -> VIEW
    func showTasks(_ tasks: [TaskItem])
    func showError(message: String)
    func showLoading()
    func hideLoading()
    func updateTaskCount(_ countText: String)
}

// MARK: - Router Protocol
protocol TaskListRouterProtocol: AnyObject {
    static func createTaskListModule() -> UIViewController

    // PRESENTER -> ROUTER
    func presentTaskDetailScreen(from view: TaskListViewProtocol?, task: TaskItem, delegate: TaskDetailDelegate?)
    func presentCreateTaskScreen(from view: TaskListViewProtocol?, delegate: TaskDetailDelegate?)
}

// MARK: - Presenter Protocol
protocol TaskListPresenterProtocol: AnyObject {
    var view: TaskListViewProtocol? { get set }
    var interactor: TaskListInteractorInputProtocol? { get set }
    var router: TaskListRouterProtocol? { get set }

    // VIEW -> PRESENTER
    func viewDidLoad()
    func viewWillAppear()
    func didSelectTask(_ task: TaskItem)
    func didTapAddTask()
    func didToggleCompleteTask(_ task: TaskItem)
    func didDeleteTask(_ task: TaskItem)
    func didSearch(query: String)
    func didRefresh()
}

// MARK: - Interactor Input Protocol
protocol TaskListInteractorInputProtocol: AnyObject {
    var presenter: TaskListInteractorOutputProtocol? { get set }
    var localDataManager: TaskListLocalDataManagerInputProtocol? { get set }
    var remoteDataManager: TaskListRemoteDataManagerInputProtocol? { get set }

    // PRESENTER -> INTERACTOR
    func fetchTasks()
    func searchTasks(query: String)
    func toggleTaskCompletion(task: TaskItem)
    func deleteTask(task: TaskItem)
    func saveTask(_ task: TaskItem)
}

// MARK: - Interactor Output Protocol
protocol TaskListInteractorOutputProtocol: AnyObject {
    // INTERACTOR -> PRESENTER
    func didFetchTasks(_ tasks: [TaskItem])
    func didFailToFetchTasks(with error: Error)
    func didUpdateTask(_ task: TaskItem)
    func didDeleteTask(id: UUID)
    func didFailToPerformOperation(with error: Error)
}

// MARK: - Local DataManager Protocol
protocol TaskListLocalDataManagerInputProtocol: AnyObject {
    func fetchTasks(completion: @escaping (Result<[TaskItem], Error>) -> Void)
    func searchTasks(query: String, completion: @escaping (Result<[TaskItem], Error>) -> Void)
    func saveTasks(_ tasks: [TaskItem], completion: @escaping (Result<[TaskItem], Error>) -> Void)
    func saveTask(_ task: TaskItem, completion: @escaping (Result<TaskItem, Error>) -> Void)
    func toggleTaskCompletion(id: UUID, completion: @escaping (Result<TaskItem, Error>) -> Void)
    func deleteTask(id: UUID, completion: @escaping (Result<Void, Error>) -> Void)
    func countTasks(completion: @escaping (Int) -> Void)
}

// MARK: - Remote DataManager Protocol
protocol TaskListRemoteDataManagerInputProtocol: AnyObject {
    var remoteRequestHandler: TaskListRemoteDataManagerOutputProtocol? { get set }

    // INTERACTOR -> REMOTE DATA MANAGER
    func fetchRemoteTodos()
}

// MARK: - Remote DataManager Output Protocol
protocol TaskListRemoteDataManagerOutputProtocol: AnyObject {
    // REMOTE DATA MANAGER -> INTERACTOR
    func onTodosFetched(_ dtos: [TodoDTO])
    func onError(_ error: NetworkError)
}

// MARK: - Task Detail Delegate
protocol TaskDetailDelegate: AnyObject {
    func didSaveTask(_ task: TaskItem)
    func didDeleteTask(id: UUID)
}
