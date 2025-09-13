//
//  LibraryView.swift
//  book-context
//
//  Created by David Hodeffi on 08/09/2025.
//

import SwiftUI

// MARK: - LIBRARY VIEW (Grid-only)
struct LibraryView: View {
    @ObservedObject var viewModel: LibraryViewModel
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    @Environment(\.colorScheme) private var colorScheme
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Hidden navigation trigger to reader when a book is selected
                NavigationLink(isActive: Binding(
                    get: { viewModel.selectedBook != nil },
                    set: { active in if !active { viewModel.clearSelection() } }
                )) {
                    if let book = viewModel.selectedBook {
                        PDFReaderView(book: book)
                    } else {
                        EmptyView()
                    }
                } label: {
                    EmptyView()
                }
                .accessibilityHidden(true)
                .opacity(0)
                
                // Liquid Glass-friendly background
                Group {
                    // Pure SwiftUI colors for background to avoid UIKit
                    let bg1: Color = (colorScheme == .dark) ? .black : .white
                    let bg2: Color = (colorScheme == .dark) ? .black.opacity(0.9) : .gray.opacity(0.06)
                    if reduceTransparency {
                        bg1
                    } else {
                        LinearGradient(
                            colors: [bg1, bg2],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    }
                }
                .ignoresSafeArea()
                
                // Tinted liquid layer
                if !reduceTransparency {
                    Rectangle()
                        .fill(.ultraThinMaterial)
                        .ignoresSafeArea()
                    Rectangle()
                        .fill(Color.accentColor.opacity(0.06))
                        .ignoresSafeArea()
                }
                
                VStack(spacing: 16) {
                    
                    // Grid of readable book tiles
                    ScrollView {
                        LazyVGrid(
                            columns: [GridItem(.adaptive(minimum: 200, maximum: 240), spacing: 24)],
                            spacing: 24
                        ) {
                            ForEach(viewModel.filteredBooks) { book in
                                BookGridItem(book: book, reduceMotion: reduceMotion) {
                                    viewModel.selectBook(book)
                                }
                            }
                        }
                        .padding(.horizontal, 24)
                        .padding(.bottom, 24)
                    }
                }
            }
            .navigationTitle("My Library")
            .toolbar {
                ToolbarItemGroup(placement: .automatic) {
                    Menu {
                        Picker("Genre", selection: $viewModel.selectedGenre) {
                            ForEach(viewModel.genres, id: \.self) { genre in
                                Text(genre).tag(genre)
                            }
                        }
                    } label: {
                        Text("Filter")
                    }
                    
                    Button {
                        // Mock add book action
                    } label: {
                        Text("Add")
                    }
                }
            }
            .task {
                await viewModel.loadIfNeeded()
            }
        }
    }
}

// Assistant sheet removed for simplification

// MARK: - Book Grid Item (Extracted for type-check perf and reuse)
private struct BookGridItem: View {
    let book: Book
    let reduceMotion: Bool
    let onSelect: () -> Void
    
    var body: some View {
        Button {
            if reduceMotion {
                onSelect()
            } else {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                    onSelect()
                }
            }
        } label: {
            LazyVStack(alignment: .leading, spacing: 10) {
                BookCover(book: book, size: .featured)
                    .shadow(color: .black.opacity(0.15), radius: 10, y: 6)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(
                                LinearGradient(
                                    colors: [
                                        Color.secondary.opacity(0.3),
                                        Color.secondary.opacity(0.15)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 0.8
                            )
                    )
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(book.title)
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(.primary)
                        .lineLimit(2)
                    Text(book.author)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .transition(.opacity.combined(with: .scale))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(book.title), by \(book.author)")
        .accessibilityHint("Double tap to open")
    }
}
