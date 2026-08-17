//
//  Endpoints.swift
//  ToDo
//
//  Created by br3nd4nt on 17.08.2026.
//

import Foundation

enum Endpoints {
    static var todosURL: URL {
        guard let url = URL(string: "https://dummyjson.com/todos") else {
            fatalError("Invalid todos URL")
        }
        return url
    }
}
