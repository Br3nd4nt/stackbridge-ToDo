//
//  TaskListRemoteDataManager.swift
//  ToDo
//

import Foundation

public final class TaskListRemoteDataManager: TaskListRemoteDataManagerInputProtocol {
    // MARK: - Properties
    public weak var remoteRequestHandler: TaskListRemoteDataManagerOutputProtocol?
    private let networkService: NetworkServiceProtocol

    // MARK: - Initializer
    public init(networkService: NetworkServiceProtocol = NetworkService.shared) {
        self.networkService = networkService
    }

    // MARK: - Public Methods
    public func fetchRemoteTodos() {
        networkService.fetchTodos { [weak self] result in
            guard let self = self else { return }
            switch result {
            case .success(let response):
                self.remoteRequestHandler?.onTodosFetched(response.todos)
            case .failure(let error):
                self.remoteRequestHandler?.onError(error)
            }
        }
    }
}
