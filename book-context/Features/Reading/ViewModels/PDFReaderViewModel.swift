//
//  PDFReaderViewModel.swift
//  book-context
//

import Foundation
import SwiftUI
import Combine
@preconcurrency import PDFKit
import OSLog

@MainActor
final class PDFReaderViewModel: ObservableObject {
    private static let logger = Logger(subsystem: "com.bookcontext.app", category: "PDFReaderViewModel")
    
    @Published var document: PDFDocument?
    @Published var isLoading = false
    @Published var error: Error?
    @Published var currentPageIndex: Int = 0 {
        didSet {
            if currentPageIndex != oldValue {
                Self.logger.debug("Current page index updated: \(self.currentPageIndex)")
            }
        }
    }
    
    let book: Book
    private let service: PDFDocumentService
    
    init(book: Book, service: PDFDocumentService = PDFDocumentService()) {
        self.book = book
        self.service = service
    }
    
    func load() {
        guard !isLoading else { return }
        isLoading = true
        error = nil
        
        Task {
            do {
                Self.logger.info("Start loading PDF for book: \(self.book.title)")
                let doc = try await service.loadDocument(for: book)
                self.document = doc
                Self.logger.info("PDF loaded for book: \(self.book.title)")
            } catch {
                Self.logger.error("Failed to load PDF for book: \(self.book.title), error: \(error.localizedDescription)")
                self.error = error
            }
            self.isLoading = false
        }
    }
}


