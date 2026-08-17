//
//  MockVIPERComponents.swift
//  ToDoTests
//
//  Created by br3nd4nt on 17.08.2026.
//

import Foundation
import UIKit
@testable import ToDo

// MARK: - TaskList Mocks

final class MockTaskListView: TaskListViewProtocol {
    var presenter: TaskListPresenterProtocol?
    var showTasksCalled = false
    var receivedTasks: [TaskItem] = []
    var showErrorCalled = false
    var receivedErrorMessage: String?
    var showLoadingCalled = false
    var hideLoadingCalled = false
    var updateTaskCountCalled = false
    var receivedCountText: String?

    func showTasks(_ tasks: [TaskItem]) {
        showTasksCalled = true
        receivedTasks = tasks
    }

    func showError(message: String) {
        showErrorCalled = true
        receivedErrorMessage = message
    }

    func showLoading() {
        showLoadingCalled = true
    }

    func hideLoading() {
        hideLoadingCalled = true
    }

    func updateTaskCount(_ countText: String) {
        updateTaskCountCalled = true
        receivedCountText = countText
    }
}

final class MockTaskListRouter: TaskListRouterProtocol {
    static func createTaskListModule() -> UIViewController {
        UIViewController()
    }

    var presentTaskDetailCalled = false
    var passedTask: TaskItem?
    var presentCreateTaskCalled = false

    func presentTaskDetailScreen(from view: TaskListViewProtocol?, task: TaskItem, delegate: TaskDetailDelegate?) {
        presentTaskDetailCalled = true
        passedTask = task
    }

    func presentCreateTaskScreen(from view: TaskListViewProtocol?, delegate: TaskDetailDelegate?) {
        presentCreateTaskCalled = true
    }
}

final class MockTaskListInteractor: TaskListInteractorInputProtocol {
    var presenter: TaskListInteractorOutputProtocol?
    var localDataManager: TaskListLocalDataManagerInputProtocol?
    var remoteDataManager: TaskListRemoteDataManagerInputProtocol?

    var fetchTasksCalled = false
    var searchTasksCalled = false
    var searchedQuery: String?
    var toggleTaskCompletionCalled = false
    var toggledTask: TaskItem?
    var deleteTaskCalled = false
    var deletedTask: TaskItem?
    var saveTaskCalled = false
    var savedTask: TaskItem?

    func fetchTasks() {
        fetchTasksCalled = true
    }

    func searchTasks(query: String) {
        searchTasksCalled = true
        searchedQuery = query
    }

    func toggleTaskCompletion(task: TaskItem) {
        toggleTaskCompletionCalled = true
        toggledTask = task
    }

    func deleteTask(task: TaskItem) {
        deleteTaskCalled = true
        deletedTask = task
    }

    func saveTask(_ task: TaskItem) {
        saveTaskCalled = true
        savedTask = task
    }
}

final class MockTaskListInteractorOutput: TaskListInteractorOutputProtocol {
    var didFetchTasksCalled = false
    var fetchedTasks: [TaskItem] = []
    var didFailToFetchTasksCalled = false
    var fetchError: Error?
    var didUpdateTaskCalled = false
    var updatedTask: TaskItem?
    var didDeleteTaskCalled = false
    var deletedId: UUID?
    var didFailToPerformOperationCalled = false
    var operationError: Error?

    func didFetchTasks(_ tasks: [TaskItem]) {
        didFetchTasksCalled = true
        fetchedTasks = tasks
    }

    func didFailToFetchTasks(with error: Error) {
        didFailToFetchTasksCalled = true
        fetchError = error
    }

    func didUpdateTask(_ task: TaskItem) {
        didUpdateTaskCalled = true
        updatedTask = task
    }

    func didDeleteTask(id: UUID) {
        didDeleteTaskCalled = true
        deletedId = id
    }

    func didFailToPerformOperation(with error: Error) {
        didFailToPerformOperationCalled = true
        operationError = error
    }
}

final class MockTaskListLocalDataManager: TaskListLocalDataManagerInputProtocol {
    var fetchTasksResult: Result<[TaskItem], Error> = .success([])
    var searchTasksResult: Result<[TaskItem], Error> = .success([])
    var saveTasksResult: Result<[TaskItem], Error> = .success([])
    var saveTaskResult: Result<TaskItem, Error>?
    var toggleTaskCompletionResult: Result<TaskItem, Error>?
    var deleteTaskResult: Result<Void, Error> = .success(())
    var countToReturn = 0

    func fetchTasks(completion: @escaping (Result<[TaskItem], Error>) -> Void) {
        completion(fetchTasksResult)
    }

    func searchTasks(query: String, completion: @escaping (Result<[TaskItem], Error>) -> Void) {
        completion(searchTasksResult)
    }

    func saveTasks(_ tasks: [TaskItem], completion: @escaping (Result<[TaskItem], Error>) -> Void) {
        completion(saveTasksResult)
    }

    func saveTask(_ task: TaskItem, completion: @escaping (Result<TaskItem, Error>) -> Void) {
        if let result = saveTaskResult {
            completion(result)
        } else {
            completion(.success(task))
        }
    }

    func toggleTaskCompletion(id: UUID, completion: @escaping (Result<TaskItem, Error>) -> Void) {
        if let result = toggleTaskCompletionResult {
            completion(result)
        } else {
            let task = TaskItem(id: id, title: "Toggled", isCompleted: true)
            completion(.success(task))
        }
    }

    func deleteTask(id: UUID, completion: @escaping (Result<Void, Error>) -> Void) {
        completion(deleteTaskResult)
    }

    func countTasks(completion: @escaping (Int) -> Void) {
        completion(countToReturn)
    }
}

final class MockTaskListRemoteDataManager: TaskListRemoteDataManagerInputProtocol {
    var remoteRequestHandler: TaskListRemoteDataManagerOutputProtocol?
    var fetchRemoteTodosCalled = false

    func fetchRemoteTodos() {
        fetchRemoteTodosCalled = true
    }
}

// MARK: - TaskDetail Mocks

final class MockTaskDetailView: TaskDetailViewProtocol {
    var presenter: TaskDetailPresenterProtocol?
    var showTaskDetailsCalled = false
    var receivedTask: TaskItem?
    var showErrorCalled = false
    var receivedErrorMessage: String?
    var setSaveButtonEnabledCalled = false
    var isSaveButtonEnabled: Bool?

    func showTaskDetails(_ task: TaskItem) {
        showTaskDetailsCalled = true
        receivedTask = task
    }

    func showError(message: String) {
        showErrorCalled = true
        receivedErrorMessage = message
    }

    func setSaveButtonEnabled(_ isEnabled: Bool) {
        setSaveButtonEnabledCalled = true
        isSaveButtonEnabled = isEnabled
    }
}

final class MockTaskDetailRouter: TaskDetailRouterProtocol {
    static func createTaskDetailModule(task: TaskItem?, delegate: TaskDetailDelegate?) -> UIViewController {
        UIViewController()
    }

    var navigateBackCalled = false

    func navigateBack(from view: TaskDetailViewProtocol?) {
        navigateBackCalled = true
    }
}

final class MockTaskDetailInteractor: TaskDetailInteractorInputProtocol {
    var presenter: TaskDetailInteractorOutputProtocol?
    var localDataManager: TaskDetailLocalDataManagerInputProtocol?

    var saveTaskCalled = false
    var savedTask: TaskItem?
    var deleteTaskCalled = false
    var deletedId: UUID?

    func saveTask(_ task: TaskItem) {
        saveTaskCalled = true
        savedTask = task
    }

    func deleteTask(id: UUID) {
        deleteTaskCalled = true
        deletedId = id
    }
}

final class MockTaskDetailInteractorOutput: TaskDetailInteractorOutputProtocol {
    var didSaveTaskCalled = false
    var savedTask: TaskItem?
    var didDeleteTaskCalled = false
    var deletedId: UUID?
    var didFailToSaveTaskCalled = false
    var saveError: Error?
    var didFailToDeleteTaskCalled = false
    var deleteError: Error?

    func didSaveTask(_ task: TaskItem) {
        didSaveTaskCalled = true
        savedTask = task
    }

    func didDeleteTask(id: UUID) {
        didDeleteTaskCalled = true
        deletedId = id
    }

    func didFailToSaveTask(with error: Error) {
        didFailToSaveTaskCalled = true
        saveError = error
    }

    func didFailToDeleteTask(with error: Error) {
        didFailToDeleteTaskCalled = true
        deleteError = error
    }
}

final class MockTaskDetailLocalDataManager: TaskDetailLocalDataManagerInputProtocol {
    var saveTaskResult: Result<TaskItem, Error>?
    var deleteTaskResult: Result<Void, Error> = .success(())

    func saveTask(_ task: TaskItem, completion: @escaping (Result<TaskItem, Error>) -> Void) {
        if let result = saveTaskResult {
            completion(result)
        } else {
            completion(.success(task))
        }
    }

    func deleteTask(id: UUID, completion: @escaping (Result<Void, Error>) -> Void) {
        completion(deleteTaskResult)
    }
}

final class MockTaskDetailDelegate: TaskDetailDelegate {
    var didSaveTaskCalled = false
    var savedTask: TaskItem?
    var didDeleteTaskCalled = false
    var deletedId: UUID?

    func didSaveTask(_ task: TaskItem) {
        didSaveTaskCalled = true
        savedTask = task
    }

    func didDeleteTask(id: UUID) {
        didDeleteTaskCalled = true
        deletedId = id
    }
}

// MARK: - Network Mock

final class MockNetworkService: NetworkServiceProtocol {
    var fetchTodosResult: Result<TodoListResponseDTO, NetworkError> = .success(
        TodoListResponseDTO(todos: [], total: 0, skip: 0, limit: 0)
    )

    func fetchTodos(completion: @escaping (Result<TodoListResponseDTO, NetworkError>) -> Void) {
        completion(fetchTodosResult)
    }
}
