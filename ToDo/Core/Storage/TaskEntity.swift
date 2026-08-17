//
//  TaskEntity.swift
//  ToDo
//
//  Created by br3nd4nt on 17.08.2026.
//

import Foundation
import CoreData

@objc(TaskEntity)
class TaskEntity: NSManagedObject {
    // MARK: - Core Data Properties
    @NSManaged var id: UUID?
    @NSManaged var title: String?
    @NSManaged var taskDescription: String?
    @NSManaged var createdAt: Date?
    @NSManaged var isCompleted: Bool

    // MARK: - Fetch Request
    @nonobjc class func fetchRequest() -> NSFetchRequest<TaskEntity> {
        NSFetchRequest<TaskEntity>(entityName: "TaskEntity")
    }

    // MARK: - Mapping Methods
    /// Converts NSManagedObject to immutable domain struct
    func toDomain() -> TaskItem? {
        guard let id,
              let title,
              let createdAt else {
            return nil
        }
        return TaskItem(
            id: id,
            title: title,
            taskDescription: taskDescription,
            createdAt: createdAt,
            isCompleted: isCompleted
        )
    }

    /// Populates NSManagedObject from domain model
    func update(from task: TaskItem) {
        self.id = task.id
        self.title = task.title
        self.taskDescription = task.taskDescription
        self.createdAt = task.createdAt
        self.isCompleted = task.isCompleted
    }
}
