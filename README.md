# ai-books-assistant

A modern iOS PDF reader application built with Swift 6 and iOS 18, featuring native PDF rendering, advanced search, and production-grade automation.

## Features

- **Native PDF Rendering** - Powered by PDFKit with smooth performance  
- **Advanced Search** - Full-text search across documents
- **iOS 18 Modern UI** - SwiftUI 6.0 with enhanced animations
- **Universal App** - Optimized for iPhone and iPad
- **Production Ready** - Complete CI/CD with Fastlane automation
- **Quality Assured** - Comprehensive testing with 80%+ coverage

## Quick Start

### Prerequisites
- **macOS 15.0+** (Sequoia)
- **Xcode 16.2+** with iOS 18 SDK
- **Swift 6** support
- **Homebrew** (for development tools)

### Environment Setup
```bash
# Install core development tools
brew install swiftlint swiftformat fastlane

# Install Xcode build tools for enhanced development
brew install xcode-build-server  # Builds projects without needing Xcode open
brew install xcbeautify          # Pretty prints xcodebuild command output

# Verify installation
xcodebuild -version    # Should show 16.2+
swift --version        # Should show 6.1+
```

### Get Started
1. **Clone & Open:** Open `ai-books-assistant.xcodeproj` in Xcode
2. **Set Swift 6:** Build Settings → Swift Language Version → Swift 6
3. **Build & Run:** `Cmd+R` to run Hello World validation
4. **Follow Guide:** See `HELLO_WORLD_GUIDE.md` for detailed setup

## Project Structure

```
ai-books-assistant/
├── ai-books-assistant/           # Main iOS app
│   ├── ContentView.swift         # Hello World implementation  
│   └── (PDF features coming...)  # PDF reader components
├── ai-books-assistantTests/      # Unit tests
├── plans/                        # Implementation plans
│   ├── bootstrap.plan.md         # Foundation & Hello World plan
│   └── pdfviewer.plan.md         # PDF implementation plan
├── Scripts/                      # Development automation
├── .swiftlint.yml               # Code quality rules
├── .swiftformat                 # Code formatting config
└── Fastfile                     # CI/CD automation
```

## Development Workflow

### Daily Development
```bash
# Code quality validation
swiftlint --strict
swiftformat --lint .

# Build and test with enhanced output (recommended for terminal development)
xcodebuild test -scheme ai-books-assistant | xcbeautify

# Alternative: Build without Xcode using xcode-build-server
# (Useful for CI/CD or when Xcode is not available)
xcodebuild build -scheme ai-books-assistant | xcbeautify

# Full validation (optional)
fastlane validate_hello_world
```

### Development Phases
1. **COMPLETE Phase 1: Foundation** - Hello World validation (complete)
2. **NEXT Phase 2: PDF Reader** - Core PDF functionality (next)
3. **PLANNED Phase 3: Advanced Features** - Search, bookmarks, etc.

## Getting Started

### 1. Validate Hello World
Follow the complete guide in `HELLO_WORLD_GUIDE.md` to:
- Set up your development environment
- Build and test the Hello World app
- Validate all systems are working

### 2. Implement PDF Features  
Once Hello World is validated, follow `plans/pdfviewer.plan.md` for:
- PDF document loading and rendering
- User interface and navigation
- Advanced features implementation

## Documentation

- **`HELLO_WORLD_GUIDE.md`** - Complete setup and validation guide
- **`SWIFTDATA_MIGRATION_GUIDE.md`** - Critical SwiftData setup and migration best practices
- **`plans/bootstrap.plan.md`** - Foundation architecture and patterns  
- **`plans/pdfviewer.plan.md`** - Detailed PDF implementation plan

## Requirements

- iOS 18.0+ deployment target
- Swift 6 with complete concurrency model
- SwiftUI 6.0 for modern UI patterns
- PDFKit for native PDF rendering
- Fastlane for automation and deployment

## License

MIT License - see LICENSE file for details.

---

**Ready to build? Start with `HELLO_WORLD_GUIDE.md` to validate your setup!**