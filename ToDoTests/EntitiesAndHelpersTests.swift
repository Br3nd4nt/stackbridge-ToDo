//
//  EntitiesAndHelpersTests.swift
//  ToDoTests
//
//  Created by br3nd4nt on 17.08.2026.
//

import Testing
@testable import ToDo
import Foundation

struct EntitiesAndHelpersTests {
    @Test("TodoDTO.toDomain maps properties correctly")
    func todoDTOToDomain() {
        let dto = TodoDTO(id: 42, todo: "Learn Swift", completed: true, userId: 10)

        let domain = dto.toDomain()

        #expect(domain.title == "Learn Swift")
        #expect(domain.isCompleted)
        #expect(domain.taskDescription == nil)
    }

    @Test("TodoListResponseDTO decodes JSON successfully")
    func todoListResponseDTODecoding() throws {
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
        """
        let data = Data(json.utf8)

        let response = try JSONDecoder().decode(TodoListResponseDTO.self, from: data)

        #expect(response.todos.count == 2)
        #expect(response.total == 2)
        #expect(response.todos[0].todo == "Task 1")
        #expect(!response.todos[0].completed)
        #expect(response.todos[1].todo == "Task 2")
        #expect(response.todos[1].completed)
    }

    @Test("localizedTasksCount returns correct Russian pluralization")
    func localizedTasksCount() {
        #expect(String.localizedTasksCount(for: 0) == "0 Задач")
        #expect(String.localizedTasksCount(for: 1) == "1 Задача")
        #expect(String.localizedTasksCount(for: 2) == "2 Задачи")
        #expect(String.localizedTasksCount(for: 4) == "4 Задачи")
        #expect(String.localizedTasksCount(for: 5) == "5 Задач")
        #expect(String.localizedTasksCount(for: 11) == "11 Задач")
        #expect(String.localizedTasksCount(for: 21) == "21 Задача")
        #expect(String.localizedTasksCount(for: 24) == "24 Задачи")
        #expect(String.localizedTasksCount(for: 25) == "25 Задач")
    }

    @Test("formattedTaskDate formats with day/month/year")
    func dateFormattedTaskDate() throws {
        var components = DateComponents()
        components.year = 2026
        components.month = 8
        components.day = 17
        let calendar = Calendar(identifier: .gregorian)
        let date = try #require(calendar.date(from: components))

        let formatted = date.formattedTaskDate

        #expect(formatted == "17/08/26")
    }
}
