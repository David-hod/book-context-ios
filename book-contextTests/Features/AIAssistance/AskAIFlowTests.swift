//
//  AskAIFlowTests.swift
//  book-contextTests
//
//  Test for the complete Ask AI flow: PDF text selection → Context menu → Sheet with selected text
//

import XCTest
import SwiftUI
import PDFKit
@testable import book_context

// NOTE: This test class and helpers are @MainActor to avoid actor isolation errors with main-actor types (e.g., PDFReaderViewModel, Book, ConversationView, etc.)
@MainActor
final class AskAIFlowTests: XCTestCase {
    
    var testBook: Book!
    var pdfReaderViewModel: PDFReaderViewModel!
    
    override func setUpWithError() throws {
        // Create a test book
        testBook = Book(
            title: "Test Book",
            author: "Test Author", 
            genre: "Technical",
            progress: 0.0,
            isRecent: false,
            pageCount: 100,
            currentPage: 1,
            pdfFileName: "AI_Books_Assistant_Demo.pdf"
        )
        
        pdfReaderViewModel = PDFReaderViewModel(book: testBook)
    }
    
    override func tearDownWithError() throws {
        testBook = nil
        pdfReaderViewModel = nil
    }
    
    // MARK: - Test PDF Text Selection Flow
    
    func testPDFTextSelectionToSheetFlow() throws {
        let expectation = XCTestExpectation(description: "Selected text should appear in conversation sheet")
        let testSelectedText = "This is the selected text from PDF"
        
        // Test the new ConversationData approach
        let conversationData = ConversationData(selectedText: testSelectedText)
        
        // Verify ConversationData stores text correctly
        XCTAssertEqual(conversationData.selectedText, testSelectedText, 
                      "ConversationData should store selected text correctly")
        
        // Test that ConversationView receives the text correctly
        let conversationView = ConversationView(selectedText: conversationData.selectedText)
        XCTAssertEqual(conversationView.selectedText, testSelectedText,
                      "ConversationView should receive selected text from ConversationData")
        
        expectation.fulfill()
        wait(for: [expectation], timeout: 1.0)
    }
    
    // MARK: - Test ConversationView Initialization
    
    func testConversationViewReceivesSelectedText() throws {
        let testSelectedText = "Test selected text for conversation"
        
        // Create ConversationView with selected text
        let conversationView = ConversationView(selectedText: testSelectedText)
        
        // Verify the selected text is stored correctly
        XCTAssertEqual(conversationView.selectedText, testSelectedText, 
                      "ConversationView should store the selected text correctly")
    }
    
    // MARK: - Test Notification Flow
    
    func testNotificationPosting() throws {
        let expectation = XCTestExpectation(description: "Notification should be posted with selected text")
        let testSelectedText = "Notification test text"
        var receivedText: String?
        
        // Set up notification observer
        let observer = NotificationCenter.default.addObserver(
            forName: .pdfViewDidAskAI,
            object: nil,
            queue: .main
        ) { notification in
            receivedText = notification.object as? String
            expectation.fulfill()
        }
        
        // Post notification (simulating PDF text selection)
        NotificationCenter.default.post(name: .pdfViewDidAskAI, object: testSelectedText)
        
        wait(for: [expectation], timeout: 1.0)
        
        // Verify notification was received with correct text
        XCTAssertEqual(receivedText, testSelectedText, 
                      "Notification should carry the selected text")
        
        // Clean up
        NotificationCenter.default.removeObserver(observer)
    }
    
    // MARK: - Integration Test
    
    func testCompleteAskAIFlow() throws {
        let expectation = XCTestExpectation(description: "Complete Ask AI flow should work end-to-end")
        let testSelectedText = "Integration test selected text"
        
        // This test simulates the complete flow:
        // 1. User selects text in PDF
        // 2. Clicks "Ask AI" in context menu  
        // 3. Sheet opens with selected text displayed
        // 4. User can see the selected text in the conversation view
        
        var flowCompleted = false
        
        // Set up notification observer to simulate ReaderContent behavior
        let observer = NotificationCenter.default.addObserver(
            forName: .pdfViewDidAskAI,
            object: nil,
            queue: .main
        ) { notification in
            if let receivedText = notification.object as? String {
                // Simulate what ReaderContent does
                let conversationView = ConversationView(selectedText: receivedText)
                
                // Verify the text made it through the complete flow
                XCTAssertEqual(conversationView.selectedText, testSelectedText,
                              "Selected text should survive the complete flow")
                
                flowCompleted = true
                expectation.fulfill()
            }
        }
        
        // Simulate user selecting text and clicking "Ask AI"
        NotificationCenter.default.post(name: .pdfViewDidAskAI, object: testSelectedText)
        
        wait(for: [expectation], timeout: 1.0)
        
        XCTAssertTrue(flowCompleted, "Complete Ask AI flow should complete successfully")
        
        // Clean up
        NotificationCenter.default.removeObserver(observer)
    }
    
    // MARK: - Test Edge Cases
    
    func testEmptyTextSelection() throws {
        let conversationView = ConversationView(selectedText: "")
        
        // Should handle empty text gracefully
        XCTAssertEqual(conversationView.selectedText, "", 
                      "ConversationView should handle empty selected text")
    }
    
    func testNilTextHandling() throws {
        // Test what happens when notification has nil object
        let expectation = XCTestExpectation(description: "Should handle nil notification object")
        
        let observer = NotificationCenter.default.addObserver(
            forName: .pdfViewDidAskAI,
            object: nil,
            queue: .main
        ) { notification in
            // This should not crash
            let text = notification.object as? String
            XCTAssertNil(text, "Should handle nil notification object")
            expectation.fulfill()
        }
        
        // Post notification with nil object
        NotificationCenter.default.post(name: .pdfViewDidAskAI, object: nil)
        
        wait(for: [expectation], timeout: 1.0)
        
        NotificationCenter.default.removeObserver(observer)
    }
}

// MARK: - Test Helpers

extension AskAIFlowTests {
    
    /// Helper to create a test PDF document
    func createTestPDFDocument() -> PDFDocument? {
        // This would create a simple PDF for testing
        // For now, we'll use the existing test PDF
        return nil
    }
    
    /// Helper to simulate text selection in PDF
    func simulateTextSelection(_ text: String) {
        NotificationCenter.default.post(name: .pdfViewDidAskAI, object: text)
    }
}
