//
//  TodoStatus.swift
//  dotty
//
//  Created by Gareth Richards on 2025-10-19.
//

import Foundation

/// Represents the current state of a todo item.
enum TodoStatus: String, Codable, CaseIterable {
    /// Todo has not been started
    case todo = "todo"

    /// Todo is currently being worked on
    case inProgress = "in_progress"

    /// Todo has been completed
    case done = "done"

    /// Display name for UI
    var displayName: String {
        switch self {
        case .todo:
            return "To Do"
        case .inProgress:
            return "In Progress"
        case .done:
            return "Done"
        }
    }

    /// Symbol name for SF Symbols
    var systemImage: String {
        switch self {
        case .todo:
            return "circle"
        case .inProgress:
            return "circle.lefthalf.filled"
        case .done:
            return "checkmark.circle.fill"
        }
    }
}
