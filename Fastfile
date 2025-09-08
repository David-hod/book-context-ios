default_platform(:ios)

platform :ios do
  desc "Run all tests for Hello World validation"
  lane :test do
    scan(
      scheme: "PDFReaderApp",
      devices: ["iPhone 16 Pro"],
      code_coverage: true,
      output_directory: "./fastlane/test_output",
      result_bundle: true
    )
    
    # Check code coverage (optional, requires xcov gem)
    # xcov(
    #   project: "PDFReaderApp.xcodeproj",
    #   scheme: "PDFReaderApp",
    #   minimum_coverage_percentage: 80
    # )
  end
  
  desc "Build the Hello World app"
  lane :build do
    build_app(
      scheme: "PDFReaderApp",
      configuration: "Debug",
      skip_codesigning: true,
      skip_archive: true,
      destination: "generic/platform=iOS Simulator"
    )
  end
  
  desc "Run code quality checks"
  lane :lint do
    swiftlint(
      mode: :lint,
      strict: true,
      config_file: ".swiftlint.yml"
    )
    
    UI.success("SwiftLint passed!")
  end
  
  desc "Run Swift format check"
  lane :format_check do
    sh("swiftformat --lint .")
    UI.success("SwiftFormat passed!")
  end
  
  desc "Complete Hello World validation"
  lane :validate_hello_world do
    UI.message("Starting Hello World validation...")
    
    # Step 1: Code quality
    lint
    format_check
    
    # Step 2: Build
    build
    
    # Step 3: Tests
    test
    
    UI.success("Hello World validation complete!")
    UI.important("Environment is ready for PDF reader implementation")
  end
end
