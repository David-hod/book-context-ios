//
//  LibraryViewModel.swift
//  book-context
//
//  Created by David Hodeffi on 08/09/2025.
//

import SwiftUI
import Combine
import OSLog

class LibraryViewModel: ObservableObject {
    private static let logger = Logger(subsystem: "com.bookcontext.app", category: "LibraryViewModel")
    
    @Published var searchText = ""
    @Published var selectedGenre = "All"
    @Published var selectedBook: Book?
    @Published var showBookDetail = false
    
    let genres = ["All", "Fiction", "Non-Fiction", "Sci-Fi", "Biography", "Technical"]
    
    // Mock book data - no persistence, pure UI
    let books: [Book] = [
        Book(title: "The Art of SwiftUI", author: "Jane Developer", genre: "Technical", coverColor: .blue, progress: 0.65, isRecent: true, pageCount: 320, currentPage: 208),
        Book(title: "Digital Minimalism", author: "Cal Newport", genre: "Non-Fiction", coverColor: .green, progress: 0.23, isRecent: false, pageCount: 280, currentPage: 64),
        Book(title: "Dune Chronicles", author: "Frank Herbert", genre: "Sci-Fi", coverColor: .orange, progress: 0.89, isRecent: true, pageCount: 688, currentPage: 612),
        Book(title: "Steve Jobs", author: "Walter Isaacson", genre: "Biography", coverColor: .gray, progress: 0.45, isRecent: false, pageCount: 656, currentPage: 295),
        Book(title: "The Midnight Library", author: "Matt Haig", genre: "Fiction", coverColor: .purple, progress: 0.78, isRecent: true, pageCount: 288, currentPage: 225),
        Book(title: "Atomic Habits", author: "James Clear", genre: "Non-Fiction", coverColor: .red, progress: 0.12, isRecent: false, pageCount: 320, currentPage: 38),
        Book(title: "Neuromancer", author: "William Gibson", genre: "Sci-Fi", coverColor: .cyan, progress: 0.34, isRecent: false, pageCount: 271, currentPage: 92),
        Book(title: "The Design of Everyday Things", author: "Don Norman", genre: "Technical", coverColor: .mint, progress: 0.56, isRecent: true, pageCount: 368, currentPage: 206),
        Book(title: "Clean Code", author: "Robert Martin", genre: "Technical", coverColor: .indigo, progress: 0.78, isRecent: false, pageCount: 464, currentPage: 362),
        Book(title: "Sapiens", author: "Yuval Noah Harari", genre: "Non-Fiction", coverColor: .brown, progress: 0.34, isRecent: true, pageCount: 443, currentPage: 151),
        Book(title: "Foundation", author: "Isaac Asimov", genre: "Sci-Fi", coverColor: .teal, progress: 0.56, isRecent: false, pageCount: 244, currentPage: 137),
        Book(title: "Thinking, Fast and Slow", author: "Daniel Kahneman", genre: "Non-Fiction", coverColor: .yellow, progress: 0.23, isRecent: false, pageCount: 499, currentPage: 115)
    ]
    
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
}
