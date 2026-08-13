//
//  Note.swift
//  ToDo
//
//  Created by br3nd4nt on 13.08.2026.
//

import Foundation

struct Note: Codable {
    let id: UUID
    let title: String
    let description: String?
    let createdAt: Date
    let isCompleted: Bool
}
