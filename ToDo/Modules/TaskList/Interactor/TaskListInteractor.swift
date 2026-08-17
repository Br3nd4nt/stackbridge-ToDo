//
//  TaskListInteractor.swift
//  ToDo
//

import Foundation

public final class TaskListInteractor: TaskListInteractorInputProtocol {
    // MARK: - Properties
    public weak var presenter: TaskListInteractorOutputProtocol?
    public var localDataManager: TaskListLocalDataManagerInputProtocol?
    public var remoteDataManager: TaskListRemoteDataManagerInputProtocol?

    private let userDefaults: UserDefaults
    private let initialFetchKey = "hasLoadedInitialTodosKey"

    // MARK: - Initializer
    public init(
        localDataManager: TaskListLocalDataManagerInputProtocol? = nil,
        remoteDataManager: TaskListRemoteDataManagerInputProtocol? = nil,
        userDefaults: UserDefaults = .standard
    ) {
        self.localDataManager = localDataManager
        self.remoteDataManager = remoteDataManager
        self.userDefaults = userDefaults
    }

    // MARK: - TaskListInteractorInputProtocol
    public func fetchTasks() {
        let hasLoaded = userDefaults.bool(forKey: initialFetchKey)

        localDataManager?.countTasks { [weak self] count in
            guard let self = self else { return }
            if count == 0 && !hasLoaded {
                self.remoteDataManager?.fetchRemoteTodos()
            } else {
                self.loadLocalTasks()
            }
        }
    }

    public func searchTasks(query: String) {
        localDataManager?.searchTasks(query: query) { [weak self] result in
            guard let self = self else { return }
            switch result {
            case .success(let tasks):
                self.presenter?.didFetchTasks(tasks)
            case .failure(let error):
                self.presenter?.didFailToFetchTasks(with: error)
            }
        }
    }

    public func toggleTaskCompletion(task: TaskItem) {
        localDataManager?.toggleTaskCompletion(id: task.id) { [weak self] result in
            guard let self = self else { return }
            switch result {
            case .success(let updated):
                self.presenter?.didUpdateTask(updated)
            case .failure(let error):
                self.presenter?.didFailToPerformOperation(with: error)
            }
        }
    }

    public func deleteTask(task: TaskItem) {
        localDataManager?.deleteTask(id: task.id) { [weak self] result in
            guard let self = self else { return }
            switch result {
            case .success:
                self.presenter?.didDeleteTask(id: task.id)
            case .failure(let error):
                self.presenter?.didFailToPerformOperation(with: error)
            }
        }
    }

    public func saveTask(_ task: TaskItem) {
        localDataManager?.saveTask(task) { [weak self] result in
            guard let self = self else { return }
            switch result {
            case .success(let saved):
                self.presenter?.didUpdateTask(saved)
            case .failure(let error):
                self.presenter?.didFailToPerformOperation(with: error)
            }
        }
    }

    // MARK: - Private Methods
    private func loadLocalTasks() {
        localDataManager?.fetchTasks { [weak self] result in
            guard let self = self else { return }
            switch result {
            case .success(let tasks):
                self.presenter?.didFetchTasks(tasks)
            case .failure(let error):
                self.presenter?.didFailToFetchTasks(with: error)
            }
        }
    }
}

// MARK: - TaskListRemoteDataManagerOutputProtocol
extension TaskListInteractor: TaskListRemoteDataManagerOutputProtocol {
    public func onTodosFetched(_ dtos: [TodoDTO]) {
        let tasks = dtos.map { $0.toDomain() }
        localDataManager?.saveTasks(tasks) { [weak self] result in
            guard let self = self else { return }
            self.userDefaults.set(true, forKey: self.initialFetchKey)
            switch result {
            case .success(let savedTasks):
                self.presenter?.didFetchTasks(savedTasks)
            case .failure:
                // If bulk save failed, still present loaded tasks or empty
                self.loadLocalTasks()
            }
        }
    }

    public func onError(_ error: NetworkError) {
        // Fallback to local store on network error
        loadLocalTasks()
    }
}
