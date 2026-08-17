//
//  TaskDetailPresenterTests.swift
//  ToDoTests
//

import XCTest
@testable import ToDo

final class TaskDetailPresenterTests: XCTestCase {
    // MARK: - Properties
    private var sut: TaskDetailPresenter!
    private var mockView: MockTaskDetailView!
    private var mockInteractor: MockTaskDetailInteractor!
    private var mockRouter: MockTaskDetailRouter!
    private var mockDelegate: MockTaskDetailDelegate!

    // MARK: - Setup & Teardown
    override func setUp() {
        super.setUp()
        mockView = MockTaskDetailView()
        mockInteractor = MockTaskDetailInteractor()
        mockRouter = MockTaskDetailRouter()
        mockDelegate = MockTaskDetailDelegate()
    }

    override func tearDown() {
        sut = nil
        mockView = nil
        mockInteractor = nil
        mockRouter = nil
        mockDelegate = nil
        super.tearDown()
    }

    // MARK: - Tests
    func test_viewDidLoad_withExistingTask_shouldShowDetailsAndEnableSaveButton() {
        // Arrange
        let task = TaskItem(title: "Existing Task", taskDescription: "Description")
        sut = TaskDetailPresenter(
            view: mockView,
            interactor: mockInteractor,
            router: mockRouter,
            delegate: mockDelegate,
            task: task
        )

        // Act
        sut.viewDidLoad()

        // Assert
        XCTAssertTrue(mockView.showTaskDetailsCalled)
        XCTAssertEqual(mockView.receivedTask?.title, "Existing Task")
        XCTAssertEqual(mockView.isSaveButtonEnabled, true)
    }

    func test_viewDidLoad_withNewTask_shouldDisableSaveButton() {
        // Arrange
        sut = TaskDetailPresenter(
            view: mockView,
            interactor: mockInteractor,
            router: mockRouter,
            delegate: mockDelegate,
            task: nil
        )

        // Act
        sut.viewDidLoad()

        // Assert
        XCTAssertFalse(mockView.showTaskDetailsCalled)
        XCTAssertEqual(mockView.isSaveButtonEnabled, false)
    }

    func test_didChangeTitle_withNonEmptyTitle_shouldEnableSaveButton() {
        // Arrange
        sut = TaskDetailPresenter(view: mockView, interactor: mockInteractor, router: mockRouter)

        // Act
        sut.didChangeTitle("New Task Title")

        // Assert
        XCTAssertEqual(mockView.isSaveButtonEnabled, true)
    }

    func test_didChangeTitle_withWhitespaceOnly_shouldDisableSaveButton() {
        // Arrange
        sut = TaskDetailPresenter(view: mockView, interactor: mockInteractor, router: mockRouter)

        // Act
        sut.didChangeTitle("    ")

        // Assert
        XCTAssertEqual(mockView.isSaveButtonEnabled, false)
    }

    func test_didTapSave_withValidTitle_shouldCallInteractorSaveTask() {
        // Arrange
        sut = TaskDetailPresenter(view: mockView, interactor: mockInteractor, router: mockRouter)

        // Act
        sut.didTapSave(title: "Buy Groceries", description: "Apples and milk")

        // Assert
        XCTAssertTrue(mockInteractor.saveTaskCalled)
        XCTAssertEqual(mockInteractor.savedTask?.title, "Buy Groceries")
        XCTAssertEqual(mockInteractor.savedTask?.taskDescription, "Apples and milk")
    }

    func test_didTapSave_withEmptyTitle_shouldShowError() {
        // Arrange
        sut = TaskDetailPresenter(view: mockView, interactor: mockInteractor, router: mockRouter)

        // Act
        sut.didTapSave(title: "   ", description: nil)

        // Assert
        XCTAssertFalse(mockInteractor.saveTaskCalled)
        XCTAssertTrue(mockView.showErrorCalled)
    }

    func test_didTapCancel_shouldNavigateBack() {
        // Arrange
        sut = TaskDetailPresenter(view: mockView, interactor: mockInteractor, router: mockRouter)

        // Act
        sut.didTapCancel()

        // Assert
        XCTAssertTrue(mockRouter.navigateBackCalled)
    }

    func test_didSaveTask_shouldNotifyDelegateAndNavigateBack() {
        // Arrange
        sut = TaskDetailPresenter(
            view: mockView,
            interactor: mockInteractor,
            router: mockRouter,
            delegate: mockDelegate
        )
        let savedTask = TaskItem(title: "Saved Task")

        // Act
        sut.didSaveTask(savedTask)

        // Assert
        XCTAssertTrue(mockDelegate.didSaveTaskCalled)
        XCTAssertEqual(mockDelegate.savedTask?.title, "Saved Task")
        XCTAssertTrue(mockRouter.navigateBackCalled)
    }

    func test_didDeleteTask_shouldNotifyDelegateAndNavigateBack() {
        // Arrange
        sut = TaskDetailPresenter(
            view: mockView,
            interactor: mockInteractor,
            router: mockRouter,
            delegate: mockDelegate
        )
        let taskId = UUID()

        // Act
        sut.didDeleteTask(id: taskId)

        // Assert
        XCTAssertTrue(mockDelegate.didDeleteTaskCalled)
        XCTAssertEqual(mockDelegate.deletedId, taskId)
        XCTAssertTrue(mockRouter.navigateBackCalled)
    }
}
