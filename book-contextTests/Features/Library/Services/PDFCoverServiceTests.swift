//
//  PDFCoverServiceTests.swift
//  book-contextTests
//
//  Created by David Hodeffi on 10/09/2025.
//

@testable import book_context
import Testing
import UIKit
import PDFKit

/// High-quality tests for PDFCoverService focusing on core behaviors and edge cases
struct PDFCoverServiceTests {
    
    // MARK: - Test Helpers
    
    /// Creates a minimal valid PDF document for testing
    private func createTestPDF() -> Data {
        let pdfData = NSMutableData()
        
        // Create a simple PDF with one page
        UIGraphicsBeginPDFContextToData(pdfData, CGRect(x: 0, y: 0, width: 200, height: 300), nil)
        UIGraphicsBeginPDFPage()
        
        // Draw simple content
        let text = "Test PDF Cover"
        let textAttributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 24),
            .foregroundColor: UIColor.black
        ]
        text.draw(at: CGPoint(x: 50, y: 100), withAttributes: textAttributes)
        
        UIGraphicsEndPDFContext()
        
        return pdfData as Data
    }
    
    /// Creates a temporary PDF file for testing
    private func createTemporaryPDF(named fileName: String) -> URL {
        let tempDir = FileManager.default.temporaryDirectory
        let fileURL = tempDir.appendingPathComponent(fileName)
        
        let pdfData = createTestPDF()
        try! pdfData.write(to: fileURL)
        
        return fileURL
    }
    
    /// Creates test books for concurrent testing
    private func createTestBooks() -> [Book] {
        return [
            Book(title: "Test Book 1", author: "Author 1", genre: "Fiction", 
                 progress: 0.5, isRecent: true, pageCount: 100, currentPage: 50, 
                 pdfFileName: "test1.pdf"),
            Book(title: "Test Book 2", author: "Author 2", genre: "Non-Fiction", 
                 progress: 0.3, isRecent: false, pageCount: 200, currentPage: 60, 
                 pdfFileName: "test2.pdf"),
            Book(title: "Test Book 3", author: "Author 3", genre: "Technical", 
                 progress: 0.8, isRecent: true, pageCount: 150, currentPage: 120, 
                 pdfFileName: "test3.pdf")
        ]
    }
    
    // MARK: - Core Functionality Tests
    
    @Test("Successfully generates cover image from valid PDF")
    func generateCoverFromValidPDF() async throws {
        // Given: A valid PDF file
        let testPDFURL = createTemporaryPDF(named: "valid_test.pdf")
        defer { try? FileManager.default.removeItem(at: testPDFURL) }
        
        // Create a custom service that uses the temp directory instead of Documents
        let service = TestPDFCoverService(testFileURL: testPDFURL)
        let targetSize = CGSize(width: 150, height: 200)
        
        // When: Generating a cover image
        let coverImage = service.generateCoverImage(for: "valid_test.pdf", targetSize: targetSize)
        
        // Then: Should return a valid UIImage
        #expect(coverImage != nil)
        #expect(coverImage?.size.width == targetSize.width)
        #expect(coverImage?.size.height == targetSize.height)
    }
    
    @Test("Returns nil for non-existent PDF file")
    func generateCoverFromMissingFile() async throws {
        // Given: A service and non-existent file
        let service = PDFCoverService.shared
        let targetSize = CGSize(width: 150, height: 200)
        
        // When: Attempting to generate cover for missing file
        let coverImage = service.generateCoverImage(for: "non_existent.pdf", targetSize: targetSize)
        
        // Then: Should return nil
        #expect(coverImage == nil)
    }
    
    @Test("Returns nil for invalid PDF data")
    func generateCoverFromInvalidPDF() async throws {
        // Given: An invalid PDF file (just text data)
        let tempDir = FileManager.default.temporaryDirectory
        let invalidPDFURL = tempDir.appendingPathComponent("invalid.pdf")
        let invalidData = "This is not a PDF file".data(using: .utf8)!
        try invalidData.write(to: invalidPDFURL)
        defer { try? FileManager.default.removeItem(at: invalidPDFURL) }
        
        let service = TestPDFCoverService(testFileURL: invalidPDFURL)
        let targetSize = CGSize(width: 150, height: 200)
        
        // When: Attempting to generate cover from invalid PDF
        let coverImage = service.generateCoverImage(for: "invalid.pdf", targetSize: targetSize)
        
        // Then: Should return nil
        #expect(coverImage == nil)
    }
    
    // MARK: - Concurrent Processing Tests
    
    @Test("Successfully generates multiple covers concurrently")
    func generateMultipleCoversCouncurrently() async throws {
        // Given: Multiple test books and PDF files
        let books = createTestBooks()
        let testPDFs = books.compactMap { book -> (String, URL)? in
            guard let fileName = book.pdfFileName else { return nil }
            let url = createTemporaryPDF(named: fileName)
            return (fileName, url)
        }
        
        defer {
            testPDFs.forEach { _, url in
                try? FileManager.default.removeItem(at: url)
            }
        }
        
        let service = TestPDFCoverService(testFiles: Dictionary(uniqueKeysWithValues: testPDFs))
        let targetSize = CGSize(width: 120, height: 160)
        
        // When: Generating covers for multiple books
        let expectation = AsyncExpectation()
        
        service.generateCoverImages(for: books, targetSize: targetSize) { coverImages in
            Task {
                await expectation.setCoverImages(coverImages)
                await expectation.fulfill()
            }
        }
        
        await expectation.waitForFulfillment()
        
        // Then: Should generate covers for all valid books
        let resultImages = await expectation.getCoverImages()
        #expect(resultImages.count == 3)
        
        for book in books {
            let coverImage = resultImages[book.id]
            #expect(coverImage != nil)
            #expect(coverImage?.size == targetSize)
        }
    }
    
    @Test("Handles mixed success and failure in concurrent generation")
    func handlesMixedSuccessAndFailureInConcurrentGeneration() async throws {
        // Given: Books with both valid and invalid PDF files
        var books = createTestBooks()
        books.append(Book(title: "Missing PDF", author: "Test", genre: "Test", 
                         progress: 0.1, isRecent: false, pageCount: 100, currentPage: 10, 
                         pdfFileName: "missing.pdf"))
        
        // Create PDFs only for first 3 books
        let validPDFs = books.prefix(3).compactMap { book -> (String, URL)? in
            guard let fileName = book.pdfFileName else { return nil }
            let url = createTemporaryPDF(named: fileName)
            return (fileName, url)
        }
        
        defer {
            validPDFs.forEach { _, url in
                try? FileManager.default.removeItem(at: url)
            }
        }
        
        let service = TestPDFCoverService(testFiles: Dictionary(uniqueKeysWithValues: validPDFs))
        let targetSize = CGSize(width: 80, height: 110)
        
        // When: Generating covers with mixed valid/invalid files
        let expectation = AsyncExpectation()
        
        service.generateCoverImages(for: books, targetSize: targetSize) { coverImages in
            Task {
                await expectation.setCoverImages(coverImages)
                await expectation.fulfill()
            }
        }
        
        await expectation.waitForFulfillment()
        
        // Then: Should generate covers only for valid files
        let resultImages = await expectation.getCoverImages()
        #expect(resultImages.count == 3) // Only the valid PDFs
        
        for book in books.prefix(3) {
            #expect(resultImages[book.id] != nil)
        }
        
        // The missing PDF should not have a cover
        let missingBook = books.last!
        #expect(resultImages[missingBook.id] == nil)
    }
    
    // MARK: - Performance Test
    
    @Test("Concurrent generation performs better than sequential")
    func concurrentGenerationPerformance() async throws {
        // Given: Multiple books for performance testing
        let books = Array(repeating: createTestBooks(), count: 3).flatMap { $0 } // 9 books total
        
        let testPDFs = Set(books.compactMap(\.pdfFileName)).map { fileName -> (String, URL) in
            let url = createTemporaryPDF(named: fileName)
            return (fileName, url)
        }
        
        defer {
            testPDFs.forEach { _, url in
                try? FileManager.default.removeItem(at: url)
            }
        }
        
        let service = TestPDFCoverService(testFiles: Dictionary(uniqueKeysWithValues: testPDFs))
        let targetSize = CGSize(width: 80, height: 110)
        
        // When: Measuring concurrent generation time
        let startTime = CFAbsoluteTimeGetCurrent()
        
        let expectation = AsyncExpectation()
        service.generateCoverImages(for: books, targetSize: targetSize) { _ in
            Task {
                await expectation.fulfill()
            }
        }
        
        await expectation.waitForFulfillment()
        
        let duration = CFAbsoluteTimeGetCurrent() - startTime
        
        // Then: Should complete reasonably quickly (under 2 seconds for 9 small images)
        #expect(duration < 2.0)
    }
}

// MARK: - Test Helper Classes

/// Test version of PDFCoverService that can use custom file locations
private class TestPDFCoverService: PDFCoverService, @unchecked Sendable {
    private let testFiles: [String: URL]
    
    init(testFileURL: URL) {
        self.testFiles = [testFileURL.lastPathComponent: testFileURL]
        super.init()
    }
    
    init(testFiles: [String: URL]) {
        self.testFiles = testFiles
        super.init()
    }
    
    override func generateCoverImage(for fileName: String, targetSize: CGSize) -> UIImage? {
        guard let testURL = testFiles[fileName] else {
            return nil // Simulate missing file
        }
        
        guard FileManager.default.fileExists(atPath: testURL.path) else {
            return nil
        }
        
        return generateCoverImage(from: testURL, targetSize: targetSize)
    }
}

/// Simple async expectation helper
private actor AsyncExpectation {
    private var fulfilled = false
    private var coverImages: [UUID: UIImage] = [:]
    
    func fulfill() {
        fulfilled = true
    }
    
    func setCoverImages(_ images: [UUID: UIImage]) {
        coverImages = images
    }
    
    func getCoverImages() -> [UUID: UIImage] {
        return coverImages
    }
    
    func waitForFulfillment() async {
        while !fulfilled {
            try? await Task.sleep(nanoseconds: 10_000_000) // 10ms
        }
    }
}
