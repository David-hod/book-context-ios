//
//  LibraryViewModel.swift
//  book-context
//
//  Created by David Hodeffi on 08/09/2025.
//

import SwiftUI
import Combine
import OSLog

@MainActor
class LibraryViewModel: ObservableObject {
    private static let logger = Logger(subsystem: "com.bookcontext.app", category: "LibraryViewModel")
    private let coverRepository: CoverRepository
    
    @Published var searchText = ""
    @Published var selectedGenre = "All"
    @Published var selectedBook: Book?
    @Published var showBookDetail = false
    @Published var isLoadingCovers = false
    
    let genres = ["All", "Fiction", "Non-Fiction", "Sci-Fi", "Biography", "Technical"]
    
    
    // Mock book data - no persistence, pure UI  
    @Published var books: [Book] = []
    
    private func createInitialBooks() -> [Book] {
        return [
            Book(title: "AI Books Assistant Demo", author: "Demo Author", genre: "Technical", progress: 0.65, isRecent: true, pageCount: 320, currentPage: 208, pdfFileName: "AI_Books_Assistant_Demo.pdf"),
            Book(title: "Digital Minimalism", author: "Cal Newport", genre: "Non-Fiction", progress: 0.23, isRecent: false, pageCount: 280, currentPage: 64, pdfFileName: "Clean-Code.pdf"),
            Book(title: "Dune Chronicles", author: "Frank Herbert", genre: "Sci-Fi", progress: 0.89, isRecent: true, pageCount: 688, currentPage: 612, pdfFileName: "AI_Books_Assistant_Demo.pdf"),
            Book(title: "Steve Jobs", author: "Walter Isaacson", genre: "Biography", progress: 0.45, isRecent: false, pageCount: 656, currentPage: 295, pdfFileName: "Clean-Code.pdf"),
            Book(title: "The Midnight Library", author: "Matt Haig", genre: "Fiction", progress: 0.78, isRecent: true, pageCount: 288, currentPage: 225, pdfFileName: "AI_Books_Assistant_Demo.pdf"),
            Book(title: "Atomic Habits", author: "James Clear", genre: "Non-Fiction", progress: 0.12, isRecent: false, pageCount: 320, currentPage: 38, pdfFileName: "Clean-Code.pdf"),
            Book(title: "Neuromancer", author: "William Gibson", genre: "Sci-Fi", progress: 0.34, isRecent: false, pageCount: 271, currentPage: 92, pdfFileName: "AI_Books_Assistant_Demo.pdf"),
            Book(title: "The Design of Everyday Things", author: "Don Norman", genre: "Technical", progress: 0.56, isRecent: true, pageCount: 368, currentPage: 206, pdfFileName: "Clean-Code.pdf"),
            Book(title: "Clean Code", author: "Robert Martin", genre: "Technical", progress: 0.78, isRecent: false, pageCount: 464, currentPage: 362, pdfFileName: "Clean-Code.pdf"),
            Book(title: "Sapiens", author: "Yuval Noah Harari", genre: "Non-Fiction", progress: 0.34, isRecent: true, pageCount: 443, currentPage: 151, pdfFileName: "AI_Books_Assistant_Demo.pdf"),
            Book(title: "Foundation", author: "Isaac Asimov", genre: "Sci-Fi", progress: 0.56, isRecent: false, pageCount: 244, currentPage: 137, pdfFileName: "Clean-Code.pdf"),
            Book(title: "Thinking, Fast and Slow", author: "Daniel Kahneman", genre: "Non-Fiction", progress: 0.23, isRecent: false, pageCount: 499, currentPage: 115, pdfFileName: "AI_Books_Assistant_Demo.pdf")
        ]
    }
    
    init(coverRepository: CoverRepository = DefaultCoverRepository()) {
        self.coverRepository = coverRepository
        // Initialize books only; avoid side-effects in init
        books = createInitialBooks()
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
    
    // MARK: - Cover Images
    
    private var didLoad = false
    private var isLoading = false
    /// Public entry point to load any required data for the view (idempotent)
    func loadIfNeeded() async {
        if didLoad { return }
        if isLoading {
            // Another task is already loading; poll-wait briefly until it completes
            while isLoading { try? await Task.sleep(nanoseconds: 20_000_000) }
            return
        }
        isLoading = true
        defer { isLoading = false; didLoad = true }
        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
            coverRepository.loadPersistedCovers(for: books) { [weak self] coverImages in
                Task { @MainActor in
                    guard let self = self else { continuation.resume(); return }
                    CoverImageCache.shared.updateCoverImages(coverImages)
                    let successCount = coverImages.count
                    let totalBooks = self.books.filter { $0.pdfFileName != nil }.count
                    Self.logger.info("Persisted cover load summary: \(successCount)/\(totalBooks) covers loaded")
                    for book in self.books where book.pdfFileName != nil && coverImages[book.id] == nil {
                        Self.logger.warning("No persisted cover found for '\(book.title)'")
                    }
                    self.isLoadingCovers = false
                    Self.logger.info("Persisted cover loading completed")
                    continuation.resume()
                }
            }
        }
    }
    
    /// Regenerates and persists cover for a specific book, then updates cache
    func regenerateCover(for book: Book) {
        Task {
            coverRepository.regenerateAndLoadCover(for: book) { [weak self] image in
                guard let self = self else { return }
                if let image = image {
                    CoverImageCache.shared.setCoverImage(image, for: book.id)
                    Self.logger.info("Cover regenerated and loaded for: \(book.title)")
                } else {
                    Self.logger.warning("Failed to regenerate persisted cover for: \(book.title)")
                }
            }
        }
    }
}
