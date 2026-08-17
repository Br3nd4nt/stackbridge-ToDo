//
//  CoreDataStoreTests.swift
//  ToDoTests
//

import XCTest
@testable import ToDo

final class CoreDataStoreTests: XCTestCase {
    // MARK: - Properties
    private var inMemoryStack: CoreDataStack!
    private var sut: CoreDataStore!

    // MARK: - Setup & Teardown
    override func setUp() {
        super.setUp()
        inMemoryStack = CoreDataStack(inMemory: true)
        sut = CoreDataStore(coreDataStack: inMemoryStack)
    }

    override func tearDown() {
        inMemoryStack = nil
        sut = nil
        super.tearDown()
    }

    // MARK: - Tests
    func test_saveTask_withValidTask_shouldPersistAndFetchSuccessfully() {
        // Arrange
        let expectation = self.expectation(description: "Save and fetch task")
        let task = TaskItem(title: "Test Note", taskDescription: "Details here")

        // Act
        sut.saveTask(task) { [weak self] saveResult in
            guard let self = self else { return }
            if case .success(let savedTask) = saveResult {
                XCTAssertEqual(savedTask.title, "Test Note")

                self.sut.fetchTasks { fetchResult in
                    if case .success(let tasks) = fetchResult {
                        XCTAssertEqual(tasks.count, 1)
                        XCTAssertEqual(tasks.first?.title, "Test Note")
                        XCTAssertEqual(tasks.first?.taskDescription, "Details here")
                    } else {
                        XCTFail("Fetch failed")
                    }
                    expectation.fulfill()
                }
            } else {
                XCTFail("Save failed")
                expectation.fulfill()
            }
        }

        // Assert
        waitForExpectations(timeout: 2.0)
    }

    func test_searchTasks_withMatchingTitle_shouldReturnFilteredResults() {
        // Arrange
        let expectation = self.expectation(description: "Search tasks")
        let task1 = TaskItem(title: "Swift VIPER")
        let task2 = TaskItem(title: "Kotlin Compose")

        sut.saveTasks([task1, task2]) { [weak self] _ in
            guard let self = self else { return }
            // Act
            self.sut.searchTasks(query: "VIPER") { result in
                // Assert
                if case .success(let foundTasks) = result {
                    XCTAssertEqual(foundTasks.count, 1)
                    XCTAssertEqual(foundTasks.first?.title, "Swift VIPER")
                } else {
                    XCTFail("Search failed")
                }
                expectation.fulfill()
            }
        }

        waitForExpectations(timeout: 2.0)
    }

    func test_toggleTaskCompletion_withExistingTask_shouldInvertCompletedState() {
        // Arrange
        let expectation = self.expectation(description: "Toggle task completion")
        let task = TaskItem(title: "Unfinished", isCompleted: false)

        sut.saveTask(task) { [weak self] _ in
            guard let self = self else { return }
            // Act
            self.sut.toggleTaskCompletion(id: task.id) { result in
                // Assert
                if case .success(let updatedTask) = result {
                    XCTAssertTrue(updatedTask.isCompleted)
                } else {
                    XCTFail("Toggle failed")
                }
                expectation.fulfill()
            }
        }

        waitForExpectations(timeout: 2.0)
    }

    func test_deleteTask_withExistingId_shouldRemoveTaskFromStore() {
        // Arrange
        let expectation = self.expectation(description: "Delete task")
        let task = TaskItem(title: "To Be Deleted")

        sut.saveTask(task) { [weak self] _ in
            guard let self = self else { return }
            // Act
            self.sut.deleteTask(id: task.id) { result in
                if case .success = result {
                    self.sut.countTasks { count in
                        // Assert
                        XCTAssertEqual(count, 0)
                        expectation.fulfill()
                    }
                } else {
                    XCTFail("Delete failed")
                    expectation.fulfill()
                }
            }
        }

        waitForExpectations(timeout: 2.0)
    }
}
