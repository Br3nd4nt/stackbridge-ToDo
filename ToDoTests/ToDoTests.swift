//
//  ToDoTests.swift
//  ToDoTests
//

import XCTest
@testable import ToDo

final class ToDoSanityTests: XCTestCase {
    func test_taskListModuleAssembly_shouldCreateNavigationControllerWithConfiguredVIPER() {
        // Act
        let viewController = TaskListRouter.createTaskListModule()

        // Assert
        guard let navigationController = viewController as? UINavigationController,
              let taskListVC = navigationController.viewControllers.first as? TaskListViewController else {
            XCTFail("Root view controller is not TaskListViewController inside UINavigationController")
            return
        }

        XCTAssertNotNil(taskListVC.presenter)
        XCTAssertNotNil(taskListVC.presenter?.interactor)
        XCTAssertNotNil(taskListVC.presenter?.router)
    }

    func test_taskDetailModuleAssembly_shouldCreateDetailViewControllerWithConfiguredVIPER() {
        // Arrange
        let task = TaskItem(title: "Detail Test")

        // Act
        let viewController = TaskDetailRouter.createTaskDetailModule(task: task)

        // Assert
        guard let detailVC = viewController as? TaskDetailViewController else {
            XCTFail("Created view controller is not TaskDetailViewController")
            return
        }

        XCTAssertNotNil(detailVC.presenter)
        XCTAssertNotNil(detailVC.presenter?.interactor)
        XCTAssertNotNil(detailVC.presenter?.router)
        XCTAssertEqual(detailVC.presenter?.task?.title, "Detail Test")
    }
}
