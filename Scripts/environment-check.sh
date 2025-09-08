#!/bin/bash

echo "PDFReaderApp Environment Check"
echo "=================================="

# Check Xcode
XCODE_VERSION=$(xcodebuild -version | head -n 1 | awk '{print $2}')
if [[ "$XCODE_VERSION" < "16.2" ]]; then
    echo "ERROR: Xcode version $XCODE_VERSION is too old. Need 16.2+"
    exit 1
else
    echo "OK: Xcode $XCODE_VERSION installed"
fi

# Check Swift
SWIFT_VERSION=$(swift --version | head -n 1 | grep -o "6\.[0-9]\.[0-9]")
if [[ "$SWIFT_VERSION" < "6.1.0" ]]; then
    echo "ERROR: Swift version is too old. Need 6.1+"
    exit 1
else
    echo "OK: Swift $SWIFT_VERSION available (supports all Swift 6 features)"
fi

# Check macOS
MACOS_VERSION=$(sw_vers -productVersion)
echo "OK: macOS $MACOS_VERSION"

# Check tools
command -v fastlane >/dev/null && echo "OK: Fastlane installed" || echo "ERROR: Fastlane missing"
command -v swiftlint >/dev/null && echo "OK: SwiftLint installed" || echo "ERROR: SwiftLint missing"
command -v swiftformat >/dev/null && echo "OK: SwiftFormat installed" || echo "ERROR: SwiftFormat missing"
command -v git >/dev/null && echo "OK: Git installed" || echo "ERROR: Git missing"

# Check Ruby
RUBY_VERSION=$(ruby --version | grep -o "3\.[0-9]")
if [[ "$RUBY_VERSION" < "3.2" ]]; then
    echo "ERROR: Ruby version is too old. Need 3.2+"
    exit 1
else
    echo "OK: Ruby $RUBY_VERSION available"
fi

# Check iOS Simulators
echo "Available iOS 18 simulators:"
xcrun simctl list devices available | grep "iOS 18" | head -3

echo ""
echo "Environment check complete!"
echo "Ready to start Hello World validation."
