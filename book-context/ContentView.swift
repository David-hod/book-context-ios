//
//  ContentView.swift
//  book-context
//
//  Created by David Hodeffi on 08/09/2025.
//

import SwiftUI

// MARK: - MODEL
struct Book: Identifiable, Hashable {
    let id = UUID()
    let title: String
    let author: String
    let genre: String
    let coverColor: Color
    let progress: Double // 0.0 to 1.0
    let isRecent: Bool
    let pageCount: Int
    let currentPage: Int
}

// MARK: - CONTROLLER
class LibraryController: ObservableObject {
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
        selectedBook = book
        // No modal - book details show in pinned top section
    }
    
    func clearSelection() {
        selectedBook = nil
    }
    
    // Auto-select first book on app launch
    func initializeSelection() {
        if selectedBook == nil && !books.isEmpty {
            selectedBook = books.first
        }
    }
}

// MARK: - MAIN VIEW
struct ContentView: View {
    @StateObject private var controller = LibraryController()
    
    var body: some View {
        LibraryView(controller: controller)
            .onAppear {
                controller.initializeSelection()
            }
    }
}

// MARK: - LIBRARY VIEW (Split Layout: 1/3 Pinned + 2/3 Scrollable)
struct LibraryView: View {
    @ObservedObject var controller: LibraryController
    
    var body: some View {
        NavigationStack {
            GeometryReader { geometry in
                ZStack {
                    // Liquid Glass Background
                    LinearGradient(
                        colors: [
                            Color(red: 0.05, green: 0.1, blue: 0.2),
                            Color(red: 0.1, green: 0.15, blue: 0.3),
                            Color(red: 0.15, green: 0.2, blue: 0.4)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    .ignoresSafeArea()
                    
                    VStack(spacing: 0) {
                        // TOP 1/3 - PINNED BOOK DETAILS
                        PinnedBookSection(
                            book: controller.selectedBook, 
                            controller: controller
                        )
                        .frame(height: geometry.size.height * 0.33)
                        .background(.ultraThinMaterial.opacity(0.3))
                        
                        // BOTTOM 2/3 - SCROLLABLE BOOK LIST
                        ScrollableBookList(controller: controller)
                            .frame(height: geometry.size.height * 0.67)
                    }
                }
            }
            .ignoresSafeArea(.keyboard)
            .navigationTitle("My Library")
            .toolbar {
                ToolbarItemGroup(placement: .automatic) {
                    Menu {
                        Picker("Genre", selection: $controller.selectedGenre) {
                            ForEach(controller.genres, id: \.self) { genre in
                                Text(genre).tag(genre)
                            }
                        }
                    } label: {
                        Image(systemName: "line.3.horizontal.decrease.circle.fill")
                            .foregroundStyle(.white.opacity(0.8))
                    }
                    
                    Button {
                        // Mock add book action
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .foregroundStyle(.white.opacity(0.8))
                    }
                }
            }
        }
    }
}

// MARK: - PINNED BOOK SECTION (Top 1/3) - Centered & Focused
struct PinnedBookSection: View {
    let book: Book?
    @ObservedObject var controller: LibraryController
    
    var body: some View {
        if let book = book {
            // Centered Book Display
            VStack(spacing: 20) {
                HStack(spacing: 32) {
                    // Large Centered Book Cover
                    BookCover(book: book, size: .featured)
                    
                    // Book Details
                    VStack(alignment: .leading, spacing: 16) {
                        // Title & Author
                        VStack(alignment: .leading, spacing: 6) {
                            Text(book.title)
                                .font(.title.weight(.bold))
                                .foregroundStyle(.white)
                                .lineLimit(3)
                            
                            Text("by \(book.author)")
                                .font(.title3.weight(.medium))
                                .foregroundStyle(.white.opacity(0.8))
                        }
                        
                        // Genre & Recent Badge
                        HStack(spacing: 12) {
                            Text(book.genre)
                                .font(.subheadline.weight(.medium))
                                .foregroundStyle(.white.opacity(0.9))
                                .padding(.horizontal, 16)
                                .padding(.vertical, 6)
                                .background(.ultraThinMaterial, in: Capsule())
                            
                            if book.isRecent {
                                Text("Recent")
                                    .font(.caption.weight(.medium))
                                    .foregroundStyle(.white.opacity(0.8))
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 4)
                                    .background(.thinMaterial.opacity(0.6), in: Capsule())
                            }
                        }
                        
                        // Progress Section
                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                Text("Progress")
                                    .font(.headline.weight(.medium))
                                    .foregroundStyle(.white.opacity(0.9))
                                Spacer()
                                Text("\(Int(book.progress * 100))%")
                                    .font(.headline.weight(.bold))
                                    .foregroundStyle(.white)
                            }
                            
                            ProgressView(value: book.progress)
                                .progressViewStyle(EnhancedGlassProgressStyle())
                                .frame(height: 8)
                            
                            Text("Page \(book.currentPage) of \(book.pageCount)")
                                .font(.subheadline)
                                .foregroundStyle(.white.opacity(0.7))
                        }
                        
                        // Action Button
                        Button {
                            // Mock reading action
                        } label: {
                            HStack(spacing: 8) {
                                Image(systemName: book.progress > 0 ? "book.fill" : "play.fill")
                                    .font(.subheadline)
                                Text(book.progress > 0 ? "Continue Reading" : "Start Reading")
                                    .font(.subheadline.weight(.semibold))
                            }
                        }
                        .buttonStyle(FeaturedGlassButtonStyle())
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .frame(maxWidth: .infinity)
            }
            .padding(.horizontal, 32)
            .padding(.vertical, 24)
        } else {
            // Empty State
            VStack(spacing: 16) {
                Image(systemName: "books.vertical")
                    .font(.system(size: 40))
                    .foregroundStyle(.white.opacity(0.5))
                
                Text("Select a book from your library")
                    .font(.title3.weight(.medium))
                    .foregroundStyle(.white.opacity(0.7))
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}

// MARK: - SCROLLABLE BOOK TILES (Bottom 2/3)
struct ScrollableBookList: View {
    @ObservedObject var controller: LibraryController
    
    var body: some View {
        VStack(spacing: 0) {
            // Subtle Search Header
            VStack(spacing: 20) {
                // Liquid Glass Search Bar
                HStack(spacing: 12) {
                    Image(systemName: "magnifyingglass")
                        .foregroundStyle(.white.opacity(0.4))
                        .font(.system(size: 16))
                    
                    TextField("Search library...", text: $controller.searchText)
                        .foregroundStyle(.white)
                        .font(.subheadline)
                        .textFieldStyle(.plain)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(.ultraThinMaterial.opacity(0.3))
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(.white.opacity(0.1), lineWidth: 0.5)
                        )
                )
                .padding(.horizontal, 24)
            }
            .padding(.top, 12)
            .padding(.bottom, 16)
            
            // Book Tiles Grid
            ScrollView {
                LazyVGrid(columns: [
                    GridItem(.adaptive(minimum: 130, maximum: 160), spacing: 20)
                ], spacing: 24) {
                    ForEach(controller.filteredBooks) { book in
                        BookTile(
                            book: book,
                            isSelected: controller.selectedBook?.id == book.id,
                            onTap: { controller.selectBook(book) }
                        )
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 60)
            }
            .scrollDismissesKeyboard(.interactively)
        }
    }
}

// MARK: - BOOK COVER COMPONENT
struct BookCover: View {
    let book: Book
    let size: CoverSize
    
    enum CoverSize {
        case small, large, featured
        
        var dimensions: (width: CGFloat, height: CGFloat) {
            switch self {
            case .small: return (80, 110)
            case .large: return (120, 160)
            case .featured: return (160, 220)
            }
        }
        
        var cornerRadius: CGFloat {
            switch self {
            case .small: return 8
            case .large: return 12
            case .featured: return 16
            }
        }
    }
    
    var body: some View {
        let dims = size.dimensions
        
        ZStack {
            // Clean neutral base
            RoundedRectangle(cornerRadius: size.cornerRadius)
                .fill(
                    LinearGradient(
                        colors: [
                            Color(white: 0.15),
                            Color(white: 0.25),
                            Color(white: 0.18)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            
            // Glass material layer
            RoundedRectangle(cornerRadius: size.cornerRadius)
                .fill(.ultraThinMaterial)
            
            // Clean glass reflection
            RoundedRectangle(cornerRadius: size.cornerRadius)
                .fill(
                    LinearGradient(
                        colors: [
                            .white.opacity(0.2),
                            .white.opacity(0.05),
                            .clear,
                            .white.opacity(0.02)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        }
        .frame(width: dims.width, height: dims.height)
        .shadow(color: .black.opacity(0.2), radius: 8, y: 4)
    }
}

// MARK: - BOOK TILE
struct BookTile: View {
    let book: Book
    let isSelected: Bool
    let onTap: () -> Void
    
    @State private var isHovered = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            // Book Cover with Selection Indicator
            ZStack {
                BookCover(book: book, size: .small)
                
                // Progress overlay
                if book.progress > 0 {
                    VStack {
                        Spacer()
                        
                        HStack {
                            Text("\(Int(book.progress * 100))%")
                                .font(.caption2.weight(.semibold))
                                .foregroundStyle(.white)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 3)
                                .background(.ultraThinMaterial, in: Capsule())
                            Spacer()
                        }
                        .padding(.leading, 8)
                        .padding(.bottom, 8)
                    }
                }
                
                // Recent badge
                if book.isRecent {
                    VStack {
                        HStack {
                            Spacer()
                            Circle()
                                .fill(.white.opacity(0.8))
                                .frame(width: 6, height: 6)
                                .padding(.trailing, 8)
                                .padding(.top, 8)
                        }
                        Spacer()
                    }
                }
                
                // Selection Border
                if isSelected {
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(.white.opacity(0.8), lineWidth: 2)
                }
            }
            .scaleEffect(isHovered ? 1.05 : 1.0)
            .shadow(
                color: .black.opacity(isSelected ? 0.3 : 0.1),
                radius: isSelected ? 12 : 6,
                y: isSelected ? 8 : 4
            )
            
            // Book Info
            VStack(alignment: .leading, spacing: 4) {
                Text(book.title)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.white)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                
                Text(book.author)
                    .font(.caption2)
                    .foregroundStyle(.white.opacity(0.7))
                    .lineLimit(1)
                
                Text(book.genre)
                    .font(.caption2)
                    .foregroundStyle(.white.opacity(0.5))
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(.ultraThinMaterial.opacity(0.4), in: Capsule())
            }
        }
        .contentShape(Rectangle())
        .onTapGesture {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                onTap()
            }
        }
        .onHover { hovering in
            withAnimation(.easeInOut(duration: 0.2)) {
                isHovered = hovering
            }
        }
        .animation(.spring(response: 0.5, dampingFraction: 0.8), value: isSelected)
        .animation(.easeInOut(duration: 0.2), value: isHovered)
    }
}

// MARK: - FEATURED GLASS BUTTON STYLE
struct FeaturedGlassButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(.white)
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(
                                LinearGradient(
                                    colors: [
                                        .white.opacity(0.1),
                                        .clear
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(.white.opacity(0.3), lineWidth: 1)
                    )
            )
            .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
            .shadow(color: .black.opacity(0.2), radius: 8, y: 4)
            .animation(.spring(response: 0.3, dampingFraction: 0.8), value: configuration.isPressed)
    }
}



// MARK: - ENHANCED GLASS PROGRESS STYLE
struct EnhancedGlassProgressStyle: ProgressViewStyle {
    func makeBody(configuration: Configuration) -> some View {
        let progress = configuration.fractionCompleted ?? 0.0
        
        ZStack(alignment: .leading) {
            // Background track
            RoundedRectangle(cornerRadius: 6)
                .fill(.ultraThinMaterial)
                .frame(height: 6)
                .overlay(
                    RoundedRectangle(cornerRadius: 6)
                        .stroke(.white.opacity(0.1), lineWidth: 0.5)
                )
            
            // Progress fill
            RoundedRectangle(cornerRadius: 6)
                .fill(
                    LinearGradient(
                        colors: [
                            .white.opacity(0.9),
                            .white.opacity(0.7)
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .frame(width: 120 * CGFloat(progress), height: 6)
                .overlay(
                    RoundedRectangle(cornerRadius: 6)
                        .fill(.white.opacity(0.2))
                )
                .animation(.spring(response: 1.0, dampingFraction: 0.8), value: progress)
        }
    }
}


#Preview {
    ContentView()
}
