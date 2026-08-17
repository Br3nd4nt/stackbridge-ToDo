//
//  DateFormatter+Extensions.swift
//  ToDo
//
//  Created by br3nd4nt on 17.08.2026.
//

import Foundation

extension DateFormatter {
    static let taskDateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd/MM/yy"
        formatter.locale = Locale(identifier: "ru_RU")
        return formatter
    }()
}

extension Date {
    var formattedTaskDate: String {
        DateFormatter.taskDateFormatter.string(from: self)
    }
}
