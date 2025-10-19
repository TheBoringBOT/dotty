# Dotty Architecture Decisions

This document records key architectural decisions made during the development of Dotty, a minimalistic decision matrix todo list app.

---

## Table of Contents

1. [Matrix Scoring System](#matrix-scoring-system)
2. [SwiftData + CloudKit Integration](#swiftdata--cloudkit-integration)
3. [Data Migration Strategy](#data-migration-strategy)

---

## Matrix Scoring System

### Decision Date
October 2025

### Context
Dotty uses a dual-view interface: a decision matrix canvas at the top and a traditional list below. Items can be positioned anywhere on the canvas, and different matrix types (Eisenhower, Impact/Effort, etc.) need to interpret these positions differently to determine priority and list ordering.

### Problem
We needed to decide how to store priority information for todos:

**Option 1:** Fixed priority strings/enums (low, medium, high, critical)
- ❌ Doesn't work with multiple matrix types
- ❌ Loses spatial information when switching matrices
- ❌ Can't distinguish between items in the same priority level

**Option 2:** Numeric score calculated at runtime
- ❌ Need to store the score formula
- ❌ Complex to maintain
- ❌ Doesn't preserve user's spatial intent

**Option 3:** Store raw position, derive everything else (CHOSEN)
- ✅ Matrix-agnostic storage
- ✅ Switching matrices re-scores automatically
- ✅ Granular sorting (exact position matters)
- ✅ Preserves user intent spatially

### Decision

**We store normalized (x, y) coordinates (0.0 to 1.0) and compute everything else on demand.**

#### Data Model
```swift
@Model
class Todo {
    var positionX: Double  // 0.0 = left, 1.0 = right
    var positionY: Double  // 0.0 = bottom, 1.0 = top

    // Computed from position
    var quadrant: Quadrant {
        switch (positionX > 0.5, positionY > 0.5) {
        case (false, true): return .topLeft
        case (true, true): return .topRight
        case (false, false): return .bottomLeft
        case (true, false): return .bottomRight
        }
    }

    func sortOrder(using matrix: DecisionMatrix) -> Double {
        return matrix.calculateSortOrder(x: positionX, y: positionY)
    }
}
```

#### Protocol-Based Design
Each matrix type implements the `DecisionMatrix` protocol:

```swift
protocol DecisionMatrix {
    var id: UUID { get }
    var name: String { get }
    var xAxisLabel: String { get }
    var yAxisLabel: String { get }

    // Core scoring function
    func calculateSortOrder(x: Double, y: Double) -> Double

    // UI labels
    func quadrantLabel(for quadrant: Quadrant) -> String
}
```

### Examples

#### Eisenhower Matrix (Urgent/Important)

**Axes:**
- X-axis: Urgency (0 = not urgent, 1 = urgent)
- Y-axis: Importance (0 = not important, 1 = important)

**Scoring Formula:**
```swift
func calculateSortOrder(x: Double, y: Double) -> Double {
    let importanceWeight = 0.6
    let urgencyWeight = 0.4
    return (y * importanceWeight) + (x * urgencyWeight)
}
```

**Results:**
```
┌─────────────────────────────────┬─────────────────────────────────┐
│  Top-Left (x:0, y:1)            │  Top-Right (x:1, y:1)           │
│  Not Urgent + Important         │  Urgent + Important             │
│  "Schedule"                     │  "Do First"                     │
│  Score: 0.6                     │  Score: 1.0                     │
├─────────────────────────────────┼─────────────────────────────────┤
│  Bottom-Left (x:0, y:0)         │  Bottom-Right (x:1, y:0)        │
│  Not Urgent + Not Important     │  Urgent + Not Important         │
│  "Eliminate"                    │  "Delegate"                     │
│  Score: 0.0                     │  Score: 0.4                     │
└─────────────────────────────────┴─────────────────────────────────┘
```

**List Ordering:** Highest score first → Do First (1.0), Schedule (0.6), Delegate (0.4), Eliminate (0.0)

#### Impact/Effort Matrix

**Axes:**
- X-axis: Effort (0 = low effort, 1 = high effort)
- Y-axis: Impact (0 = low impact, 1 = high impact)

**Scoring Formula:**
```swift
func calculateSortOrder(x: Double, y: Double) -> Double {
    // Prioritize high impact, penalize high effort
    return y - (x * 0.3)
}
```

**Results:**
```
┌─────────────────────────────────┬─────────────────────────────────┐
│  Top-Left (x:0, y:1)            │  Top-Right (x:1, y:1)           │
│  Low Effort + High Impact       │  High Effort + High Impact      │
│  "Quick Wins"                   │  "Major Projects"               │
│  Score: 1.0                     │  Score: 0.7                     │
├─────────────────────────────────┼─────────────────────────────────┤
│  Bottom-Left (x:0, y:0)         │  Bottom-Right (x:1, y:0)        │
│  Low Effort + Low Impact        │  High Effort + Low Impact       │
│  "Fill Ins"                     │  "Time Wasters"                 │
│  Score: 0.0                     │  Score: -0.3                    │
└─────────────────────────────────┴─────────────────────────────────┘
```

**List Ordering:** Quick Wins (1.0), Major Projects (0.7), Fill Ins (0.0), Time Wasters (-0.3)

### Benefits

1. **Matrix Independence:** Same todo data works with any matrix type
2. **Instant Re-prioritization:** Switch matrix → list re-sorts immediately
3. **Granular Ordering:** Two items in the same quadrant can have different priorities based on exact position
4. **Extensibility:** Add new matrices by implementing the protocol
5. **User Intent Preservation:** Dragging items is meaningful across matrix changes

### Usage in Code

```swift
// In ListView
let currentMatrix: DecisionMatrix = EisenhowerMatrix()
let sortedTodos = todos.sorted {
    $0.sortOrder(using: currentMatrix) > $1.sortOrder(using: currentMatrix)
}

// Switch matrix → automatic re-sort
currentMatrix = ImpactEffortMatrix()
// List updates automatically with new ordering
```

---

## SwiftData + CloudKit Integration

### Decision Date
October 2025

### Context
Dotty needs to sync todos across iPad, iPhone, and Mac using iCloud. We evaluated manual CloudKit implementation vs SwiftData's built-in sync.

### Decision

**Use SwiftData's automatic CloudKit sync (iOS 17+)**

Reference: [Apple Documentation - Syncing Model Data Across Devices](https://developer.apple.com/documentation/swiftdata/syncing-model-data-across-a-persons-devices)

### Implementation

#### 1. Xcode Capabilities
Add two capabilities to the project:
- **iCloud:** Enable CloudKit, create/select container `iCloud.com.dotty.app`
- **Background Modes:** Enable "Remote notifications" for silent sync updates

#### 2. CloudKit-Compatible Schema

SwiftData models must follow CloudKit constraints:

**✅ Allowed:**
- Basic types: String, Int, Double, Bool, Date, Data, UUID
- Optional properties
- Optional relationships with explicit inverses
- Arrays of basic types

**❌ Not Allowed:**
- `@Attribute(.unique)` - CloudKit doesn't enforce uniqueness during concurrent sync
- Non-optional relationships - CloudKit requires all relationships to be optional
- `.deny` delete rule - CloudKit can't support this during async sync

#### 3. Model Design

```swift
@Model
class Todo {
    // ✅ UUID without .unique constraint
    var id: UUID

    // ✅ Basic types
    var text: String
    var drawing: Data?
    var positionX: Double
    var positionY: Double
    var status: TodoStatus
    var createdDate: Date
    var modifiedDate: Date

    // ❌ No CloudKit metadata needed!
    // SwiftData handles: ckRecordData, needsSync, changeTag automatically

    init(text: String, positionX: Double, positionY: Double) {
        self.id = UUID()
        self.text = text
        self.drawing = nil
        self.positionX = positionX
        self.positionY = positionY
        self.status = .todo
        self.createdDate = Date()
        self.modifiedDate = Date()
    }
}
```

#### 4. CloudKit Schema Initialization (DEBUG only)

In `dottyApp.swift`, add one-time schema initialization:

```swift
#if DEBUG
try autoreleasepool {
    let desc = NSPersistentStoreDescription(url: config.url)
    let opts = NSPersistentCloudKitContainerOptions(
        containerIdentifier: "iCloud.com.dotty.app"
    )
    desc.cloudKitContainerOptions = opts
    desc.shouldAddStoreAsynchronously = false

    if let mom = NSManagedObjectModel.makeManagedObjectModel(for: [Todo.self]) {
        let container = NSPersistentCloudKitContainer(
            name: "Dotty",
            managedObjectModel: mom
        )
        container.persistentStoreDescriptions = [desc]
        container.loadPersistentStores { _, err in
            if let err { fatalError(err.localizedDescription) }
        }
        try container.initializeCloudKitSchema()

        if let store = container.persistentStoreCoordinator.persistentStores.first {
            try container.persistentStoreCoordinator.remove(store)
        }
    }
}
#endif
```

Run once in DEBUG to create CloudKit schema in development environment.

#### 5. Verify in CloudKit Console

1. Visit [CloudKit Console](https://icloud.developer.apple.com/dashboard)
2. Select your container
3. Navigate to Schema → Record Types
4. Verify `Todo` record type with all properties
5. Enable querying support if needed

#### 6. Production Deployment

Before releasing:
1. Test schema thoroughly in development
2. Promote schema to production in CloudKit Console
3. **Important:** CloudKit schemas are additive only - can't delete or modify fields after production promotion

### Benefits

✅ **No Manual Sync Code:** SwiftData handles all CloudKit operations
✅ **Automatic Conflict Resolution:** Built-in merge strategies
✅ **Background Sync:** Receives silent push notifications
✅ **Offline Support:** Changes queue locally and sync when online
✅ **Multi-Device:** Works across iOS, iPadOS, macOS automatically

### Tradeoffs

❌ **No Unique Constraints:** Can't enforce `@Attribute(.unique)` - must validate uniqueness in app logic if needed
❌ **Optional Relationships Only:** All relationships must be optional
❌ **Less Control:** Can't customize conflict resolution strategy
❌ **Schema Immutability:** Production schemas are additive only

### When to Use Manual CloudKit Instead

Consider manual CloudKit implementation if you need:
- Custom conflict resolution (e.g., field-level merging)
- Shared databases (collaboration between users)
- Custom record zones
- Fine-grained control over sync timing
- Complex validation during sync

For Dotty's MVP, automatic sync is sufficient.

---

## Data Migration Strategy

### Decision Date
October 2025

### Context
App data models will evolve over time. We need a strategy to migrate user data between schema versions without data loss.

### Decision

**Use SwiftData's VersionedSchema and MigrationPlan**

### Implementation

#### 1. Version Schema Definitions

Each schema version is defined as an enum:

```swift
// Current version
enum TodoSchemaV1: VersionedSchema {
    static var versionIdentifier = Schema.Version(1, 0, 0)

    static var models: [any PersistentModel.Type] {
        [Todo.self]
    }

    @Model
    class Todo {
        var id: UUID
        var text: String
        var drawing: Data?
        var positionX: Double
        var positionY: Double
        var status: TodoStatus
        var createdDate: Date
        var modifiedDate: Date
    }
}
```

#### 2. Future Schema Versions

When adding new fields:

```swift
// Example: Adding tags in v2
enum TodoSchemaV2: VersionedSchema {
    static var versionIdentifier = Schema.Version(2, 0, 0)

    static var models: [any PersistentModel.Type] {
        [Todo.self]
    }

    @Model
    class Todo {
        var id: UUID
        var text: String
        var drawing: Data?
        var positionX: Double
        var positionY: Double
        var status: TodoStatus
        var createdDate: Date
        var modifiedDate: Date
        var tags: [String] = []  // New field
    }
}
```

#### 3. Migration Plan

Define how to migrate between versions:

```swift
enum TodoMigrationPlan: SchemaMigrationPlan {
    static var schemas: [any VersionedSchema.Type] {
        [TodoSchemaV1.self, TodoSchemaV2.self]
    }

    static var stages: [MigrationStage] {
        [migrateV1toV2]
    }

    static let migrateV1toV2 = MigrationStage.custom(
        fromVersion: TodoSchemaV1.self,
        toVersion: TodoSchemaV2.self,
        willMigrate: nil,
        didMigrate: { context in
            // Custom migration logic if needed
            // For additive changes (new optional fields), automatic migration works
            let todos = try context.fetch(FetchDescriptor<TodoSchemaV2.Todo>())
            for todo in todos {
                todo.tags = []  // Initialize new field
            }
            try context.save()
        }
    )
}
```

#### 4. Use Migration Plan

```swift
let container = try ModelContainer(
    for: Todo.self,
    migrationPlan: TodoMigrationPlan.self
)
```

### Migration Guidelines

**Additive Changes (Automatic):**
- Adding new optional properties
- Adding new models
- Adding new relationships

**Custom Migration Required:**
- Renaming properties
- Changing property types
- Removing properties (set to nil/default first)
- Complex data transformations

**CloudKit Considerations:**
- CloudKit schemas are additive only in production
- Plan migrations carefully - can't rollback in production
- Test thoroughly in development environment
- Coordinate app version releases with schema changes

### Best Practices

1. **Always version schemas** from the start, even v1
2. **Test migrations** with production-like data before release
3. **Make fields optional** when possible for easier migration
4. **Keep old schema versions** in code for migration paths
5. **Document breaking changes** and migration strategy
6. **Never delete CloudKit fields** - mark as deprecated instead

---

## Future Architecture Decisions

This document will be updated as new architectural decisions are made. Key areas to document:

- Theme system architecture
- PencilKit integration strategy
- Canvas rendering optimization
- Offline-first sync patterns
- Custom matrix extensibility

---

**Document Version:** 1.0
**Last Updated:** October 2025
**Contributors:** Gareth Richards
