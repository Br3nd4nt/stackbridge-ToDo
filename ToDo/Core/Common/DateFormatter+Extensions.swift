//
//  DateFormatter+Extensions.swift
//  ToDo
//

import Foundation

extension DateFormatter {
    public static let taskDateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd/MM/yy"
        formatter.locale = Locale(identifier: "ru_RU")
        return formatter
    }()
}

extension Date {
    public var formattedTaskDate: String {
        DateFormatter.taskDateFormatter.string(from: self)
    }
}
