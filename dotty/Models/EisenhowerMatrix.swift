//
//  EisenhowerMatrix.swift
//  dotty
//
//  Created by Gareth Richards on 2025-10-19.
//

import Foundation

/// The classic Eisenhower Matrix (also known as the Urgent-Important Matrix).
///
/// This matrix helps prioritize tasks based on two dimensions:
/// - **X-axis (Urgency):** How time-sensitive is this task?
/// - **Y-axis (Importance):** How much does this task contribute to long-term goals?
///
/// ## Quadrants:
/// ```
/// ┌─────────────────────────────────┬─────────────────────────────────┐
/// │  Not Urgent + Important         │  Urgent + Important             │
/// │  "Schedule"                     │  "Do First"                     │
/// │  Score: 0.6                     │  Score: 1.0                     │
/// ├─────────────────────────────────┼─────────────────────────────────┤
/// │  Not Urgent + Not Important     │  Urgent + Not Important         │
/// │  "Eliminate"                    │  "Delegate"                     │
/// │  Score: 0.0                     │  Score: 0.4                     │
/// └─────────────────────────────────┴─────────────────────────────────┘
/// ```
///
/// ## Scoring Strategy:
/// Importance is weighted more heavily than urgency (60/40 split), because
/// important tasks contribute more to long-term success than merely urgent ones.
///
/// See ARCHITECTURE.md for detailed explanation.
struct EisenhowerMatrix: DecisionMatrix {
    let id = UUID()
    let name = "Eisenhower Matrix"
    let xAxisLabel = "Urgency"
    let yAxisLabel = "Importance"

    /// Weight given to importance in the scoring formula
    private let importanceWeight = 0.6

    /// Weight given to urgency in the scoring formula
    private let urgencyWeight = 0.4

    func calculateSortOrder(x: Double, y: Double) -> Double {
        // Higher importance (y) is more valuable than higher urgency (x)
        return (y * importanceWeight) + (x * urgencyWeight)
    }

    func quadrantLabel(for quadrant: Quadrant) -> String {
        switch quadrant {
        case .topRight:
            // Urgent + Important
            return "Do First"
        case .topLeft:
            // Not Urgent + Important
            return "Schedule"
        case .bottomRight:
            // Urgent + Not Important
            return "Delegate"
        case .bottomLeft:
            // Not Urgent + Not Important
            return "Eliminate"
        }
    }

    /// Provides advice for each quadrant
    func quadrantDescription(for quadrant: Quadrant) -> String {
        switch quadrant {
        case .topRight:
            return "Critical tasks that need immediate attention"
        case .topLeft:
            return "Important work that should be planned and scheduled"
        case .bottomRight:
            return "Tasks that are time-sensitive but don't contribute to your goals"
        case .bottomLeft:
            return "Tasks that waste time and should be eliminated"
        }
    }
}
