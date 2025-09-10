# book-context

A modern iOS AI Books Assistant application built with Swift 6 and iOS 18, featuring intelligent PDF reading experience with AI-powered assistance, annotations, cross-book linking, and semantic search capabilities with Liquid Glass design language.

## Features

- **AI-Powered Reading** - Intelligent assistance for PDF documents
- **Cross-book Linking** - Connect related content across documents
- **Semantic Search** - Advanced search with AI understanding
- **Liquid Glass UI** - SwiftUI 6.0 with Liquid Glass design language and enhanced animations
- **iPad Optimized** - Designed primarily for iPad experience
- **Quality Code** - SwiftLint and SwiftFormat integration

## Quick Start

### Prerequisites
- **macOS 15.0+** (Sequoia)
- **Xcode 16.4+** with iOS 18+ SDK
- **Swift 6** support
- **Homebrew** (for development tools)

### Environment Setup
```bash
# Install core development tools
brew install swiftlint swiftformat

# Install Xcode build tools for enhanced development
brew install xcode-build-server  # Builds projects without needing Xcode open
brew install xcbeautify          # Pretty prints xcodebuild command output

# Verify installation
xcodebuild -version    # Should show 16.2+
swift --version        # Should show 6.1+
```

### Get Started
1. **Clone & Open:** Open `book-context.xcodeproj` in Xcode
2. **Set Swift 6:** Build Settings → Swift Language Version → Swift 6
3. **Build & Run:** `Cmd+R` to run on iPad simulator

## Project Structure

```
book-context/
├── book-context/                 # Main iOS app
│   ├── ContentView.swift         # Main UI implementation  
│   ├── book_contextApp.swift     # App entry point
│   └── Item.swift               # SwiftData model
├── book-contextTests/           # Unit tests
├── book-contextUITests/         # UI tests
├── Scripts/                     # Development automation
├── .swiftlint.yml              # Code quality rules
├── .swiftformat                # Code formatting config
└── buildServer.json            # Build server configuration
```

## Development Workflow

### Daily Development
```bash
# Code quality validation
swiftlint --strict
swiftformat --lint .

# Build and test with enhanced output (recommended for terminal development)
xcodebuild test -scheme book-context | xcbeautify

# Build for iPad simulator
xcodebuild build -scheme book-context -destination "platform=iOS Simulator,id=D06655DC-8DE1-48D9-8F82-B5720C11E2D7" | xcbeautify
```

### Development Phases
1. **COMPLETE Phase 1: Foundation** - Project setup and iPad configuration (complete)
2. **NEXT Phase 2: AI Books Features** - Core PDF reading with AI assistance (next)
3. **PLANNED Phase 3: Advanced Features** - Cross-book linking, semantic search, etc.

## Getting Started

### 1. Implement AI Books Features  
Begin implementing:
- PDF document loading and rendering
- AI-powered reading assistance
- Cross-book linking capabilities
- Semantic search functionality

## Documentation

- **`SWIFTDATA_MIGRATION_GUIDE.md`** - Critical SwiftData setup and migration best practices
- **`AGENTS.md`** - AI agent instructions and architecture

## Requirements

- iOS 18.5+ deployment target (iPad optimized)
- Swift 6 with complete concurrency model
- SwiftUI 6.0 for modern UI patterns
- PDFKit for native PDF rendering
- SwiftLint and SwiftFormat for code quality

---

**Ready to build? Open the project in Xcode and run on iPad simulator!**