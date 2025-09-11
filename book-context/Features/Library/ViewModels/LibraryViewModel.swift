//
//  LibraryViewModel.swift
//  book-context
//
//  Created by David Hodeffi on 08/09/2025.
//

import SwiftUI
import Combine
import OSLog
#if canImport(UIKit)
import UIKit
#endif

@MainActor
class LibraryViewModel: ObservableObject {
    private static let logger = Logger(subsystem: "com.bookcontext.app", category: "LibraryViewModel")
    
    @Published var searchText = ""
    @Published var selectedGenre = "All"
    @Published var selectedBook: Book?
    @Published var showBookDetail = false
    @Published var isLoadingCovers = false
    
    let genres = ["All", "Fiction", "Non-Fiction", "Sci-Fi", "Biography", "Technical"]
    
    /// Returns sample PDF filename for development, nil for production
    private static func samplePDFFileName(_ fileName: String) -> String? {
        #if DEBUG
        return fileName
        #else
        return nil  // Production: No sample PDFs
        #endif
    }
    
    // Mock book data - no persistence, pure UI  
    @Published var books: [Book] = []
    
    private func createInitialBooks() -> [Book] {
        return [
            Book(title: "AI Books Assistant Demo", author: "Demo Author", genre: "Technical", progress: 0.65, isRecent: true, pageCount: 320, currentPage: 208, pdfFileName: Self.samplePDFFileName("AI_Books_Assistant_Demo.pdf")),
            Book(title: "Digital Minimalism", author: "Cal Newport", genre: "Non-Fiction", progress: 0.23, isRecent: false, pageCount: 280, currentPage: 64, pdfFileName: Self.samplePDFFileName("Clean-Code.pdf")),
            Book(title: "Dune Chronicles", author: "Frank Herbert", genre: "Sci-Fi", progress: 0.89, isRecent: true, pageCount: 688, currentPage: 612, pdfFileName: Self.samplePDFFileName("AI_Books_Assistant_Demo.pdf")),
            Book(title: "Steve Jobs", author: "Walter Isaacson", genre: "Biography", progress: 0.45, isRecent: false, pageCount: 656, currentPage: 295, pdfFileName: Self.samplePDFFileName("Clean-Code.pdf")),
            Book(title: "The Midnight Library", author: "Matt Haig", genre: "Fiction", progress: 0.78, isRecent: true, pageCount: 288, currentPage: 225, pdfFileName: Self.samplePDFFileName("AI_Books_Assistant_Demo.pdf")),
            Book(title: "Atomic Habits", author: "James Clear", genre: "Non-Fiction", progress: 0.12, isRecent: false, pageCount: 320, currentPage: 38, pdfFileName: Self.samplePDFFileName("Clean-Code.pdf")),
            Book(title: "Neuromancer", author: "William Gibson", genre: "Sci-Fi", progress: 0.34, isRecent: false, pageCount: 271, currentPage: 92, pdfFileName: Self.samplePDFFileName("AI_Books_Assistant_Demo.pdf")),
            Book(title: "The Design of Everyday Things", author: "Don Norman", genre: "Technical", progress: 0.56, isRecent: true, pageCount: 368, currentPage: 206, pdfFileName: Self.samplePDFFileName("Clean-Code.pdf")),
            Book(title: "Clean Code", author: "Robert Martin", genre: "Technical", progress: 0.78, isRecent: false, pageCount: 464, currentPage: 362, pdfFileName: Self.samplePDFFileName("Clean-Code.pdf")),
            Book(title: "Sapiens", author: "Yuval Noah Harari", genre: "Non-Fiction", progress: 0.34, isRecent: true, pageCount: 443, currentPage: 151, pdfFileName: Self.samplePDFFileName("AI_Books_Assistant_Demo.pdf")),
            Book(title: "Foundation", author: "Isaac Asimov", genre: "Sci-Fi", progress: 0.56, isRecent: false, pageCount: 244, currentPage: 137, pdfFileName: Self.samplePDFFileName("Clean-Code.pdf")),
            Book(title: "Thinking, Fast and Slow", author: "Daniel Kahneman", genre: "Non-Fiction", progress: 0.23, isRecent: false, pageCount: 499, currentPage: 115, pdfFileName: Self.samplePDFFileName("AI_Books_Assistant_Demo.pdf"))
        ]
    }
    
    init() {
        // Initialize books with conditional PDF filenames
        books = createInitialBooks()
        
        // Preload sample PDFs for development/testing only
        PDFCoverService.shared.preloadPDFsIfNeeded()
        
        // Generate covers from available PDFs
        generateCoverImages()
    }
    
    var filteredBooks: [Book] {
        let genreFiltered = selectedGenre == "All" ? books : books.filter { $0.genre == selectedGenre }
        
        if searchText.isEmpty {
            return genreFiltered
        } else {
            return genreFiltered.filter { book in
                book.title.localizedCaseInsensitiveContains(searchText) ||
                book.author.localizedCaseInsensitiveContains(searchText)
            }
        }
    }
    
    func selectBook(_ book: Book) {
        Self.logger.info("Book selected: \(book.title)")
        selectedBook = book
        // No modal - book details show in pinned top section
    }
    
    func clearSelection() {
        Self.logger.info("Book selection cleared")
        selectedBook = nil
    }
    
    // Auto-select first book on app launch
    func initializeSelection() {
        if selectedBook == nil && !books.isEmpty {
            selectedBook = books.first
            Self.logger.info("Auto-selected first book: \(self.books.first?.title ?? "None")")
        }
    }
    
    // MARK: - Cover Generation
    
    /// Generates cover images for all books using PDFCoverService
    private func generateCoverImages() {
        isLoadingCovers = true
        Self.logger.info("Starting cover generation for \(self.books.count) books")
        
        // Define target size for small covers (used in BookTile)
        let targetSize = CGSize(width: 200, height: 300)
        
        #if canImport(UIKit)
        PDFCoverService.shared.generateCoverImages(for: books, targetSize: targetSize) { [weak self] (coverImages: [UUID: UIImage]) in
            Task { @MainActor in
                guard let self = self else { return }
                
                // Update cover image cache
                CoverImageCache.shared.updateCoverImages(coverImages)
                
                // Log summary results  
                let successCount = coverImages.count
                let totalBooks = self.books.filter { $0.pdfFileName != nil }.count
                Self.logger.info("Cover generation summary: \(successCount)/\(totalBooks) covers generated successfully")
                
                // Log any remaining failures (detailed failures already logged in PDFCoverService)
                for book in self.books {
                    if book.pdfFileName != nil && coverImages[book.id] == nil {
                        Self.logger.warning("Final check: No cover available for '\(book.title)' - see detailed error above")
                    }
                }
                
                self.isLoadingCovers = false
                Self.logger.info("Cover generation completed")
            }
        }
        #endif
    }
    
    /// Regenerates cover for a specific book
    func regenerateCover(for book: Book) {
        #if canImport(UIKit)
        guard let pdfFileName = book.pdfFileName else {
            Self.logger.warning("Cannot regenerate cover: no PDF file for book \(book.title)")
            return
        }
        
        let targetSize = CGSize(width: 200, height: 300)
        
        Task {
            let coverImage = await Task.detached {
                return PDFCoverService.shared.generateCoverImage(for: pdfFileName, targetSize: targetSize)
            }.value
            
            if let coverImage = coverImage {
                CoverImageCache.shared.setCoverImage(coverImage, for: book.id)
                Self.logger.info("Cover regenerated for: \(book.title)")
            }
        }
        #endif
    }
}
