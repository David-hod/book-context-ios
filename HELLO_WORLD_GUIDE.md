# Hello World Setup & Validation Guide

Complete guide for setting up and validating the Hello World app before PDF implementation.

## Quick Start

### 1. Create Xcode Project
1. **Open Xcode** → **File → New → Project**
2. **Choose:** iOS → **App**
3. **Configure:**
   - Product Name: `ai-books-assistant`
   - Interface: `SwiftUI`
   - Language: `Swift`
   - iOS Deployment Target: `18.0`
   - Use SwiftData: `YES`
   - Include Tests: `YES`

### 2. Set Swift 6
1. **Project Settings** → **Build Settings**
2. **Search:** "Swift Language Version"
3. **Set:** `Swift 6`

### 3. Copy Validated Code
- Replace default `ContentView.swift` with our version from this directory
- Add `HelloWorldViewModelTests.swift` to test target
- Copy configuration files (`.swiftlint.yml`, `.swiftformat`, `.swift-version`)

### 4. Build & Test
- **Build:** `Cmd+R`
- **Run Tests:** `Cmd+U`
- **Expected:** 👋 Animated Hello World with "Say Hello" button

## What You Should See

**Working App:**
- Animated waving hand icon
- Welcome message with smooth animations
- "Say Hello" button that triggers new random messages
- Messages: "Hello, iOS 18 World!", "Welcome to Swift 6.2!", "Building Amazing Apps!"

## Troubleshooting

**Build Errors:** Ensure Swift Language Version = 6 in Build Settings
**Animation Issues:** Test on iOS 18+ simulator
**Test Failures:** Ensure test file is in test target

## Success Criteria

- [x] App builds without warnings
- [x] Hello World displays with animations
- [x] "Say Hello" button works
- [x] Unit tests pass
- [x] Code quality validation passes

**Ready for PDF implementation!**

---

Next: Follow `plans/pdfviewer.plan.md` for PDF reader implementation.