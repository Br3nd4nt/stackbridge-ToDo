//
//  TaskDetailInteractorTests.swift
//  ToDoTests
//
//  Created by br3nd4nt on 17.08.2026.
//

import Testing
@testable import ToDo
import Foundation

struct TaskDetailInteractorTests {
    let sut: TaskDetailInteractor
    let mockPresenter: MockTaskDetailInteractorOutput
    let mockLocalDataManager: MockTaskDetailLocalDataManager

    init() {
        mockPresenter = MockTaskDetailInteractorOutput()
        mockLocalDataManager = MockTaskDetailLocalDataManager()
        sut = TaskDetailInteractor(localDataManager: mockLocalDataManager)
        sut.presenter = mockPresenter
    }

    @Test("saveTask notifies presenter with the saved task on success")
    func saveTaskSuccess() {
        let task = TaskItem(title: "Save Me")
        mockLocalDataManager.saveTaskResult = .success(task)

        sut.saveTask(task)

        #expect(mockPresenter.didSaveTaskCalled)
        #expect(mockPresenter.savedTask?.title == "Save Me")
    }

    @Test("saveTask notifies presenter with an error on failure")
    func saveTaskFailure() {
        let task = TaskItem(title: "Fail Task")
        let error = NSError(domain: "test", code: 500, userInfo: [NSLocalizedDescriptionKey: "Save Error"])
        mockLocalDataManager.saveTaskResult = .failure(error)

        sut.saveTask(task)

        #expect(mockPresenter.didFailToSaveTaskCalled)
        #expect(mockPresenter.saveError?.localizedDescription == "Save Error")
    }

    @Test("deleteTask notifies presenter with the id on success")
    func deleteTaskSuccess() {
        let taskId = UUID()
        mockLocalDataManager.deleteTaskResult = .success(())

        sut.deleteTask(id: taskId)

        #expect(mockPresenter.didDeleteTaskCalled)
        #expect(mockPresenter.deletedId == taskId)
    }

    @Test("deleteTask notifies presenter with an error on failure")
    func deleteTaskFailure() {
        let taskId = UUID()
        let error = NSError(domain: "test", code: 404, userInfo: [NSLocalizedDescriptionKey: "Delete Error"])
        mockLocalDataManager.deleteTaskResult = .failure(error)

        sut.deleteTask(id: taskId)

        #expect(mockPresenter.didFailToDeleteTaskCalled)
        #expect(mockPresenter.deleteError?.localizedDescription == "Delete Error")
    }
}
