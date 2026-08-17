//
//  TaskDetailProtocols.swift
//  ToDo
//
//  Created by br3nd4nt on 17.08.2026.
//

import UIKit

// MARK: - View Protocol
protocol TaskDetailViewProtocol: AnyObject {
    var presenter: TaskDetailPresenterProtocol? { get set }

    // PRESENTER -> VIEW
    func showTaskDetails(_ task: TaskItem)
    func showError(message: String)
    func setSaveButtonEnabled(_ isEnabled: Bool)
}

// MARK: - Router Protocol
protocol TaskDetailRouterProtocol: AnyObject {
    static func createTaskDetailModule(task: TaskItem?, delegate: TaskDetailDelegate?) -> UIViewController

    // PRESENTER -> ROUTER
    func navigateBack(from view: TaskDetailViewProtocol?)
}

// MARK: - Presenter Protocol
protocol TaskDetailPresenterProtocol: AnyObject {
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
protocol TaskDetailInteractorInputProtocol: AnyObject {
    var presenter: TaskDetailInteractorOutputProtocol? { get set }
    var localDataManager: TaskDetailLocalDataManagerInputProtocol? { get set }

    // PRESENTER -> INTERACTOR
    func saveTask(_ task: TaskItem)
    func deleteTask(id: UUID)
}

// MARK: - Interactor Output Protocol
protocol TaskDetailInteractorOutputProtocol: AnyObject {
    // INTERACTOR -> PRESENTER
    func didSaveTask(_ task: TaskItem)
    func didDeleteTask(id: UUID)
    func didFailToSaveTask(with error: Error)
    func didFailToDeleteTask(with error: Error)
}

// MARK: - Local DataManager Protocol
protocol TaskDetailLocalDataManagerInputProtocol: AnyObject {
    func saveTask(_ task: TaskItem, completion: @escaping (Result<TaskItem, Error>) -> Void)
    func deleteTask(id: UUID, completion: @escaping (Result<Void, Error>) -> Void)
}
