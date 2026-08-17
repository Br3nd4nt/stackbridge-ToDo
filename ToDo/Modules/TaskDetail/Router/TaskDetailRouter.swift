//
//  TaskDetailRouter.swift
//  ToDo
//

import UIKit

public final class TaskDetailRouter: TaskDetailRouterProtocol {
    // MARK: - Factory Method
    public static func createTaskDetailModule(task: TaskItem? = nil, delegate: TaskDetailDelegate? = nil) -> UIViewController {
        let view = TaskDetailViewController()
        let presenter = TaskDetailPresenter(task: task)
        let interactor = TaskDetailInteractor()
        let localDataManager = TaskDetailLocalDataManager()
        let router = TaskDetailRouter()

        view.presenter = presenter
        presenter.view = view
        presenter.interactor = interactor
        presenter.router = router
        presenter.delegate = delegate
        interactor.presenter = presenter
        interactor.localDataManager = localDataManager

        return view
    }

    // MARK: - Navigation
    public func navigateBack(from view: TaskDetailViewProtocol?) {
        guard let viewController = view as? UIViewController else { return }
        if let navigationController = viewController.navigationController, navigationController.viewControllers.first != viewController {
            navigationController.popViewController(animated: true)
        } else {
            viewController.dismiss(animated: true)
        }
    }
}
