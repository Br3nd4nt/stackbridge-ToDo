//
//  TaskEntity.swift
//  ToDo
//

import Foundation
import CoreData

@objc(TaskEntity)
public class TaskEntity: NSManagedObject {
    // MARK: - Core Data Properties
    @NSManaged public var id: UUID?
    @NSManaged public var title: String?
    @NSManaged public var taskDescription: String?
    @NSManaged public var createdAt: Date?
    @NSManaged public var isCompleted: Bool

    // MARK: - Fetch Request
    @nonobjc public class func fetchRequest() -> NSFetchRequest<TaskEntity> {
        return NSFetchRequest<TaskEntity>(entityName: "TaskEntity")
    }

    // MARK: - Mapping Methods
    /// Converts NSManagedObject to immutable domain struct
    public func toDomain() -> TaskItem? {
        guard let id = id,
              let title = title,
              let createdAt = createdAt else {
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
    public func update(from task: TaskItem) {
        self.id = task.id
        self.title = task.title
        self.taskDescription = task.taskDescription
        self.createdAt = task.createdAt
        self.isCompleted = task.isCompleted
    }
}
