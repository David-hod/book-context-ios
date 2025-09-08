# SwiftData Migration Setup - Developer Guide
**CRITICAL: Must implement from Day 1 - No exceptions**

## WARNING: Why This Matters
If you don't set up VersionedSchema from the beginning and try to add it later, your app **will crash** with "Cannot use staged migration with an unknown model version" when users update. This affects production apps and has no workaround.

## CRITICAL: What You Must Do

### 1. **ALWAYS Start with VersionedSchema**
```swift
enum AppSchemaV1: VersionedSchema {
    // REQUIRED: Version identifier
    static var versionIdentifier = Schema.Version(1, 0, 0)
    
    // REQUIRED: List ALL models here
    static var models: [any PersistentModel.Type] {
        [User.self, Post.self]
    }
    
    // Define models as nested classes
    @Model
    final class User {
        @Attribute(.unique) var id: UUID
        var name: String
        var email: String?
        var createdAt: Date
        
        init(name: String) {
            self.id = UUID()
            self.name = name
            self.createdAt = Date()
        }
    }
}
```

### 2. **Create Migration Plan (Even If Empty)**
```swift
enum AppMigrationPlan: SchemaMigrationPlan {
    static var schemas: [any VersionedSchema.Type] {
        [AppSchemaV1.self] // Add V2, V3 later
    }
    
    static var stages: [MigrationStage] {
        [] // Add migration stages later
    }
}
```

### 3. **Set Up ModelContainer Correctly**
```swift
// Create type aliases for current use
typealias User = AppSchemaV1.User
typealias Post = AppSchemaV1.Post

// Configure container
let container = try ModelContainer(
    for: User.self, Post.self, // Use aliases, NOT schema types
    migrationPlan: AppMigrationPlan.self
)
```

### 4. **For Future Schema Changes**
```swift
// Create V2 when you need changes
enum AppSchemaV2: VersionedSchema {
    static var versionIdentifier = Schema.Version(2, 0, 0)
    static var models: [any PersistentModel.Type] {
        [User.self, Post.self]
    }
    
    @Model
    final class User {
        @Attribute(.unique) var id: UUID
        var name: String
        var email: String?
        var phoneNumber: String? // NEW: Optional field
        var createdAt: Date
    }
}

// Update migration plan
enum AppMigrationPlan: SchemaMigrationPlan {
    static var schemas: [any VersionedSchema.Type] {
        [AppSchemaV1.self, AppSchemaV2.self]
    }
    
    static var stages: [MigrationStage] {
        [migrateV1toV2]
    }
    
    static let migrateV1toV2 = MigrationStage.lightweight(
        fromVersion: AppSchemaV1.self,
        toVersion: AppSchemaV2.self
    )
}

// Update type aliases
typealias User = AppSchemaV2.User
```

## CHECKLIST: Critical Items

**Before Writing Any SwiftData Code:**
- [ ] Created VersionedSchema with version identifier
- [ ] Listed all models in `static var models` array
- [ ] Created SchemaMigrationPlan (even if empty)
- [ ] Set up ModelContainer with migration plan
- [ ] Created type aliases for app usage
- [ ] Used `@Attribute(.unique)` for ID fields
- [ ] Made new properties optional when possible

## 📋 Model Design Best Practices

```swift
@Model
final class User {
    @Attribute(.unique) var id: UUID        // Always unique IDs
    var name: String                        // Required fields
    var email: String?                      // Optional for flexibility
    var createdAt: Date                     // Audit fields
    var updatedAt: Date
    
    // Plan relationships even if unused initially
    @Relationship(deleteRule: .cascade)
    var posts: [Post] = []
}
```

## 🚨 Common Mistakes to Avoid

1. **Don't** start without VersionedSchema - causes crashes later
2. **Don't** forget `static var models` array - required
3. **Don't** use schema types in ModelContainer - use type aliases
4. **Don't** make all properties required - use optionals for flexibility
5. **Don't** skip migration testing - test every schema change

## Migration Types

**Lightweight (Automatic):**
- Adding optional properties
- Renaming properties with `@Attribute(originalName:)`
- Adding default values

**Custom (Manual):**
```swift
static let migrateV1toV2 = MigrationStage.custom(
    fromVersion: AppSchemaV1.self,
    toVersion: AppSchemaV2.self
) { context in
    // Custom data transformation logic
}
```

## Key Takeaway
**Start with VersionedSchema from Day 1 - there's no safe way to add it later without risking user crashes.**

---
*This setup prevents the "Cannot use staged migration with an unknown model version" error that crashes production apps.*
