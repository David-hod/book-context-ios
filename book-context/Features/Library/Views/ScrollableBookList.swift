//
//  ScrollableBookList.swift
//  book-context
//
//  Created by David Hodeffi on 08/09/2025.
//

import SwiftUI

// MARK: - SCROLLABLE BOOK TILES (Bottom 2/3)
struct ScrollableBookList: View {
    @ObservedObject var viewModel: LibraryViewModel
    
    var body: some View {
        VStack(spacing: 0) {
            // Subtle Search Header
            VStack(spacing: 20) {
                // Liquid Glass Search Bar
                HStack(spacing: 12) {
                    Image(systemName: "magnifyingglass")
                        .foregroundStyle(.white.opacity(0.4))
                        .font(.system(size: 16))
                    
                    TextField("Search library...", text: $viewModel.searchText)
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
                    ForEach(viewModel.filteredBooks) { book in
                        BookTile(
                            book: book,
                            isSelected: viewModel.selectedBook?.id == book.id,
                            onTap: { viewModel.selectBook(book) }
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
