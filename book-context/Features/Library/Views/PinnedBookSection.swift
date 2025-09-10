//
//  PinnedBookSection.swift
//  book-context
//
//  Created by David Hodeffi on 08/09/2025.
//

import SwiftUI

// MARK: - PINNED BOOK SECTION (Top 1/3) - Centered & Focused
struct PinnedBookSection: View {
    let book: Book?
    @ObservedObject var viewModel: LibraryViewModel
    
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
