//
//  NetworkError.swift
//  ToDo
//

import Foundation

public enum NetworkError: Error, LocalizedError, Equatable {
    case invalidURL
    case noData
    case decodingError(String)
    case serverError(Int)
    case transportError(String)

    public var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Неверный URL адрес"
        case .noData:
            return "Сервер вернул пустой ответ"
        case .decodingError(let msg):
            return "Ошибка декодирования: \(msg)"
        case .serverError(let code):
            return "Ошибка сервера (\(code))"
        case .transportError(let msg):
            return msg
        }
    }
}
