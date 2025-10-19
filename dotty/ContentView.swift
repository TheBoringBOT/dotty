//
//  ContentView.swift
//  dotty
//
//  Created by Gareth Richards on 2025-10-18.
//

import SwiftUI
import SwiftData

/// Main view for Dotty app featuring parallax scrolling layout: matrix canvas with todo list overlay.
struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var todos: [Todo]

    // Current matrix for scoring/sorting
    private let currentMatrix = EisenhowerMatrix()

    // Matrix height - adjust this to control canvas size
    private let matrixHeight: CGFloat = 400

    // Track scroll offset for parallax effect
    @State private var scrollOffset: CGFloat = 0

    // Parallax strength - how much slower the matrix moves (higher = more lag)
    private let parallaxStrength: CGFloat = 0.6

    // Settings sheet presentation
    @State private var showSettings = false

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                // Matrix canvas with parallax offset - moves slower than scroll
                MatrixCanvasView(
                    matrix: currentMatrix,
                    height: matrixHeight
                )
                .offset(y: scrollOffset * parallaxStrength)
                .zIndex(0)

                // Todo list with rounded top corners and background
                VStack(spacing: 0) {
                    // List header with add button
                    listHeader

                    // Todo list
                    TodoListView(
                        todos: todos,
                        matrix: currentMatrix
                    )
                    .frame(minHeight: 600) // Ensure list is tall enough to scroll
                }
                .background(
                    Color(uiColor: .systemBackground)
                        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                )
                .zIndex(1) // Keep list above matrix
                .offset(y: -32) // Overlap with matrix so list slides over it
            }
        }
        .scrollIndicators(.hidden)
        .onScrollGeometryChange(for: CGFloat.self) { geometry in
            // Return the content offset (y position)
            geometry.contentOffset.y
        } action: { oldValue, newValue in
            // Update our scroll offset state
            scrollOffset = newValue
        }
        .ignoresSafeArea(edges: .top)
        .overlay(alignment: .bottom) {
            // Debug overlay
            VStack(spacing: 4) {
                Text("scrollOffset: \(String(format: "%.1f", scrollOffset))")
                    .font(.system(size: 12, weight: .medium, design: .monospaced))
                Text("matrix offset: \(String(format: "%.1f", max(0, -scrollOffset * parallaxStrength)))")
                    .font(.system(size: 12, weight: .medium, design: .monospaced))
                Text("parallax strength: \(String(format: "%.1f", parallaxStrength))")
                    .font(.system(size: 12, weight: .medium, design: .monospaced))
            }
            .padding(12)
            .background(.black.opacity(0.8))
            .foregroundStyle(.white)
            .clipShape(RoundedRectangle(cornerRadius: 8))
            .padding(.bottom, 20)
        }
    }

    // MARK: - List Header

    private var listHeader: some View {
        HStack {
            Spacer()

            // Settings button
            Button {
                showSettings = true
            } label: {
                Image(systemName: "gearshape.fill")
                    .font(.system(size: 28))
                    .foregroundStyle(.black)
            }
            .accessibilityLabel("Settings")

            // Add todo button
            Button(action: addTodo) {
                Image(systemName: "plus.circle.fill")
                    .font(.system(size: 32))
                    .foregroundStyle(.black)
            }
            .accessibilityLabel("Add Todo")
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .sheet(isPresented: $showSettings) {
            SettingsView()
        }
    }

    // MARK: - Actions

    private func addTodo() {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            // Create new todo in bottom-left quadrant (lowest priority by default)
            let newTodo = Todo(text: "New Todo", positionX: 0.25, positionY: 0.25)
            modelContext.insert(newTodo)
        }
    }
}

// MARK: - Scroll Offset Tracking

/// PreferenceKey for tracking scroll offset
private struct ScrollOffsetPreferenceKey: PreferenceKey {
    static var defaultValue: CGFloat = 0

    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}

// MARK: - Preview

#Preview {
    ContentView()
        .modelContainer(for: Todo.self, inMemory: true)
}
