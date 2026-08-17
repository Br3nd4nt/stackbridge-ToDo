//
//  ToDoTests.swift
//  ToDoTests
//
//  Created by br3nd4nt on 10.08.2026.
//

import Testing
@testable import ToDo
import UIKit

@MainActor
struct ToDoSanityTests {
    @Test("TaskList module assembly wires a configured VIPER stack")
    func taskListModuleAssembly() throws {
        let viewController = TaskListRouter.createTaskListModule()

        let navigationController = try #require(viewController as? UINavigationController)
        let taskListVC = try #require(navigationController.viewControllers.first as? TaskListViewController)

        #expect(taskListVC.presenter != nil)
        #expect(taskListVC.presenter?.interactor != nil)
        #expect(taskListVC.presenter?.router != nil)
    }

    @Test("TaskDetail module assembly wires a configured VIPER stack")
    func taskDetailModuleAssembly() throws {
        let task = TaskItem(title: "Detail Test")

        let viewController = TaskDetailRouter.createTaskDetailModule(task: task)

        let detailVC = try #require(viewController as? TaskDetailViewController)

        #expect(detailVC.presenter != nil)
        #expect(detailVC.presenter?.interactor != nil)
        #expect(detailVC.presenter?.router != nil)
        #expect(detailVC.presenter?.task?.title == "Detail Test")
    }
}
