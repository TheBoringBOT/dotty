//
//  TodoSchemaV1.swift
//  dotty
//
//  Created by Gareth Richards on 2025-10-19.
//

import Foundation
import SwiftData

/// Version 1.0.0 of the Todo data model schema.
///
/// This is the initial schema version for Dotty. Future schema versions should be
/// defined as separate enums (TodoSchemaV2, TodoSchemaV3, etc.) and migration paths
/// should be defined in a MigrationPlan.
///
/// ## Schema Versioning Strategy:
/// - Each major schema change gets a new version enum
/// - Migration plans handle transformations between versions
/// - See ARCHITECTURE.md for detailed migration guidelines
///
/// ## CloudKit Compatibility:
/// This schema is designed to work with SwiftData's automatic CloudKit sync.
/// All models follow CloudKit constraints (no unique constraints, optional relationships).
enum TodoSchemaV1: VersionedSchema {
    /// Semantic version identifier for this schema
    static var versionIdentifier = Schema.Version(1, 0, 0)

    /// All model types included in this schema version
    static var models: [any PersistentModel.Type] {
        [Todo.self]
    }

    /// Todo model for schema version 1.0.0
    ///
    /// This matches the current Todo model defined in Todo.swift.
    /// When creating v2, copy this definition here and modify Todo.swift for the new version.
    @Model
    final class Todo {
        var id: UUID
        var text: String
        var drawing: Data?
        var positionX: Double
        var positionY: Double
        var status: TodoStatus
        var createdDate: Date
        var modifiedDate: Date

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

        init(drawing: Data, positionX: Double = 0.25, positionY: Double = 0.25) {
            self.id = UUID()
            self.text = ""
            self.drawing = drawing
            self.positionX = positionX
            self.positionY = positionY
            self.status = .todo
            self.createdDate = Date()
            self.modifiedDate = Date()
        }
    }
}

// MARK: - Future Migration Plan Template

/// Migration plan for Todo model schema changes.
///
/// When creating v2, uncomment and implement this:
///
/// ```swift
/// enum TodoMigrationPlan: SchemaMigrationPlan {
///     static var schemas: [any VersionedSchema.Type] {
///         [TodoSchemaV1.self, TodoSchemaV2.self]
///     }
///
///     static var stages: [MigrationStage] {
///         [migrateV1toV2]
///     }
///
///     static let migrateV1toV2 = MigrationStage.custom(
///         fromVersion: TodoSchemaV1.self,
///         toVersion: TodoSchemaV2.self,
///         willMigrate: nil,
///         didMigrate: { context in
///             // Custom migration logic
///             let todos = try context.fetch(FetchDescriptor<TodoSchemaV2.Todo>())
///             for todo in todos {
///                 // Transform data as needed
///             }
///             try context.save()
///         }
///     )
/// }
/// ```
///
/// Then update ModelContainer initialization in dottyApp.swift:
/// ```swift
/// let container = try ModelContainer(
///     for: Todo.self,
///     migrationPlan: TodoMigrationPlan.self
/// )
/// ```
