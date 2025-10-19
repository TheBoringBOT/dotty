//
//  DecisionMatrix.swift
//  dotty
//
//  Created by Gareth Richards on 2025-10-19.
//

import Foundation

/// Protocol defining how a decision matrix interprets spatial position into priority/sort order.
///
/// Each matrix type (Eisenhower, Impact/Effort, etc.) implements this protocol to provide
/// its own scoring logic. This allows the same Todo data (with x, y coordinates) to be
/// interpreted differently by different matrix types.
///
/// See ARCHITECTURE.md for detailed explanation of the matrix scoring system.
protocol DecisionMatrix: Identifiable {
    /// Unique identifier for this matrix type
    var id: UUID { get }

    /// Display name shown in UI (e.g., "Eisenhower Matrix", "Impact/Effort")
    var name: String { get }

    /// Label for the horizontal axis (e.g., "Urgency", "Effort")
    /// Value increases from left (0.0) to right (1.0)
    var xAxisLabel: String { get }

    /// Label for the vertical axis (e.g., "Importance", "Impact")
    /// Value increases from bottom (0.0) to top (1.0)
    var yAxisLabel: String { get }

    /// Calculate sort order from canvas position.
    ///
    /// This is the core function that defines how this matrix type prioritizes tasks.
    /// Higher scores = higher priority = appears earlier in the sorted list.
    ///
    /// - Parameters:
    ///   - x: Horizontal position (0.0 = left edge, 1.0 = right edge)
    ///   - y: Vertical position (0.0 = bottom edge, 1.0 = top edge)
    /// - Returns: Sort order score (typically 0.0-1.0, but can be negative or >1.0)
    ///
    /// Example (Eisenhower Matrix):
    /// ```
    /// func calculateSortOrder(x: Double, y: Double) -> Double {
    ///     return (y * 0.6) + (x * 0.4)  // Weight importance > urgency
    /// }
    /// ```
    func calculateSortOrder(x: Double, y: Double) -> Double

    /// Provide a descriptive label for each quadrant.
    ///
    /// Used in the UI to show users what each area of the matrix represents.
    ///
    /// - Parameter quadrant: The quadrant to label
    /// - Returns: Human-readable label (e.g., "Do First", "Schedule")
    func quadrantLabel(for quadrant: Quadrant) -> String
}
