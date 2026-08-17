//
//  CoreDataStore.swift
//  ToDo
//
//  Created by br3nd4nt on 17.08.2026.
//

import Foundation
import CoreData

enum StorageError: Error, LocalizedError {
    case entityNotFound
    case saveFailed
    case fetchFailed

    var errorDescription: String? {
        switch self {
        case .entityNotFound:
            return "Задача не найдена"
        case .saveFailed:
            return "Не удалось сохранить изменения"
        case .fetchFailed:
            return "Не удалось загрузить задачи"
        }
    }
}

protocol CoreDataStoreProtocol {
    func fetchTasks(completion: @escaping (Result<[TaskItem], Error>) -> Void)
    func searchTasks(query: String, completion: @escaping (Result<[TaskItem], Error>) -> Void)
    func saveTask(_ task: TaskItem, completion: @escaping (Result<TaskItem, Error>) -> Void)
    func saveTasks(_ tasks: [TaskItem], completion: @escaping (Result<[TaskItem], Error>) -> Void)
    func updateTask(_ task: TaskItem, completion: @escaping (Result<TaskItem, Error>) -> Void)
    func deleteTask(id: UUID, completion: @escaping (Result<Void, Error>) -> Void)
    func toggleTaskCompletion(id: UUID, completion: @escaping (Result<TaskItem, Error>) -> Void)
    func countTasks(completion: @escaping (Int) -> Void)
}

final class CoreDataStore: CoreDataStoreProtocol {
    // MARK: - Properties
    static let shared = CoreDataStore()
    private let coreDataStack: CoreDataStackProtocol

    // MARK: - Initializer
    init(coreDataStack: CoreDataStackProtocol = CoreDataStack.shared) {
        self.coreDataStack = coreDataStack
    }

    // MARK: - Public Methods
    func fetchTasks(completion: @escaping (Result<[TaskItem], Error>) -> Void) {
        coreDataStack.performBackgroundTask { context in
            let request: NSFetchRequest<TaskEntity> = TaskEntity.fetchRequest()
            let sortDescriptor = NSSortDescriptor(key: "createdAt", ascending: false)
            request.sortDescriptors = [sortDescriptor]

            do {
                let entities = try context.fetch(request)
                let tasks = entities.compactMap { $0.toDomain() }
                DispatchQueue.main.async {
                    completion(.success(tasks))
                }
            } catch {
                DispatchQueue.main.async {
                    completion(.failure(error))
                }
            }
        }
    }

    func searchTasks(query: String, completion: @escaping (Result<[TaskItem], Error>) -> Void) {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty {
            fetchTasks(completion: completion)
            return
        }

        coreDataStack.performBackgroundTask { context in
            let request: NSFetchRequest<TaskEntity> = TaskEntity.fetchRequest()
            let titlePredicate = NSPredicate(format: "title CONTAINS[cd] %@", trimmed)
            let descPredicate = NSPredicate(format: "taskDescription CONTAINS[cd] %@", trimmed)
            request.predicate = NSCompoundPredicate(orPredicateWithSubpredicates: [titlePredicate, descPredicate])

            let sortDescriptor = NSSortDescriptor(key: "createdAt", ascending: false)
            request.sortDescriptors = [sortDescriptor]

            do {
                let entities = try context.fetch(request)
                let tasks = entities.compactMap { $0.toDomain() }
                DispatchQueue.main.async {
                    completion(.success(tasks))
                }
            } catch {
                DispatchQueue.main.async {
                    completion(.failure(error))
                }
            }
        }
    }

    func saveTask(_ task: TaskItem, completion: @escaping (Result<TaskItem, Error>) -> Void) {
        coreDataStack.performBackgroundTask { [weak self] context in
            guard let self else { return }
            let request: NSFetchRequest<TaskEntity> = TaskEntity.fetchRequest()
            request.predicate = NSPredicate(format: "id == %@", task.id as CVarArg)

            do {
                let existing = try context.fetch(request).first
                let entity = existing ?? TaskEntity(context: context)
                entity.update(from: task)
                try self.coreDataStack.saveContext(context)

                DispatchQueue.main.async {
                    completion(.success(task))
                }
            } catch {
                DispatchQueue.main.async {
                    completion(.failure(error))
                }
            }
        }
    }

    func saveTasks(_ tasks: [TaskItem], completion: @escaping (Result<[TaskItem], Error>) -> Void) {
        coreDataStack.performBackgroundTask { [weak self] context in
            guard let self else { return }
            do {
                for task in tasks {
                    let request: NSFetchRequest<TaskEntity> = TaskEntity.fetchRequest()
                    request.predicate = NSPredicate(format: "id == %@", task.id as CVarArg)
                    let existing = try context.fetch(request).first
                    let entity = existing ?? TaskEntity(context: context)
                    entity.update(from: task)
                }
                try self.coreDataStack.saveContext(context)

                DispatchQueue.main.async {
                    completion(.success(tasks))
                }
            } catch {
                DispatchQueue.main.async {
                    completion(.failure(error))
                }
            }
        }
    }

    func updateTask(_ task: TaskItem, completion: @escaping (Result<TaskItem, Error>) -> Void) {
        saveTask(task, completion: completion)
    }

    func deleteTask(id: UUID, completion: @escaping (Result<Void, Error>) -> Void) {
        coreDataStack.performBackgroundTask { [weak self] context in
            guard let self else { return }
            let request: NSFetchRequest<TaskEntity> = TaskEntity.fetchRequest()
            request.predicate = NSPredicate(format: "id == %@", id as CVarArg)

            do {
                if let entity = try context.fetch(request).first {
                    context.delete(entity)
                    try self.coreDataStack.saveContext(context)
                    DispatchQueue.main.async {
                        completion(.success(()))
                    }
                } else {
                    DispatchQueue.main.async {
                        completion(.failure(StorageError.entityNotFound))
                    }
                }
            } catch {
                DispatchQueue.main.async {
                    completion(.failure(error))
                }
            }
        }
    }

    func toggleTaskCompletion(id: UUID, completion: @escaping (Result<TaskItem, Error>) -> Void) {
        coreDataStack.performBackgroundTask { [weak self] context in
            guard let self else { return }
            let request: NSFetchRequest<TaskEntity> = TaskEntity.fetchRequest()
            request.predicate = NSPredicate(format: "id == %@", id as CVarArg)

            do {
                if let entity = try context.fetch(request).first {
                    entity.isCompleted.toggle()
                    try self.coreDataStack.saveContext(context)
                    if let updatedTask = entity.toDomain() {
                        DispatchQueue.main.async {
                            completion(.success(updatedTask))
                        }
                    } else {
                        DispatchQueue.main.async {
                            completion(.failure(StorageError.entityNotFound))
                        }
                    }
                } else {
                    DispatchQueue.main.async {
                        completion(.failure(StorageError.entityNotFound))
                    }
                }
            } catch {
                DispatchQueue.main.async {
                    completion(.failure(error))
                }
            }
        }
    }

    func countTasks(completion: @escaping (Int) -> Void) {
        coreDataStack.performBackgroundTask { context in
            let request: NSFetchRequest<TaskEntity> = TaskEntity.fetchRequest()
            do {
                let count = try context.count(for: request)
                DispatchQueue.main.async {
                    completion(count)
                }
            } catch {
                DispatchQueue.main.async {
                    completion(0)
                }
            }
        }
    }
}
