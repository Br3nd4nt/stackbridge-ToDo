//
//  TaskListRouter.swift
//  ToDo
//

import UIKit

public final class TaskListRouter: TaskListRouterProtocol {
    // MARK: - Factory Method
    public static func createTaskListModule() -> UIViewController {
        let view = TaskListViewController()
        let presenter = TaskListPresenter()
        let interactor = TaskListInteractor()
        let localDataManager = TaskListLocalDataManager()
        let remoteDataManager = TaskListRemoteDataManager()
        let router = TaskListRouter()

        view.presenter = presenter
        presenter.view = view
        presenter.interactor = interactor
        presenter.router = router

        interactor.presenter = presenter
        interactor.localDataManager = localDataManager
        interactor.remoteDataManager = remoteDataManager
        remoteDataManager.remoteRequestHandler = interactor

        let navigationController = UINavigationController(rootViewController: view)
        navigationController.navigationBar.prefersLargeTitles = true
        navigationController.navigationBar.tintColor = AppColors.accent
        return navigationController
    }

    // MARK: - Navigation Methods
    public func presentTaskDetailScreen(from view: TaskListViewProtocol?, task: TaskItem, delegate: TaskDetailDelegate?) {
        guard let sourceViewController = view as? UIViewController else { return }
        let detailVC = TaskDetailRouter.createTaskDetailModule(task: task, delegate: delegate)
        sourceViewController.navigationController?.pushViewController(detailVC, animated: true)
    }

    public func presentCreateTaskScreen(from view: TaskListViewProtocol?, delegate: TaskDetailDelegate?) {
        guard let sourceViewController = view as? UIViewController else { return }
        let detailVC = TaskDetailRouter.createTaskDetailModule(task: nil, delegate: delegate)
        sourceViewController.navigationController?.pushViewController(detailVC, animated: true)
    }
}
