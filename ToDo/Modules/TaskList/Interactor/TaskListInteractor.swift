//
//  TaskListInteractor.swift
//  ToDo
//
//  Created by br3nd4nt on 17.08.2026.
//

import Foundation

final class TaskListInteractor: TaskListInteractorInputProtocol {
    // MARK: - Properties
    weak var presenter: TaskListInteractorOutputProtocol?
    var localDataManager: TaskListLocalDataManagerInputProtocol?
    var remoteDataManager: TaskListRemoteDataManagerInputProtocol?

    private let userDefaults: UserDefaults
    private let initialFetchKey = "hasLoadedInitialTodosKey"

    // MARK: - Initializer
    init(
        localDataManager: TaskListLocalDataManagerInputProtocol? = nil,
        remoteDataManager: TaskListRemoteDataManagerInputProtocol? = nil,
        userDefaults: UserDefaults = .standard
    ) {
        self.localDataManager = localDataManager
        self.remoteDataManager = remoteDataManager
        self.userDefaults = userDefaults
    }

    // MARK: - TaskListInteractorInputProtocol
    func fetchTasks() {
        let hasLoaded = userDefaults.bool(forKey: initialFetchKey)

        localDataManager?.countTasks { [weak self] count in
            guard let self else { return }
            if count == 0 && !hasLoaded {
                self.remoteDataManager?.fetchRemoteTodos()
            } else {
                self.loadLocalTasks()
            }
        }
    }

    func searchTasks(query: String) {
        localDataManager?.searchTasks(query: query) { [weak self] result in
            guard let self else { return }
            switch result {
            case .success(let tasks):
                self.presenter?.didFetchTasks(tasks)
            case .failure(let error):
                self.presenter?.didFailToFetchTasks(with: error)
            }
        }
    }

    func toggleTaskCompletion(task: TaskItem) {
        localDataManager?.toggleTaskCompletion(id: task.id) { [weak self] result in
            guard let self else { return }
            switch result {
            case .success(let updated):
                self.presenter?.didUpdateTask(updated)
            case .failure(let error):
                self.presenter?.didFailToPerformOperation(with: error)
            }
        }
    }

    func deleteTask(task: TaskItem) {
        localDataManager?.deleteTask(id: task.id) { [weak self] result in
            guard let self else { return }
            switch result {
            case .success:
                self.presenter?.didDeleteTask(id: task.id)
            case .failure(let error):
                self.presenter?.didFailToPerformOperation(with: error)
            }
        }
    }

    func saveTask(_ task: TaskItem) {
        localDataManager?.saveTask(task) { [weak self] result in
            guard let self else { return }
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
            guard let self else { return }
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
    func onTodosFetched(_ dtos: [TodoDTO]) {
        let tasks = dtos.map { $0.toDomain() }
        localDataManager?.saveTasks(tasks) { [weak self] result in
            guard let self else { return }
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

    func onError(_ error: NetworkError) {
        // Fallback to local store on network error
        loadLocalTasks()
    }
}
