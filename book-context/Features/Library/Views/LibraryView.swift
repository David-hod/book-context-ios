//
//  LibraryView.swift
//  book-context
//
//  Created by David Hodeffi on 08/09/2025.
//

import SwiftUI

// MARK: - LIBRARY VIEW (Split Layout: 1/3 Pinned + 2/3 Scrollable)
struct LibraryView: View {
    @ObservedObject var viewModel: LibraryViewModel
    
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
                            book: viewModel.selectedBook, 
                            viewModel: viewModel
                        )
                        .frame(height: geometry.size.height * 0.33)
                        .background(.ultraThinMaterial.opacity(0.3))
                        
                        // BOTTOM 2/3 - SCROLLABLE BOOK LIST
                        ScrollableBookList(viewModel: viewModel)
                            .frame(height: geometry.size.height * 0.67)
                    }
                }
            }
            .ignoresSafeArea(.keyboard)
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
