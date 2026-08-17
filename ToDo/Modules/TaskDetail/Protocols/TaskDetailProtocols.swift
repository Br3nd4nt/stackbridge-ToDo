//
//  TaskDetailProtocols.swift
//  ToDo
//

import UIKit

// MARK: - View Protocol
public protocol TaskDetailViewProtocol: AnyObject {
    var presenter: TaskDetailPresenterProtocol? { get set }

    // PRESENTER -> VIEW
    func showTaskDetails(_ task: TaskItem)
    func showError(message: String)
    func setSaveButtonEnabled(_ isEnabled: Bool)
}

// MARK: - Router Protocol
public protocol TaskDetailRouterProtocol: AnyObject {
    static func createTaskDetailModule(task: TaskItem?, delegate: TaskDetailDelegate?) -> UIViewController

    // PRESENTER -> ROUTER
    func navigateBack(from view: TaskDetailViewProtocol?)
}

// MARK: - Presenter Protocol
public protocol TaskDetailPresenterProtocol: AnyObject {
    var view: TaskDetailViewProtocol? { get set }
    var interactor: TaskDetailInteractorInputProtocol? { get set }
    var router: TaskDetailRouterProtocol? { get set }
    var delegate: TaskDetailDelegate? { get set }
    var task: TaskItem? { get }

    // VIEW -> PRESENTER
    func viewDidLoad()
    func didChangeTitle(_ title: String)
    func didTapSave(title: String, description: String?)
    func didTapCancel()
    func didTapDelete()
}

// MARK: - Interactor Input Protocol
public protocol TaskDetailInteractorInputProtocol: AnyObject {
    var presenter: TaskDetailInteractorOutputProtocol? { get set }
    var localDataManager: TaskDetailLocalDataManagerInputProtocol? { get set }

    // PRESENTER -> INTERACTOR
    func saveTask(_ task: TaskItem)
    func deleteTask(id: UUID)
}

// MARK: - Interactor Output Protocol
public protocol TaskDetailInteractorOutputProtocol: AnyObject {
    // INTERACTOR -> PRESENTER
    func didSaveTask(_ task: TaskItem)
    func didDeleteTask(id: UUID)
    func didFailToSaveTask(with error: Error)
    func didFailToDeleteTask(with error: Error)
}

// MARK: - Local DataManager Protocol
public protocol TaskDetailLocalDataManagerInputProtocol: AnyObject {
    func saveTask(_ task: TaskItem, completion: @escaping (Result<TaskItem, Error>) -> Void)
    func deleteTask(id: UUID, completion: @escaping (Result<Void, Error>) -> Void)
}
