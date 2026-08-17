//
//  EntitiesAndHelpersTests.swift
//  ToDoTests
//

import XCTest
@testable import ToDo

final class EntitiesAndHelpersTests: XCTestCase {
    // MARK: - Tests
    func test_todoDTO_toDomain_shouldCorrectlyMapProperties() {
        // Arrange
        let dto = TodoDTO(id: 42, todo: "Learn Swift", completed: true, userId: 10)

        // Act
        let domain = dto.toDomain()

        // Assert
        XCTAssertEqual(domain.title, "Learn Swift")
        XCTAssertTrue(domain.isCompleted)
        XCTAssertNil(domain.taskDescription)
    }

    func test_todoListResponseDTO_decodingJSON_shouldParseSuccessfully() throws {
        // Arrange
        let json = """
        {
            "todos": [
                {"id": 1, "todo": "Task 1", "completed": false, "userId": 5},
                {"id": 2, "todo": "Task 2", "completed": true, "userId": 6}
            ],
            "total": 2,
            "skip": 0,
            "limit": 30
        }
        """.data(using: .utf8)!

        // Act
        let response = try JSONDecoder().decode(TodoListResponseDTO.self, from: json)

        // Assert
        XCTAssertEqual(response.todos.count, 2)
        XCTAssertEqual(response.total, 2)
        XCTAssertEqual(response.todos[0].todo, "Task 1")
        XCTAssertFalse(response.todos[0].completed)
        XCTAssertEqual(response.todos[1].todo, "Task 2")
        XCTAssertTrue(response.todos[1].completed)
    }

    func test_localizedTasksCount_withVariousCounts_shouldReturnCorrectRussianPluralization() {
        // Arrange & Assert
        XCTAssertEqual(String.localizedTasksCount(for: 0), "0 Задач")
        XCTAssertEqual(String.localizedTasksCount(for: 1), "1 Задача")
        XCTAssertEqual(String.localizedTasksCount(for: 2), "2 Задачи")
        XCTAssertEqual(String.localizedTasksCount(for: 4), "4 Задачи")
        XCTAssertEqual(String.localizedTasksCount(for: 5), "5 Задач")
        XCTAssertEqual(String.localizedTasksCount(for: 11), "11 Задач")
        XCTAssertEqual(String.localizedTasksCount(for: 21), "21 Задача")
        XCTAssertEqual(String.localizedTasksCount(for: 24), "24 Задачи")
        XCTAssertEqual(String.localizedTasksCount(for: 25), "25 Задач")
    }

    func test_dateFormattedTaskDate_shouldFormatWithDayMonthYear() {
        // Arrange
        var components = DateComponents()
        components.year = 2026
        components.month = 8
        components.day = 17
        let calendar = Calendar(identifier: .gregorian)
        guard let date = calendar.date(from: components) else {
            XCTFail("Failed to create date")
            return
        }

        // Act
        let formatted = date.formattedTaskDate

        // Assert
        XCTAssertEqual(formatted, "17/08/26")
    }
}
