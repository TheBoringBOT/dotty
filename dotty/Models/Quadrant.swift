//
//  Quadrant.swift
//  dotty
//
//  Created by Gareth Richards on 2025-10-19.
//

import Foundation

/// Represents one of four quadrants in a 2x2 decision matrix.
///
/// The quadrant is computed from a todo's (x, y) position on the canvas:
/// - x < 0.5 = left side, x >= 0.5 = right side
/// - y < 0.5 = bottom half, y >= 0.5 = top half
enum Quadrant: String, Codable, CaseIterable {
    case topLeft = "top_left"
    case topRight = "top_right"
    case bottomLeft = "bottom_left"
    case bottomRight = "bottom_right"

    /// Compute quadrant from normalized canvas position
    /// - Parameters:
    ///   - x: Horizontal position (0.0 = left, 1.0 = right)
    ///   - y: Vertical position (0.0 = bottom, 1.0 = top)
    /// - Returns: The quadrant containing this position
    static func from(x: Double, y: Double) -> Quadrant {
        switch (x >= 0.5, y >= 0.5) {
        case (false, true):
            return .topLeft
        case (true, true):
            return .topRight
        case (false, false):
            return .bottomLeft
        case (true, false):
            return .bottomRight
        }
    }

    /// Display name for debugging
    var displayName: String {
        switch self {
        case .topLeft:
            return "Top Left"
        case .topRight:
            return "Top Right"
        case .bottomLeft:
            return "Bottom Left"
        case .bottomRight:
            return "Bottom Right"
        }
    }
}
