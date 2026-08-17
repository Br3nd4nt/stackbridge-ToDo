//
//  TaskListPresenterTests.swift
//  ToDoTests
//

import XCTest
@testable import ToDo

final class TaskListPresenterTests: XCTestCase {
    // MARK: - Properties
    private var sut: TaskListPresenter!
    private var mockView: MockTaskListView!
    private var mockInteractor: MockTaskListInteractor!
    private var mockRouter: MockTaskListRouter!

    // MARK: - Setup & Teardown
    override func setUp() {
        super.setUp()
        mockView = MockTaskListView()
        mockInteractor = MockTaskListInteractor()
        mockRouter = MockTaskListRouter()
        sut = TaskListPresenter(view: mockView, interactor: mockInteractor, router: mockRouter)
    }

    override func tearDown() {
        sut = nil
        mockView = nil
        mockInteractor = nil
        mockRouter = nil
        super.tearDown()
    }

    // MARK: - Tests
    func test_viewDidLoad_whenTriggered_shouldShowLoadingAndFetchTasks() {
        // Arrange & Act
        sut.viewDidLoad()

        // Assert
        XCTAssertTrue(mockView.showLoadingCalled)
        XCTAssertTrue(mockInteractor.fetchTasksCalled)
    }

    func test_viewWillAppear_withEmptySearchQuery_shouldFetchTasks() {
        // Arrange & Act
        sut.viewWillAppear()

        // Assert
        XCTAssertTrue(mockInteractor.fetchTasksCalled)
    }

    func test_viewWillAppear_withActiveSearchQuery_shouldSearchWithExistingQuery() {
        // Arrange
        sut.didSearch(query: "Buy milk")
        mockInteractor.searchTasksCalled = false

        // Act
        sut.viewWillAppear()

        // Assert
        XCTAssertTrue(mockInteractor.searchTasksCalled)
        XCTAssertEqual(mockInteractor.searchedQuery, "Buy milk")
    }

    func test_didSelectTask_whenTriggered_shouldNavigateToDetailScreen() {
        // Arrange
        let task = TaskItem(title: "Test Task")

        // Act
        sut.didSelectTask(task)

        // Assert
        XCTAssertTrue(mockRouter.presentTaskDetailCalled)
        XCTAssertEqual(mockRouter.passedTask?.id, task.id)
    }

    func test_didTapAddTask_whenTriggered_shouldNavigateToCreateScreen() {
        // Arrange & Act
        sut.didTapAddTask()

        // Assert
        XCTAssertTrue(mockRouter.presentCreateTaskCalled)
    }

    func test_didToggleCompleteTask_whenTriggered_shouldCallInteractor() {
        // Arrange
        let task = TaskItem(title: "Toggle Task", isCompleted: false)

        // Act
        sut.didToggleCompleteTask(task)

        // Assert
        XCTAssertTrue(mockInteractor.toggleTaskCompletionCalled)
        XCTAssertEqual(mockInteractor.toggledTask?.id, task.id)
    }

    func test_didDeleteTask_whenTriggered_shouldCallInteractor() {
        // Arrange
        let task = TaskItem(title: "Delete Task")

        // Act
        sut.didDeleteTask(task)

        // Assert
        XCTAssertTrue(mockInteractor.deleteTaskCalled)
        XCTAssertEqual(mockInteractor.deletedTask?.id, task.id)
    }

    func test_didSearch_withNonEmptyQuery_shouldCallSearchTasks() {
        // Arrange & Act
        sut.didSearch(query: "Swift")

        // Assert
        XCTAssertTrue(mockInteractor.searchTasksCalled)
        XCTAssertEqual(mockInteractor.searchedQuery, "Swift")
    }

    func test_didSearch_withEmptyQuery_shouldFetchAllTasks() {
        // Arrange & Act
        sut.didSearch(query: "   ")

        // Assert
        XCTAssertTrue(mockInteractor.fetchTasksCalled)
    }

    func test_didFetchTasks_whenSuccessful_shouldUpdateViewWithTasksAndCount() {
        // Arrange
        let tasks = [
            TaskItem(title: "Task 1"),
            TaskItem(title: "Task 2")
        ]

        // Act
        sut.didFetchTasks(tasks)

        // Assert
        XCTAssertTrue(mockView.hideLoadingCalled)
        XCTAssertTrue(mockView.showTasksCalled)
        XCTAssertEqual(mockView.receivedTasks.count, 2)
        XCTAssertTrue(mockView.updateTaskCountCalled)
        XCTAssertEqual(mockView.receivedCountText, "2 Задачи")
    }

    func test_didFailToFetchTasks_withError_shouldShowErrorOnView() {
        // Arrange
        let error = NSError(domain: "test", code: 404, userInfo: [NSLocalizedDescriptionKey: "Fetch failed"])

        // Act
        sut.didFailToFetchTasks(with: error)

        // Assert
        XCTAssertTrue(mockView.hideLoadingCalled)
        XCTAssertTrue(mockView.showErrorCalled)
        XCTAssertEqual(mockView.receivedErrorMessage, "Fetch failed")
    }

    func test_didUpdateTask_whenTaskExists_shouldUpdateInPlace() {
        // Arrange
        let task1 = TaskItem(title: "Task 1", isCompleted: false)
        let task2 = TaskItem(title: "Task 2", isCompleted: false)
        sut.didFetchTasks([task1, task2])

        let updatedTask1 = TaskItem(id: task1.id, title: "Task 1 Updated", isCompleted: true)

        // Act
        sut.didUpdateTask(updatedTask1)

        // Assert
        XCTAssertEqual(sut.tasks.first?.title, "Task 1 Updated")
        XCTAssertTrue(sut.tasks.first?.isCompleted == true)
        XCTAssertEqual(mockView.receivedTasks.count, 2)
    }

    func test_didDeleteTask_withId_shouldRemoveFromListAndUpdateView() {
        // Arrange
        let task1 = TaskItem(title: "Task 1")
        let task2 = TaskItem(title: "Task 2")
        sut.didFetchTasks([task1, task2])

        // Act
        sut.didDeleteTask(id: task1.id)

        // Assert
        XCTAssertEqual(sut.tasks.count, 1)
        XCTAssertEqual(sut.tasks.first?.id, task2.id)
        XCTAssertEqual(mockView.receivedCountText, "1 Задача")
    }
}
