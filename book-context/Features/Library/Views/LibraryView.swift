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
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Liquid Glass-friendly background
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
                            .foregroundStyle(.white.opacity(0.9))
                    }
                    
                    Button {
                        // Mock add book action
                    } label: {
                        Text("Add")
                            .foregroundStyle(.white.opacity(0.9))
                    }
                }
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
            VStack(alignment: .leading, spacing: 10) {
                BookCover(book: book, size: .featured)
                    .shadow(color: .black.opacity(0.15), radius: 10, y: 6)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(
                                LinearGradient(
                                    colors: [
                                        .white.opacity(0.25),
                                        .white.opacity(0.08)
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
                        .foregroundStyle(.white)
                        .lineLimit(2)
                    Text(book.author)
                        .font(.caption2)
                        .foregroundStyle(.white.opacity(0.7))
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
