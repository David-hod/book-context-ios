# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

iOS AI Books Assistant application built with Swift 6 and iOS 18, featuring intelligent PDF reading with AI assistance, annotations, cross-book linking, and semantic search. Designed primarily for iPad with Liquid Glass design language.

## Build & Development Commands

```bash
# Build project (for terminal development)
xcodebuild build -scheme book-context -destination "platform=iOS Simulator,id=D06655DC-8DE1-48D9-8F82-B5720C11E2D7" | xcbeautify

# Run tests
xcodebuild test -scheme book-context | xcbeautify

# Code quality checks
swiftlint --strict
swiftformat --lint .

# Apply formatting
swiftformat .
```

## Architecture

### Feature-Based Structure

The codebase follows a clean feature-based architecture with MVVM pattern:

- **Features/**: Feature modules organized by domain
  - **AIAssistance/**: AI conversation system for PDF context
    - Models: `Conversation`, `ConversationMessage`
    - Services: `ConversationService`, `MockConversationService`
    - ViewModels: `ConversationViewModel`
    - Views: `ConversationView` with reusable components
  - **Library/**: Book management and library view
    - Models: `Book` (currently struct, not persisted)
    - Services: `PDFCoverService`, `CoverImageCache`
    - ViewModels: `LibraryViewModel`
  - **Reading/**: PDF reading and rendering
    - Services: `PDFDocumentService`
    - ViewModels: `PDFReaderViewModel`
    - Views: `PDFReaderView` with PDFKit integration

- **Shared/**: Reusable components across features
  - Components: `BookCover`
  - Styles: `ButtonStyles`, `ProgressViewStyles`, `Icons`
  - Utilities: `CoverRepository`

- **Application/**: App entry point (`book_contextApp.swift`)

### Key Design Patterns

1. **MVVM**: ViewModels manage state, Views are declarative SwiftUI
2. **Service Layer**: Services encapsulate business logic (PDFDocumentService, ConversationService)
3. **Repository Pattern**: `CoverRepository` abstracts data access
4. **Dependency Injection**: Services injected into ViewModels
5. **Modern Navigation**: Uses `NavigationLink(value:)` + `navigationDestination(for:)` pattern

## Critical Code Standards

### Logging
- **NEVER use `print()`** - each class must have its own `static let logger = Logger(subsystem: "com.bookcontext.app", category: "ClassName")`
- Import `OSLog` at the top of files that need logging

### Icons & UI
- **Don't hardcode SF Symbols in source** - define all icons in `Shared/Styles/Icons.swift`

### SwiftData Persistence
- **CRITICAL**: Read `SWIFTDATA_MIGRATION_GUIDE.md` before adding any persistent models
- **Must use VersionedSchema from day 1** - no exceptions
- Always create `SchemaMigrationPlan` even if initially empty
- Use type aliases for current schema versions

### Code Changes
- **Never make changes unless explicitly requested** - default to conversation only
- **Always validate** changes after making them
- Prefer **few high-quality tests** over many tests

## Technology Stack

- **Swift 6** with complete concurrency model and strict concurrency checking
- **SwiftUI 6.0** for all UI
- **PDFKit** for native PDF rendering
- **iOS 18.5+** deployment target (iPad optimized)
- **OSLog** for structured logging
- **SwiftLint** and **SwiftFormat** for code quality

## Current Development Phase

- **Phase 1**: Foundation (COMPLETE) - Project setup, iPad configuration
- **Phase 2**: AI Books Features (ACTIVE) - PDF reading, AI assistance, conversations
- **Phase 3**: Advanced Features (PLANNED) - Cross-book linking, semantic search

## Important Notes

- The app preloads sample PDFs on launch via `CoverRepository.preloadSamplePDFsIfNeeded()`
- Current `Book` model is a struct (not persisted) - will need SwiftData migration when persistence is added
- AI conversation uses mock service (`MockConversationService`) - real API integration pending
- Design system uses Liquid Glass aesthetic with custom animations and blur effects
