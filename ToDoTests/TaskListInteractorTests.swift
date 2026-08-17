//
//  TaskListInteractorTests.swift
//  ToDoTests
//

import XCTest
@testable import ToDo

final class TaskListInteractorTests: XCTestCase {
    // MARK: - Properties
    private var sut: TaskListInteractor!
    private var mockPresenter: MockTaskListInteractorOutput!
    private var mockLocalDataManager: MockTaskListLocalDataManager!
    private var mockRemoteDataManager: MockTaskListRemoteDataManager!
    private var testUserDefaults: UserDefaults!

    // MARK: - Setup & Teardown
    override func setUp() {
        super.setUp()
        testUserDefaults = UserDefaults(suiteName: "TaskListInteractorTestsSuite")
        testUserDefaults.removePersistentDomain(forName: "TaskListInteractorTestsSuite")

        mockPresenter = MockTaskListInteractorOutput()
        mockLocalDataManager = MockTaskListLocalDataManager()
        mockRemoteDataManager = MockTaskListRemoteDataManager()

        sut = TaskListInteractor(
            localDataManager: mockLocalDataManager,
            remoteDataManager: mockRemoteDataManager,
            userDefaults: testUserDefaults
        )
        sut.presenter = mockPresenter
    }

    override func tearDown() {
        testUserDefaults.removePersistentDomain(forName: "TaskListInteractorTestsSuite")
        testUserDefaults = nil
        sut = nil
        mockPresenter = nil
        mockLocalDataManager = nil
        mockRemoteDataManager = nil
        super.tearDown()
    }

    // MARK: - Tests
    func test_fetchTasks_onFirstLaunchWhenStoreEmpty_shouldTriggerRemoteFetch() {
        // Arrange
        mockLocalDataManager.countToReturn = 0

        // Act
        sut.fetchTasks()

        // Assert
        XCTAssertTrue(mockRemoteDataManager.fetchRemoteTodosCalled)
    }

    func test_fetchTasks_whenAlreadyHasLocalTasks_shouldLoadFromLocalDataManager() {
        // Arrange
        mockLocalDataManager.countToReturn = 5
        let tasks = [TaskItem(title: "Task 1")]
        mockLocalDataManager.fetchTasksResult = .success(tasks)

        // Act
        sut.fetchTasks()

        // Assert
        XCTAssertFalse(mockRemoteDataManager.fetchRemoteTodosCalled)
        XCTAssertTrue(mockPresenter.didFetchTasksCalled)
        XCTAssertEqual(mockPresenter.fetchedTasks.count, 1)
    }

    func test_searchTasks_withQuery_shouldReturnMatchingTasks() {
        // Arrange
        let matchingTasks = [TaskItem(title: "Important Meeting")]
        mockLocalDataManager.searchTasksResult = .success(matchingTasks)

        // Act
        sut.searchTasks(query: "Meeting")

        // Assert
        XCTAssertTrue(mockPresenter.didFetchTasksCalled)
        XCTAssertEqual(mockPresenter.fetchedTasks.first?.title, "Important Meeting")
    }

    func test_toggleTaskCompletion_withTask_shouldNotifyPresenterWithUpdatedTask() {
        // Arrange
        let task = TaskItem(title: "Test Task", isCompleted: false)
        let toggled = TaskItem(id: task.id, title: "Test Task", isCompleted: true)
        mockLocalDataManager.toggleTaskCompletionResult = .success(toggled)

        // Act
        sut.toggleTaskCompletion(task: task)

        // Assert
        XCTAssertTrue(mockPresenter.didUpdateTaskCalled)
        XCTAssertEqual(mockPresenter.updatedTask?.isCompleted, true)
    }

    func test_deleteTask_withTask_shouldNotifyPresenterWithDeletedId() {
        // Arrange
        let task = TaskItem(title: "Delete Me")
        mockLocalDataManager.deleteTaskResult = .success(())

        // Act
        sut.deleteTask(task: task)

        // Assert
        XCTAssertTrue(mockPresenter.didDeleteTaskCalled)
        XCTAssertEqual(mockPresenter.deletedId, task.id)
    }

    func test_onTodosFetched_whenRemoteSucceeds_shouldSaveToLocalAndNotifyPresenter() {
        // Arrange
        let dtos = [
            TodoDTO(id: 1, todo: "Remote Todo 1", completed: false, userId: 1),
            TodoDTO(id: 2, todo: "Remote Todo 2", completed: true, userId: 1)
        ]
        let savedTasks = dtos.map { $0.toDomain() }
        mockLocalDataManager.saveTasksResult = .success(savedTasks)

        // Act
        sut.onTodosFetched(dtos)

        // Assert
        XCTAssertTrue(mockPresenter.didFetchTasksCalled)
        XCTAssertEqual(mockPresenter.fetchedTasks.count, 2)
        XCTAssertTrue(testUserDefaults.bool(forKey: "hasLoadedInitialTodosKey"))
    }

    func test_onError_whenRemoteFails_shouldFallbackToLocalStore() {
        // Arrange
        let localTasks = [TaskItem(title: "Cached Task")]
        mockLocalDataManager.fetchTasksResult = .success(localTasks)

        // Act
        sut.onError(.serverError(500))

        // Assert
        XCTAssertTrue(mockPresenter.didFetchTasksCalled)
        XCTAssertEqual(mockPresenter.fetchedTasks.first?.title, "Cached Task")
    }
}
