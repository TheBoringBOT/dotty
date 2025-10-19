//
//  Todo.swift
//  dotty
//
//  Created by Gareth Richards on 2025-10-19.
//

import Foundation
import SwiftData

/// A todo item that can be positioned on a decision matrix canvas and displayed in a list.
///
/// ## CloudKit Compatibility
/// This model is designed to work with SwiftData's automatic CloudKit sync:
/// - No `@Attribute(.unique)` on id (CloudKit doesn't support unique constraints)
/// - All relationships would be optional (none currently defined)
/// - No manual CloudKit metadata needed (ckRecordData, needsSync, etc.)
///
/// ## Position-Based Priority
/// The todo's priority is derived from its position on the canvas:
/// - `positionX` and `positionY` are the source of truth (0.0-1.0 normalized)
/// - `quadrant` is computed from position
/// - `sortOrder` is calculated using the current DecisionMatrix's scoring algorithm
///
/// See ARCHITECTURE.md for detailed explanation of the matrix scoring system.
@Model
final class Todo {
    /// Unique identifier
    /// Note: Not marked as .unique because CloudKit doesn't support it during concurrent sync
    var id: UUID

    /// Todo text content (when using typed input)
    var text: String

    /// PencilKit drawing data (when using handwritten input)
    /// Stored as encoded PKDrawing data
    var drawing: Data?

    /// Normalized horizontal position on canvas (0.0 = left edge, 1.0 = right edge)
    /// For new todos not yet placed on canvas, this defaults to 0.25 (bottom-left quadrant)
    var positionX: Double

    /// Normalized vertical position on canvas (0.0 = bottom edge, 1.0 = top edge)
    /// For new todos not yet placed on canvas, this defaults to 0.25 (bottom-left quadrant)
    var positionY: Double

    /// Current status of the todo
    var status: TodoStatus

    /// When this todo was created
    var createdDate: Date

    /// When this todo was last modified
    var modifiedDate: Date

    // MARK: - Computed Properties

    /// The quadrant this todo currently occupies on the canvas
    var quadrant: Quadrant {
        Quadrant.from(x: positionX, y: positionY)
    }

    // MARK: - Initialization

    /// Create a new todo with typed text
    /// - Parameters:
    ///   - text: The todo text
    ///   - positionX: Initial X position (default: 0.25 = bottom-left quadrant)
    ///   - positionY: Initial Y position (default: 0.25 = bottom-left quadrant)
    init(text: String, positionX: Double = 0.25, positionY: Double = 0.25) {
        self.id = UUID()
        self.text = text
        self.drawing = nil
        self.positionX = positionX
        self.positionY = positionY
        self.status = .todo
        self.createdDate = Date()
        self.modifiedDate = Date()
    }

    /// Create a new todo with a PencilKit drawing
    /// - Parameters:
    ///   - drawing: Encoded PKDrawing data
    ///   - positionX: Initial X position (default: 0.25 = bottom-left quadrant)
    ///   - positionY: Initial Y position (default: 0.25 = bottom-left quadrant)
    init(drawing: Data, positionX: Double = 0.25, positionY: Double = 0.25) {
        self.id = UUID()
        self.text = "" // Empty text for drawn todos
        self.drawing = drawing
        self.positionX = positionX
        self.positionY = positionY
        self.status = .todo
        self.createdDate = Date()
        self.modifiedDate = Date()
    }

    // MARK: - Methods

    /// Calculate sort order using the specified decision matrix
    /// - Parameter matrix: The matrix type to use for scoring
    /// - Returns: Sort order value (higher = higher priority)
  func sortOrder(using matrix: any DecisionMatrix) -> Double {
        return matrix.calculateSortOrder(x: positionX, y: positionY)
    }

    /// Update the position and refresh modification date
    /// - Parameters:
    ///   - x: New X position (0.0-1.0)
    ///   - y: New Y position (0.0-1.0)
    func updatePosition(x: Double, y: Double) {
        self.positionX = max(0.0, min(1.0, x)) // Clamp to 0-1 range
        self.positionY = max(0.0, min(1.0, y))
        self.modifiedDate = Date()
    }

    /// Update the status and refresh modification date
    /// - Parameter newStatus: The new status
    func updateStatus(_ newStatus: TodoStatus) {
        self.status = newStatus
        self.modifiedDate = Date()
    }

    /// Update the text content and refresh modification date
    /// - Parameter newText: The new text
    func updateText(_ newText: String) {
        self.text = newText
        self.modifiedDate = Date()
    }

    /// Check if this todo has handwritten content
    var hasDrawing: Bool {
        return drawing != nil
    }
}
