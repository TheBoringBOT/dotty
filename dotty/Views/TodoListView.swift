//
//  TodoListView.swift
//  dotty
//
//  Created by Gareth Richards on 2025-10-19.
//

import SwiftUI
import SwiftData

/// A list view displaying todos sorted by matrix priority with swipe-to-delete.
///
/// This component handles:
/// - Displaying todos sorted by the current decision matrix
/// - Swipe-to-delete gestures with confirmation
/// - Empty state when no todos exist
/// - Smooth animations for add/delete operations
struct TodoListView: View {
    /// All todos from SwiftData
    let todos: [Todo]

    /// Current decision matrix for sorting
  let matrix: any DecisionMatrix

    /// SwiftData model context for deletions
    @Environment(\.modelContext) private var modelContext

    var body: some View {
        Group {
            if sortedTodos.isEmpty {
                emptyState
            } else {
                todoList
            }
        }
    }

    // MARK: - Todo List

    private var todoList: some View {
        List {
            ForEach(sortedTodos) { todo in
                TodoItemView(todo: todo)
                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                        deleteButton(for: todo)
                    }
                    .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 4, trailing: 16))
                    .listRowSeparator(.hidden)
            }
        }
        .listStyle(.plain)
        .animation(.easeInOut, value: sortedTodos.count)
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "checklist")
                .font(.system(size: 60))
                .foregroundStyle(.tertiary)

            Text("No Todos Yet")
                .font(.customTitle2)
                .foregroundStyle(.secondary)

            Text("Tap the + button to create your first todo")
                .font(.customSubheadline)
                .foregroundStyle(.tertiary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
    }

    // MARK: - Swipe Actions

    private func deleteButton(for todo: Todo) -> some View {
        Button(role: .destructive) {
            deleteTodo(todo)
        } label: {
            Label("Delete", systemImage: "trash")
        }
    }

    // MARK: - Sorting

    /// Todos sorted by matrix priority (highest first)
    private var sortedTodos: [Todo] {
        todos.sorted {
            $0.sortOrder(using: matrix) > $1.sortOrder(using: matrix)
        }
    }

    // MARK: - Actions

    private func deleteTodo(_ todo: Todo) {
        withAnimation {
            modelContext.delete(todo)
        }
    }
}

// MARK: - Preview

#Preview("With Todos") {
    let container = try! ModelContainer(
        for: Todo.self,
        configurations: ModelConfiguration(isStoredInMemoryOnly: true)
    )

    let context = container.mainContext

    // Add sample todos
    let todo1 = Todo(text: "High priority task", positionX: 0.75, positionY: 0.75)
    let todo2 = Todo(text: "Medium priority task with longer text that wraps to multiple lines", positionX: 0.25, positionY: 0.75)
    let todo3 = Todo(text: "Low priority task", positionX: 0.25, positionY: 0.25)

    todo2.updateStatus(.inProgress)
    todo3.updateStatus(.done)

    context.insert(todo1)
    context.insert(todo2)
    context.insert(todo3)

    return TodoListView(
        todos: [todo1, todo2, todo3],
        matrix: EisenhowerMatrix()
    )
    .modelContainer(container)
}

#Preview("Empty State") {
    let container = try! ModelContainer(
        for: Todo.self,
        configurations: ModelConfiguration(isStoredInMemoryOnly: true)
    )

    return TodoListView(
        todos: [],
        matrix: EisenhowerMatrix()
    )
    .modelContainer(container)
}
