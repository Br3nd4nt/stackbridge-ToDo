//
//  Endpoints.swift
//  ToDo
//

import Foundation

public enum Endpoints {
    public static var todosURL: URL {
        guard let url = URL(string: "https://dummyjson.com/todos") else {
            fatalError("Invalid todos URL")
        }
        return url
    }
}
