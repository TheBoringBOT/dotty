# Dotty - Minimalistic Decision Matrix Todo List

## Project Overview

Dotty is a minimalistic todo list app that combines visual decision matrix organization with traditional list management. Inspired by Notion's clean aesthetic, it provides an intuitive way to prioritize tasks using spatial visualization.

### Key Concept: Dual-View Interface

The app features a unique dual-view design:
- **Decision Matrix Canvas (Top)**: Visual spatial representation where todos can be dragged and positioned across quadrants
- **Traditional List View (Bottom)**: Linear todo list that reflects the priority/categorization from the canvas

Both views show the same data - items dragged on the canvas automatically update their position in the list, and vice versa. This provides flexibility: use the canvas for strategic planning and the list for quick task completion.

### Core Features

- Drag-and-drop todos across a decision matrix canvas
- Apple Pencil Pro support with advanced gestures
- Multiple decision matrix frameworks (Eisenhower, Impact/Effort, etc.)
- Customizable themes
- CloudKit synchronization across iPad, iPhone, and Mac
- iPad-first design (primary), with iPhone and Mac support

### Platform Targets

1. **iPad** (Primary) - Optimized for Apple Pencil Pro and canvas interactions
2. **iPhone** - Adapted UI for smaller screens
3. **Mac** - Full-featured desktop experience

## Tech Stack

- **SwiftUI**: Native UI framework
- **SwiftData**: Local data persistence
- **CloudKit**: Cross-device synchronization
- **PencilKit**: Apple Pencil Pro integration and canvas rendering
- **Xcode 15+**: Development environment
- **iOS 17+**: Minimum deployment target

## Architecture

### Current State

The project currently uses a basic SwiftData setup with a simple `Item` model. This will be expanded to support:

1. Rich todo data model with spatial positioning
2. Decision matrix configuration
3. Theme customization
4. CloudKit integration for sync

### Planned Structure

```
dotty/
├── App/
│   └── dottyApp.swift              # App entry point
├── Models/
│   ├── Todo.swift                  # Todo item with position data
│   ├── DecisionMatrix.swift        # Matrix configuration
│   ├── Theme.swift                 # Theme definitions
│   └── CloudKitModels/             # CloudKit-specific models
├── Views/
│   ├── DualView.swift              # Main dual-view container
│   ├── MatrixCanvas/
│   │   ├── MatrixCanvasView.swift  # Canvas rendering
│   │   ├── TodoItemView.swift      # Draggable todo on canvas
│   │   └── QuadrantView.swift      # Matrix quadrants
│   ├── ListView/
│   │   ├── TodoListView.swift      # Traditional list
│   │   └── TodoRowView.swift       # Individual list items
│   └── Settings/
│       ├── MatrixSelector.swift    # Choose matrix type
│       └── ThemeSelector.swift     # Choose theme
├── ViewModels/
│   ├── TodoViewModel.swift         # Todo management & sync logic
│   └── CanvasViewModel.swift       # Canvas state & positioning
├── Services/
│   ├── CloudKitService.swift       # CloudKit sync operations
│   ├── PencilManager.swift         # Pencil Pro gesture handling
│   └── ThemeManager.swift          # Theme application
└── Utilities/
    ├── Extensions/                 # SwiftUI extensions
    └── Constants.swift             # App-wide constants
```

## Development Workflow

### Code Style & Conventions

1. **Naming**:
   - Views: `*View.swift` (e.g., `MatrixCanvasView.swift`)
   - ViewModels: `*ViewModel.swift`
   - Services: `*Service.swift` or `*Manager.swift`
   - Models: Descriptive nouns (e.g., `Todo.swift`, `DecisionMatrix.swift`)

2. **SwiftUI Best Practices**:
   - Use `@Observable` for ViewModels (iOS 17+)
   - Extract complex views into separate files
   - Keep view bodies under 10 lines when possible
   - Use view extensions for modifiers

3. **File Organization**:
   - Group related files in folders
   - Keep model files separate from views
   - Services should be protocol-based for testing

### Working with the Dual-View System

The dual-view is the core of the app. Key principles:

1. **Single Source of Truth**: Todo data includes both list properties and canvas position
2. **Bidirectional Updates**: Changes in either view update the underlying model
3. **Position → Priority**: Canvas quadrant determines list priority/category indicators
4. **List Order**: Todos are sorted by priority derived from canvas position

Example data flow:
```
User drags todo on canvas → Update todo.position →
Recalculate todo.quadrant → Update todo.priority →
List view re-sorts automatically
```

### Testing Strategy

1. **Unit Tests**:
   - Data model calculations (position → priority)
   - Matrix quadrant determination
   - Sync conflict resolution logic

2. **UI Tests**:
   - Drag-and-drop interactions
   - View synchronization
   - Navigation flows

3. **Sync Tests**:
   - CloudKit merge conflicts
   - Offline changes sync
   - Multi-device scenarios

### Development Commands

```bash
# Run on iPad simulator
open dotty.xcodeproj
# Select iPad Pro 12.9" simulator and run

# Run tests
cmd+U in Xcode

# Clean build
cmd+shift+K
```

## Key Implementation Areas

### 1. CloudKit Synchronization

**Strategy**: Use CloudKit with SwiftData as local cache

**Key Considerations**:
- Each `Todo` maps to a `CKRecord` with recordType "Todo"
- Use `CKModifyRecordsOperation` for batch syncs
- Store `CKRecord.systemFields` encoded in SwiftData for conflict resolution
- Subscribe to remote changes using `CKDatabaseSubscription`

**Conflict Resolution**:
- Last-write-wins for text content
- Position conflicts: prefer device that last modified
- Deletion wins over updates
- Maintain `modifiedDate` timestamp for resolution

**Offline Handling**:
- Queue changes locally in SwiftData
- Retry failed operations on network restore
- Show sync status indicator in UI
- Handle partial syncs gracefully

**Implementation Checklist**:
- [ ] Set up CloudKit container in Xcode capabilities
- [ ] Define CloudKit schema matching `Todo` model
- [ ] Implement `CloudKitService` with upload/download methods
- [ ] Add `CKRecord` encoding/decoding to models
- [ ] Set up database subscription for push notifications
- [ ] Implement conflict resolution logic
- [ ] Add offline queue management
- [ ] Test multi-device sync scenarios

### 2. Apple Pencil Pro Integration

**Gestures to Support**:
- **Drag**: Move todos on canvas
- **Tap**: Select/edit todo
- **Squeeze**: Quick action (e.g., mark complete)
- **Barrel Roll**: Rotate or cycle through options
- **Hover**: Show preview or priority indicators

**Implementation Approach**:
- Use `PencilKit` for low-level pencil input
- `UIHoverGestureRecognizer` for hover effects
- Detect pencil vs finger using `UITouch.type`
- Enable `PencilKit.PKToolPicker` for drawing annotations (future feature)

**Haptic Feedback**:
- Light tap when dragging over quadrant boundary
- Success haptic when dropping todo
- Selection feedback on tap

**Code Pattern**:
```swift
// Detect Pencil Pro squeeze gesture
.onContinuousHover { phase in
    // Handle hover state
}
.gesture(
    DragGesture(minimumDistance: 0)
        .onChanged { value in
            if value.isPencil {
                // Pencil-specific drag handling
            }
        }
)
```

### 3. Canvas Interactions

**Drag-and-Drop System**:
- Use SwiftUI's `.draggable()` and `.dropDestination()` modifiers
- Support dragging from list to canvas and canvas to list
- Show drop preview while dragging
- Animate todo movement smoothly

**Positioning Logic**:
- Canvas divided into quadrants (2x2 grid for MVP)
- Calculate which quadrant based on drop coordinates
- Snap to grid or allow freeform (configurable)
- Handle overlapping todos (stack or spread)

**Visual Feedback**:
- Highlight quadrant on hover
- Pulsing animation when priority changes
- Color-coded quadrants based on matrix type
- Shadow/elevation for dragged items

**Priority Calculation**:
```swift
enum Priority: Int, Comparable {
    case critical = 4    // Top-right: Urgent + Important
    case high = 3        // Top-left: Not Urgent + Important
    case medium = 2      // Bottom-right: Urgent + Not Important
    case low = 1         // Bottom-left: Not Urgent + Not Important
}
```

**Synchronization**:
- Update `todo.position` on drop
- Recalculate `todo.quadrant` from position
- Set `todo.priority` from quadrant
- List view observes priority changes and re-sorts
- Animate list reordering

### 4. Theming System

**Theme Structure**:
```swift
struct AppTheme {
    let id: UUID
    let name: String
    let colorScheme: ColorScheme

    // Canvas colors
    let canvasBackground: Color
    let quadrantColors: [Color]  // 4 colors for quadrants

    // List colors
    let listBackground: Color
    let todoBackground: Color
    let textColor: Color

    // Accent colors
    let accentColor: Color
    let priorityColors: [Priority: Color]

    // Typography
    let fontFamily: String
    let titleFont: Font
    let bodyFont: Font
}
```

**Built-in Themes** (MVP):
1. **Light**: Clean white/gray Notion-inspired
2. **Dark**: High contrast dark mode
3. **Minimal**: Monochrome with subtle accents

**Theme Application**:
- Use SwiftUI environment for theme injection
- Support system light/dark mode override
- Save selected theme in UserDefaults
- Sync theme preference via CloudKit (optional)

**Custom Themes** (Post-MVP):
- Allow users to create custom color schemes
- Color picker for each element
- Share themes via export/import

## Decision Matrix System

### Eisenhower Matrix (Default)

The classic urgent/important matrix:

```
┌─────────────────────┬─────────────────────┐
│  Not Urgent +       │   Urgent +          │
│  Important          │   Important         │
│  (Schedule)         │   (Do First)        │
│  Priority: High     │   Priority: Critical│
├─────────────────────┼─────────────────────┤
│  Not Urgent +       │   Urgent +          │
│  Not Important      │   Not Important     │
│  (Eliminate)        │   (Delegate)        │
│  Priority: Low      │   Priority: Medium  │
└─────────────────────┴─────────────────────┘
```

### Additional Matrix Types (Configurable)

1. **Impact/Effort Matrix**:
   - Y-axis: High Impact ↔ Low Impact
   - X-axis: Low Effort ↔ High Effort
   - Prioritize: High Impact + Low Effort

2. **Value/Complexity Matrix**:
   - Y-axis: High Value ↔ Low Value
   - X-axis: Low Complexity ↔ High Complexity

3. **Risk/Reward Matrix** (Future):
   - Y-axis: High Reward ↔ Low Reward
   - X-axis: Low Risk ↔ High Risk

### Adding New Matrix Types

1. Define matrix in `DecisionMatrix.swift`:
```swift
struct DecisionMatrix {
    let id: UUID
    let name: String
    let xAxis: AxisDefinition
    let yAxis: AxisDefinition
    let quadrantLabels: [String]  // 4 labels
    let priorityMap: [Quadrant: Priority]
}
```

2. Update `MatrixCanvasView` to render axis labels
3. Recalculate priorities when switching matrix types
4. Store selected matrix per-user in preferences

## Data Models

### Todo Model

```swift
@Model
final class Todo {
    var id: UUID
    var text: String
    var isCompleted: Bool
    var createdDate: Date
    var modifiedDate: Date

    // Canvas position
    var positionX: Double?  // nil = not on canvas (list only)
    var positionY: Double?
    var quadrant: Quadrant?

    // Derived priority
    var priority: Priority

    // CloudKit sync
    var ckRecordData: Data?  // Encoded CKRecord.systemFields
    var needsSync: Bool

    // Optional metadata
    var notes: String?
    var tags: [String]

    init(text: String) {
        self.id = UUID()
        self.text = text
        self.isCompleted = false
        self.createdDate = Date()
        self.modifiedDate = Date()
        self.priority = .low
        self.needsSync = true
    }
}
```

### Decision Matrix Model

```swift
struct DecisionMatrix: Codable, Identifiable {
    let id: UUID
    let name: String
    let xAxisLabel: String
    let yAxisLabel: String
    let quadrants: [QuadrantDefinition]

    struct QuadrantDefinition: Codable {
        let position: Quadrant
        let label: String
        let priority: Priority
        let color: String  // Hex color
    }
}

enum Quadrant: String, Codable {
    case topLeft, topRight, bottomLeft, bottomRight
}
```

### Theme Model

```swift
struct Theme: Codable, Identifiable {
    let id: UUID
    let name: String
    let isBuiltIn: Bool

    // Color definitions (stored as hex strings)
    let canvasBackground: String
    let quadrantColors: [String]
    let listBackground: String
    let todoBackground: String
    let textColor: String
    let accentColor: String
    let priorityColors: [Int: String]  // Priority.rawValue: Color
}
```

### CloudKit Schema

**Record Types**:

1. **Todo**:
   - `text`: String
   - `isCompleted`: Int64 (0/1)
   - `createdDate`: Date/Time
   - `modifiedDate`: Date/Time
   - `positionX`: Double (optional)
   - `positionY`: Double (optional)
   - `quadrant`: String (optional)
   - `priority`: Int64
   - `notes`: String (optional)
   - `tags`: List<String>

2. **UserPreferences** (optional):
   - `selectedMatrixID`: String
   - `selectedThemeID`: String
   - `lastSyncDate`: Date/Time

## Development Guidelines

### When to Use SwiftUI vs PencilKit

**Use SwiftUI**:
- Traditional list view (always)
- Matrix grid/quadrant rendering
- Simple drag-and-drop with `.draggable()`
- UI controls and settings
- Most of the app UI

**Use PencilKit**:
- If implementing freeform drawing on todos (future feature)
- Advanced pencil gesture detection (squeeze, barrel roll)
- Canvas with complex pencil interactions
- Annotation layer on matrix (future)

**Current MVP**: Primarily SwiftUI with basic PencilKit gesture detection

### Performance Considerations

**Canvas Rendering**:
- Limit initial render to ~50 todos on canvas
- Use `LazyVStack` in list view for thousands of todos
- Debounce drag updates (update position on drag end, not during)
- Cache quadrant calculations

**Sync Performance**:
- Batch CloudKit operations (max 400 records per operation)
- Sync on app foreground, not constantly
- Use background fetch for periodic sync
- Show progress indicator for large syncs

**Memory Management**:
- Unload off-screen list items
- Release canvas resources when not visible
- Profile with Instruments for leaks

### Accessibility

**VoiceOver Support**:
- Label all interactive elements
- Provide custom actions for drag-and-drop
- Announce priority changes
- Support matrix navigation via keyboard (Mac)

**Dynamic Type**:
- Respect system font size
- Test with largest accessibility sizes
- Scale canvas appropriately

**Color Blindness**:
- Don't rely solely on color for priority
- Use icons/shapes in addition to colors
- Provide high-contrast theme option

### Responsive Design (iPad First)

**iPad**:
- Full dual-view: canvas top, list bottom (60/40 split)
- Support landscape and portrait
- Utilize full screen space
- Optimize for 11" and 12.9" sizes

**iPhone**:
- Tab-based navigation: Canvas tab + List tab
- Or collapsible sections (canvas swipe up to reveal)
- Simplified matrix on smaller screens

**Mac**:
- Sidebar with list, main canvas area
- Keyboard shortcuts for navigation
- Support trackpad gestures
- Menu bar for settings/matrix selection

## Getting Started

### Setup

1. Clone the repository
2. Open `dotty.xcodeproj` in Xcode 15+
3. Select iPad simulator or device
4. Build and run (Cmd+R)

### CloudKit Setup

1. Enable CloudKit capability in Xcode:
   - Target → Signing & Capabilities → + CloudKit
2. Create container or use default
3. Set up CloudKit schema in CloudKit Dashboard:
   - Visit developer.apple.com/icloud/dashboard
   - Create record types matching models above
4. Enable push notifications for sync

### First Implementation Steps

1. **Expand Data Model**: Update `Item.swift` to `Todo.swift` with full properties
2. **Create Dual View**: Split `ContentView` into matrix canvas + list views
3. **Implement Drag-and-Drop**: Add draggable todos with quadrant detection
4. **Add Matrix Definition**: Create `DecisionMatrix` model with Eisenhower matrix
5. **Implement Priority Logic**: Calculate priority from canvas position
6. **Add Basic Theme**: Create light/dark theme switcher
7. **CloudKit Integration**: Set up sync service and test on 2 devices

## Future Enhancements

- [ ] Recurring todos
- [ ] Subtasks/checklists
- [ ] Collaboration (shared matrices)
- [ ] Analytics/insights on productivity
- [ ] Widget for quick task entry
- [ ] Siri shortcuts
- [ ] Apple Watch companion
- [ ] Export to calendar
- [ ] Drawing/annotations with Pencil Pro
- [ ] Custom matrix creation
- [ ] Time tracking per todo
- [ ] Focus mode integration

## Resources

- [SwiftUI Documentation](https://developer.apple.com/documentation/swiftui/)
- [SwiftData Guide](https://developer.apple.com/documentation/swiftdata)
- [CloudKit Framework](https://developer.apple.com/documentation/cloudkit)
- [PencilKit Documentation](https://developer.apple.com/documentation/pencilkit)
- [Apple Pencil Pro Features](https://developer.apple.com/documentation/uikit/touches_presses_and_gestures/adopting_the_latest_features_of_apple_pencil)

## License

[Add your license here]

## Contact

[Add your contact/support information]
