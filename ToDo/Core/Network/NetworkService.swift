//
//  NetworkService.swift
//  ToDo
//

import Foundation

public protocol NetworkServiceProtocol {
    func fetchTodos(completion: @escaping (Result<TodoListResponseDTO, NetworkError>) -> Void)
}

public final class NetworkService: NetworkServiceProtocol {
    // MARK: - Properties
    public static let shared = NetworkService()
    private let session: URLSession

    // MARK: - Initializer
    public init(session: URLSession = .shared) {
        self.session = session
    }

    // MARK: - Public Methods
    public func fetchTodos(completion: @escaping (Result<TodoListResponseDTO, NetworkError>) -> Void) {
        let url = Endpoints.todosURL

        let task = session.dataTask(with: url) { data, response, error in
            if let error = error {
                DispatchQueue.main.async {
                    completion(.failure(.transportError(error.localizedDescription)))
                }
                return
            }

            if let httpResponse = response as? HTTPURLResponse, !(200...299).contains(httpResponse.statusCode) {
                DispatchQueue.main.async {
                    completion(.failure(.serverError(httpResponse.statusCode)))
                }
                return
            }

            guard let data = data, !data.isEmpty else {
                DispatchQueue.main.async {
                    completion(.failure(.noData))
                }
                return
            }

            do {
                let decoded = try JSONDecoder().decode(TodoListResponseDTO.self, from: data)
                DispatchQueue.main.async {
                    completion(.success(decoded))
                }
            } catch {
                DispatchQueue.main.async {
                    completion(.failure(.decodingError(error.localizedDescription)))
                }
            }
        }
        task.resume()
    }
}
