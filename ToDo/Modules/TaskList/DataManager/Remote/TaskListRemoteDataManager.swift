//
//  TaskListRemoteDataManager.swift
//  ToDo
//
//  Created by br3nd4nt on 17.08.2026.
//

import Foundation

final class TaskListRemoteDataManager: TaskListRemoteDataManagerInputProtocol {
    // MARK: - Properties
    weak var remoteRequestHandler: TaskListRemoteDataManagerOutputProtocol?
    private let networkService: NetworkServiceProtocol

    // MARK: - Initializer
    init(networkService: NetworkServiceProtocol = NetworkService.shared) {
        self.networkService = networkService
    }

    // MARK: - Public Methods
    func fetchRemoteTodos() {
        networkService.fetchTodos { [weak self] result in
            guard let self else { return }
            switch result {
            case .success(let response):
                self.remoteRequestHandler?.onTodosFetched(response.todos)
            case .failure(let error):
                self.remoteRequestHandler?.onError(error)
            }
        }
    }
}
