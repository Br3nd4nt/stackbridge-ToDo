//
//  TaskListInteractorTests.swift
//  ToDoTests
//
//  Created by br3nd4nt on 17.08.2026.
//

import Testing
@testable import ToDo
import Foundation

struct TaskListInteractorTests {
    let sut: TaskListInteractor
    let mockPresenter: MockTaskListInteractorOutput
    let mockLocalDataManager: MockTaskListLocalDataManager
    let mockRemoteDataManager: MockTaskListRemoteDataManager
    let testUserDefaults: UserDefaults
    let suiteName = "TaskListInteractorTestsSuite"

    init() {
        testUserDefaults = UserDefaults(suiteName: suiteName)!
        testUserDefaults.removePersistentDomain(forName: suiteName)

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

    @Test("fetchTasks triggers a remote fetch on first launch when the store is empty")
    func fetchTasksFirstLaunch() {
        mockLocalDataManager.countToReturn = 0

        sut.fetchTasks()

        #expect(mockRemoteDataManager.fetchRemoteTodosCalled)
    }

    @Test("fetchTasks loads from local when tasks already exist")
    func fetchTasksWithLocalTasks() {
        mockLocalDataManager.countToReturn = 5
        mockLocalDataManager.fetchTasksResult = .success([TaskItem(title: "Task 1")])

        sut.fetchTasks()

        #expect(!mockRemoteDataManager.fetchRemoteTodosCalled)
        #expect(mockPresenter.didFetchTasksCalled)
        #expect(mockPresenter.fetchedTasks.count == 1)
    }

    @Test("searchTasks returns matching tasks")
    func searchTasks() {
        mockLocalDataManager.searchTasksResult = .success([TaskItem(title: "Important Meeting")])

        sut.searchTasks(query: "Meeting")

        #expect(mockPresenter.didFetchTasksCalled)
        #expect(mockPresenter.fetchedTasks.first?.title == "Important Meeting")
    }

    @Test("toggleTaskCompletion notifies presenter with the updated task")
    func toggleTaskCompletion() {
        let task = TaskItem(title: "Test Task", isCompleted: false)
        let toggled = TaskItem(id: task.id, title: "Test Task", isCompleted: true)
        mockLocalDataManager.toggleTaskCompletionResult = .success(toggled)

        sut.toggleTaskCompletion(task: task)

        #expect(mockPresenter.didUpdateTaskCalled)
        #expect(mockPresenter.updatedTask?.isCompleted == true)
    }

    @Test("deleteTask notifies presenter with the deleted id")
    func deleteTask() {
        let task = TaskItem(title: "Delete Me")
        mockLocalDataManager.deleteTaskResult = .success(())

        sut.deleteTask(task: task)

        #expect(mockPresenter.didDeleteTaskCalled)
        #expect(mockPresenter.deletedId == task.id)
    }

    @Test("onTodosFetched saves remote results locally and notifies presenter")
    func onTodosFetchedSuccess() {
        let dtos = [
            TodoDTO(id: 1, todo: "Remote Todo 1", completed: false, userId: 1),
            TodoDTO(id: 2, todo: "Remote Todo 2", completed: true, userId: 1)
        ]
        mockLocalDataManager.saveTasksResult = .success(dtos.map { $0.toDomain() })

        sut.onTodosFetched(dtos)

        #expect(mockPresenter.didFetchTasksCalled)
        #expect(mockPresenter.fetchedTasks.count == 2)
        #expect(testUserDefaults.bool(forKey: "hasLoadedInitialTodosKey"))
    }

    @Test("onError falls back to the local store")
    func onErrorFallback() {
        mockLocalDataManager.fetchTasksResult = .success([TaskItem(title: "Cached Task")])

        sut.onError(.serverError(500))

        #expect(mockPresenter.didFetchTasksCalled)
        #expect(mockPresenter.fetchedTasks.first?.title == "Cached Task")
    }
}
