//
//  TaskDetailInteractorTests.swift
//  ToDoTests
//

import XCTest
@testable import ToDo

final class TaskDetailInteractorTests: XCTestCase {
    // MARK: - Properties
    private var sut: TaskDetailInteractor!
    private var mockPresenter: MockTaskDetailInteractorOutput!
    private var mockLocalDataManager: MockTaskDetailLocalDataManager!

    // MARK: - Setup & Teardown
    override func setUp() {
        super.setUp()
        mockPresenter = MockTaskDetailInteractorOutput()
        mockLocalDataManager = MockTaskDetailLocalDataManager()
        sut = TaskDetailInteractor(localDataManager: mockLocalDataManager)
        sut.presenter = mockPresenter
    }

    override func tearDown() {
        sut = nil
        mockPresenter = nil
        mockLocalDataManager = nil
        super.tearDown()
    }

    // MARK: - Tests
    func test_saveTask_whenSuccessful_shouldNotifyPresenterWithSavedTask() {
        // Arrange
        let task = TaskItem(title: "Save Me")
        mockLocalDataManager.saveTaskResult = .success(task)

        // Act
        sut.saveTask(task)

        // Assert
        XCTAssertTrue(mockPresenter.didSaveTaskCalled)
        XCTAssertEqual(mockPresenter.savedTask?.title, "Save Me")
    }

    func test_saveTask_whenFails_shouldNotifyPresenterWithError() {
        // Arrange
        let task = TaskItem(title: "Fail Task")
        let error = NSError(domain: "test", code: 500, userInfo: [NSLocalizedDescriptionKey: "Save Error"])
        mockLocalDataManager.saveTaskResult = .failure(error)

        // Act
        sut.saveTask(task)

        // Assert
        XCTAssertTrue(mockPresenter.didFailToSaveTaskCalled)
        XCTAssertEqual(mockPresenter.saveError?.localizedDescription, "Save Error")
    }

    func test_deleteTask_whenSuccessful_shouldNotifyPresenterWithId() {
        // Arrange
        let taskId = UUID()
        mockLocalDataManager.deleteTaskResult = .success(())

        // Act
        sut.deleteTask(id: taskId)

        // Assert
        XCTAssertTrue(mockPresenter.didDeleteTaskCalled)
        XCTAssertEqual(mockPresenter.deletedId, taskId)
    }

    func test_deleteTask_whenFails_shouldNotifyPresenterWithError() {
        // Arrange
        let taskId = UUID()
        let error = NSError(domain: "test", code: 404, userInfo: [NSLocalizedDescriptionKey: "Delete Error"])
        mockLocalDataManager.deleteTaskResult = .failure(error)

        // Act
        sut.deleteTask(id: taskId)

        // Assert
        XCTAssertTrue(mockPresenter.didFailToDeleteTaskCalled)
        XCTAssertEqual(mockPresenter.deleteError?.localizedDescription, "Delete Error")
    }
}
