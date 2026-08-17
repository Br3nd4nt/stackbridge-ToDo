//
//  TaskListPresenterTests.swift
//  ToDoTests
//
//  Created by br3nd4nt on 17.08.2026.
//

import Testing
@testable import ToDo
import Foundation

struct TaskListPresenterTests {
    let sut: TaskListPresenter
    let mockView: MockTaskListView
    let mockInteractor: MockTaskListInteractor
    let mockRouter: MockTaskListRouter

    init() {
        mockView = MockTaskListView()
        mockInteractor = MockTaskListInteractor()
        mockRouter = MockTaskListRouter()
        sut = TaskListPresenter(view: mockView, interactor: mockInteractor, router: mockRouter)
    }

    @Test("viewDidLoad shows loading and fetches tasks")
    func viewDidLoad() {
        sut.viewDidLoad()

        #expect(mockView.showLoadingCalled)
        #expect(mockInteractor.fetchTasksCalled)
    }

    @Test("viewWillAppear with an empty search query fetches tasks")
    func viewWillAppearEmptyQuery() {
        sut.viewWillAppear()

        #expect(mockInteractor.fetchTasksCalled)
    }

    @Test("viewWillAppear with an active search query searches with it")
    func viewWillAppearActiveQuery() {
        sut.didSearch(query: "Buy milk")
        mockInteractor.searchTasksCalled = false

        sut.viewWillAppear()

        #expect(mockInteractor.searchTasksCalled)
        #expect(mockInteractor.searchedQuery == "Buy milk")
    }

    @Test("didSelectTask navigates to the detail screen")
    func didSelectTask() {
        let task = TaskItem(title: "Test Task")

        sut.didSelectTask(task)

        #expect(mockRouter.presentTaskDetailCalled)
        #expect(mockRouter.passedTask?.id == task.id)
    }

    @Test("didTapAddTask navigates to the create screen")
    func didTapAddTask() {
        sut.didTapAddTask()

        #expect(mockRouter.presentCreateTaskCalled)
    }

    @Test("didToggleCompleteTask calls the interactor")
    func didToggleCompleteTask() {
        let task = TaskItem(title: "Toggle Task", isCompleted: false)

        sut.didToggleCompleteTask(task)

        #expect(mockInteractor.toggleTaskCompletionCalled)
        #expect(mockInteractor.toggledTask?.id == task.id)
    }

    @Test("didDeleteTask calls the interactor")
    func didDeleteTask() {
        let task = TaskItem(title: "Delete Task")

        sut.didDeleteTask(task)

        #expect(mockInteractor.deleteTaskCalled)
        #expect(mockInteractor.deletedTask?.id == task.id)
    }

    @Test("didSearch with a non-empty query calls searchTasks")
    func didSearchNonEmpty() {
        sut.didSearch(query: "Swift")

        #expect(mockInteractor.searchTasksCalled)
        #expect(mockInteractor.searchedQuery == "Swift")
    }

    @Test("didSearch with an empty query fetches all tasks")
    func didSearchEmpty() {
        sut.didSearch(query: "   ")

        #expect(mockInteractor.fetchTasksCalled)
    }

    @Test("didFetchTasks updates the view with tasks and count")
    func didFetchTasks() {
        let tasks = [TaskItem(title: "Task 1"), TaskItem(title: "Task 2")]

        sut.didFetchTasks(tasks)

        #expect(mockView.hideLoadingCalled)
        #expect(mockView.showTasksCalled)
        #expect(mockView.receivedTasks.count == 2)
        #expect(mockView.updateTaskCountCalled)
        #expect(mockView.receivedCountText == "2 Задачи")
    }

    @Test("didFailToFetchTasks shows the error on the view")
    func didFailToFetchTasks() {
        let error = NSError(domain: "test", code: 404, userInfo: [NSLocalizedDescriptionKey: "Fetch failed"])

        sut.didFailToFetchTasks(with: error)

        #expect(mockView.hideLoadingCalled)
        #expect(mockView.showErrorCalled)
        #expect(mockView.receivedErrorMessage == "Fetch failed")
    }

    @Test("didUpdateTask updates an existing task in place")
    func didUpdateTaskInPlace() {
        let task1 = TaskItem(title: "Task 1", isCompleted: false)
        let task2 = TaskItem(title: "Task 2", isCompleted: false)
        sut.didFetchTasks([task1, task2])

        let updatedTask1 = TaskItem(id: task1.id, title: "Task 1 Updated", isCompleted: true)

        sut.didUpdateTask(updatedTask1)

        #expect(sut.tasks.first?.title == "Task 1 Updated")
        #expect(sut.tasks.first?.isCompleted == true)
        #expect(mockView.receivedTasks.count == 2)
    }

    @Test("didDeleteTask removes the task from the list and updates the view")
    func didDeleteTaskById() {
        let task1 = TaskItem(title: "Task 1")
        let task2 = TaskItem(title: "Task 2")
        sut.didFetchTasks([task1, task2])

        sut.didDeleteTask(id: task1.id)

        #expect(sut.tasks.count == 1)
        #expect(sut.tasks.first?.id == task2.id)
        #expect(mockView.receivedCountText == "1 Задача")
    }
}
