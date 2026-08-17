//
//  TaskDetailPresenterTests.swift
//  ToDoTests
//
//  Created by br3nd4nt on 17.08.2026.
//

import Testing
@testable import ToDo
import Foundation

struct TaskDetailPresenterTests {
    let mockView: MockTaskDetailView
    let mockInteractor: MockTaskDetailInteractor
    let mockRouter: MockTaskDetailRouter
    let mockDelegate: MockTaskDetailDelegate

    init() {
        mockView = MockTaskDetailView()
        mockInteractor = MockTaskDetailInteractor()
        mockRouter = MockTaskDetailRouter()
        mockDelegate = MockTaskDetailDelegate()
    }

    private func makePresenter(task: TaskItem? = nil) -> TaskDetailPresenter {
        TaskDetailPresenter(
            view: mockView,
            interactor: mockInteractor,
            router: mockRouter,
            delegate: mockDelegate,
            task: task
        )
    }

    @Test("viewDidLoad with an existing task shows details and enables save")
    func viewDidLoadWithExistingTask() {
        let task = TaskItem(title: "Existing Task", taskDescription: "Description")
        let sut = makePresenter(task: task)

        sut.viewDidLoad()

        #expect(mockView.showTaskDetailsCalled)
        #expect(mockView.receivedTask?.title == "Existing Task")
        #expect(mockView.isSaveButtonEnabled == true)
    }

    @Test("viewDidLoad with a new task disables save")
    func viewDidLoadWithNewTask() {
        let sut = makePresenter(task: nil)

        sut.viewDidLoad()

        #expect(!mockView.showTaskDetailsCalled)
        #expect(mockView.isSaveButtonEnabled == false)
    }

    @Test("didChangeTitle with a non-empty title enables save")
    func didChangeTitleNonEmpty() {
        let sut = makePresenter()

        sut.didChangeTitle("New Task Title")

        #expect(mockView.isSaveButtonEnabled == true)
    }

    @Test("didChangeTitle with whitespace only disables save")
    func didChangeTitleWhitespace() {
        let sut = makePresenter()

        sut.didChangeTitle("    ")

        #expect(mockView.isSaveButtonEnabled == false)
    }

    @Test("didTapSave with a valid title calls the interactor")
    func didTapSaveValidTitle() {
        let sut = makePresenter()

        sut.didTapSave(title: "Buy Groceries", description: "Apples and milk")

        #expect(mockInteractor.saveTaskCalled)
        #expect(mockInteractor.savedTask?.title == "Buy Groceries")
        #expect(mockInteractor.savedTask?.taskDescription == "Apples and milk")
    }

    @Test("didTapSave with an empty title shows an error")
    func didTapSaveEmptyTitle() {
        let sut = makePresenter()

        sut.didTapSave(title: "   ", description: nil)

        #expect(!mockInteractor.saveTaskCalled)
        #expect(mockView.showErrorCalled)
    }

    @Test("didTapCancel navigates back")
    func didTapCancel() {
        let sut = makePresenter()

        sut.didTapCancel()

        #expect(mockRouter.navigateBackCalled)
    }

    @Test("didSaveTask notifies the delegate and navigates back")
    func didSaveTask() {
        let sut = makePresenter()
        let savedTask = TaskItem(title: "Saved Task")

        sut.didSaveTask(savedTask)

        #expect(mockDelegate.didSaveTaskCalled)
        #expect(mockDelegate.savedTask?.title == "Saved Task")
        #expect(mockRouter.navigateBackCalled)
    }

    @Test("didDeleteTask notifies the delegate and navigates back")
    func didDeleteTask() {
        let sut = makePresenter()
        let taskId = UUID()

        sut.didDeleteTask(id: taskId)

        #expect(mockDelegate.didDeleteTaskCalled)
        #expect(mockDelegate.deletedId == taskId)
        #expect(mockRouter.navigateBackCalled)
    }
}
