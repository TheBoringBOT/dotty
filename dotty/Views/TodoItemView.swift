//
//  TodoItemView.swift
//  dotty
//
//  Created by Gareth Richards on 2025-10-19.
//

import SwiftUI
import SwiftData

/// A view representing a single todo item with inline editing capabilities.
///
/// Features:
/// - Editable text field that grows with content
/// - Status icon button (tap to cycle through states)
/// - Quadrant position badge
/// - Swipe-to-delete support (handled by parent List)
/// - Prepared for PencilKit drawing display (future)
struct TodoItemView: View {
    /// The todo item to display and edit
    let todo: Todo

    /// SwiftData model context for saving changes
    @Environment(\.modelContext) private var modelContext

    /// Local state for text editing
    @State private var editedText: String = ""

    /// Track if the text field is focused
    @FocusState private var isTextFieldFocused: Bool

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            // Status icon button
            statusButton
                .padding(.top, 4) // Align with text baseline

            // Main content area
            VStack(alignment: .leading, spacing: 8) {
                // Editable text field
                textField

                // Metadata row
                metadataRow
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.vertical, 8)
        .contentShape(Rectangle()) // Make entire row tappable
        .onAppear {
            // Initialize edited text when view appears
            if editedText.isEmpty {
                editedText = todo.text
            }
        }
    }

    // MARK: - Status Button

    private var statusButton: some View {
        Button {
            cycleStatus()
        } label: {
            Image(systemName: todo.status.systemImage)
                .font(.title3)
                .foregroundStyle(statusColor)
                .frame(width: 28, height: 28)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Status: \(todo.status.displayName)")
        .accessibilityHint("Tap to change status")
    }

    private var statusColor: Color {
        switch todo.status {
        case .todo:
            return .gray
        case .inProgress:
            return .blue
        case .done:
            return .green
        }
    }

    // MARK: - Text Field

    private var textField: some View {
        TextField(
            "Todo",
            text: $editedText,
            axis: .vertical
        )
        .textFieldStyle(.plain)
        .font(.customBody)
        .lineLimit(1...10) // Allow 1-10 lines (auto-grows)
        .strikethrough(todo.status == .done, color: .secondary)
        .foregroundStyle(todo.status == .done ? .secondary : .primary)
        .focused($isTextFieldFocused)
        .onSubmit {
            saveText()
        }
        .onChange(of: isTextFieldFocused) { _, isFocused in
            if !isFocused {
                saveText()
            }
        }
        .accessibilityLabel("Todo text")
    }

    // MARK: - Metadata Row

    private var metadataRow: some View {
        HStack(spacing: 12) {
            // Quadrant badge
            quadrantBadge

            Spacer()

            // Future: Add more metadata here (created date, tags, etc.)
        }
    }

    private var quadrantBadge: some View {
        HStack(spacing: 4) {
            Image(systemName: "square.grid.2x2")
                .font(.customCaption2)

            Text(quadrantLabel)
                .font(.customCaption2)
        }
        .foregroundStyle(.secondary)
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(quadrantColor.opacity(0.15))
        .clipShape(Capsule())
    }

    private var quadrantLabel: String {
        // Short labels for compact display
        switch todo.quadrant {
        case .topLeft:
            return "TL"
        case .topRight:
            return "TR"
        case .bottomLeft:
            return "BL"
        case .bottomRight:
            return "BR"
        }
    }

    private var quadrantColor: Color {
        // Color-code quadrants based on priority
        // These will match the matrix canvas colors later
        switch todo.quadrant {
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

    // MARK: - Actions

    private func cycleStatus() {
        withAnimation(.easeInOut(duration: 0.2)) {
            switch todo.status {
            case .todo:
                todo.updateStatus(.inProgress)
            case .inProgress:
                todo.updateStatus(.done)
            case .done:
                todo.updateStatus(.todo)
            }
        }
    }

    private func saveText() {
        // Only save if text actually changed
        guard editedText != todo.text else { return }

        // Don't allow empty todos
        guard !editedText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            editedText = todo.text // Revert to original
            return
        }

        withAnimation {
            todo.updateText(editedText)
        }
    }
}

// MARK: - Preview

#Preview("Todo Item") {
    List {
        TodoItemView(todo: Todo(text: "Complete project documentation", positionX: 0.75, positionY: 0.75))
        TodoItemView(todo: Todo(text: "Review pull requests", positionX: 0.25, positionY: 0.75))
            .onAppear {
                // Preview with in-progress status
                if let todo = try? ModelContext(
                    ModelContainer(for: Todo.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
                ).fetch(FetchDescriptor<Todo>()).first {
                    todo.updateStatus(.inProgress)
                }
            }
        TodoItemView(todo: Todo(text: "Fix SwiftData migration\nWith multiple lines\nTo show auto-growing text field", positionX: 0.25, positionY: 0.25))
    }
    .listStyle(.plain)
}
