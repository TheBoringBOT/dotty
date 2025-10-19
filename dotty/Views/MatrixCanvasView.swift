//
//  MatrixCanvasView.swift
//  dotty
//
//  Created by Gareth Richards on 2025-10-19.
//

import SwiftUI

/// A decision matrix canvas view that displays a 2x2 quadrant grid.
///
/// Features:
/// - Configurable height
/// - Inner content grows to fill available space
/// - Clean 2x2 grid with quadrant labels
/// - Prepared for drag-and-drop todo items (future)
/// - Minimal, clean design
struct MatrixCanvasView: View {
    /// The decision matrix defining labels and scoring
    let matrix: any DecisionMatrix

    /// Height of the canvas
    let height: CGFloat

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Background
                backgroundColor

                // 2x2 Grid
                quadrantGrid

                // Axis labels
                axisLabels
            }
            .frame(width: geometry.size.width, height: height)
        }
        .frame(height: height)
    }

    // MARK: - Background

    private var backgroundColor: some View {
        Color.gray.opacity(0.05)
            .ignoresSafeArea(edges: .top)
    }

    // MARK: - Quadrant Grid

    private var quadrantGrid: some View {
        GeometryReader { geometry in
            let halfWidth = geometry.size.width / 2
            let halfHeight = geometry.size.height / 2

            ZStack {
                // Quadrant backgrounds
                Group {
                    // Top Left
                    quadrantRectangle(for: .topLeft)
                        .frame(width: halfWidth, height: halfHeight)
                        .position(x: halfWidth / 2, y: halfHeight / 2)

                    // Top Right
                    quadrantRectangle(for: .topRight)
                        .frame(width: halfWidth, height: halfHeight)
                        .position(x: halfWidth + halfWidth / 2, y: halfHeight / 2)

                    // Bottom Left
                    quadrantRectangle(for: .bottomLeft)
                        .frame(width: halfWidth, height: halfHeight)
                        .position(x: halfWidth / 2, y: halfHeight + halfHeight / 2)

                    // Bottom Right
                    quadrantRectangle(for: .bottomRight)
                        .frame(width: halfWidth, height: halfHeight)
                        .position(x: halfWidth + halfWidth / 2, y: halfHeight + halfHeight / 2)
                }

                // Grid lines
                gridLines
            }
        }
    }

    private func quadrantRectangle(for quadrant: Quadrant) -> some View {
        ZStack {
            quadrantColor(for: quadrant)
                .opacity(0.08)

            // Quadrant label
            VStack(spacing: 4) {
                Text(matrix.quadrantLabel(for: quadrant))
                    .font(.customCaption)
                    .fontWeight(.medium)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            .padding(8)
        }
    }

    private var gridLines: some View {
        GeometryReader { geometry in
            Path { path in
                let width = geometry.size.width
                let height = geometry.size.height

                // Vertical center line
                path.move(to: CGPoint(x: width / 2, y: 0))
                path.addLine(to: CGPoint(x: width / 2, y: height))

                // Horizontal center line
                path.move(to: CGPoint(x: 0, y: height / 2))
                path.addLine(to: CGPoint(x: width, y: height / 2))
            }
            .stroke(Color.gray.opacity(0.3), lineWidth: 1)
        }
    }

    // MARK: - Axis Labels

    private var axisLabels: some View {
        GeometryReader { geometry in
            let width = geometry.size.width
            let height = geometry.size.height

            ZStack {
                // X-axis label (bottom)
                Text(matrix.xAxisLabel)
                    .font(.customCaption2)
                    .foregroundStyle(.tertiary)
                    .position(x: width / 2, y: height - 20)

                // Y-axis label (left, rotated)
                Text(matrix.yAxisLabel)
                    .font(.customCaption2)
                    .foregroundStyle(.tertiary)
                    .rotationEffect(.degrees(-90))
                    .position(x: 20, y: height / 2)
            }
        }
    }

    // MARK: - Colors

    private func quadrantColor(for quadrant: Quadrant) -> Color {
        // Color-code quadrants based on priority for Eisenhower matrix
        // These match the badge colors in TodoItemView
        switch quadrant {
        case .topRight:
            return .red // Highest priority
        case .topLeft:
            return .orange
        case .bottomRight:
            return .yellow
        case .bottomLeft:
            return .blue // Lowest priority
        }
    }
}

// MARK: - Preview

#Preview("Eisenhower Matrix") {
    VStack(spacing: 0) {
        MatrixCanvasView(
            matrix: EisenhowerMatrix(),
            height: 400
        )

        Spacer()
    }
    .ignoresSafeArea(edges: .top)
}

#Preview("Tall Matrix") {
    VStack(spacing: 0) {
        MatrixCanvasView(
            matrix: EisenhowerMatrix(),
            height: 600
        )

        Spacer()
    }
    .ignoresSafeArea(edges: .top)
}
