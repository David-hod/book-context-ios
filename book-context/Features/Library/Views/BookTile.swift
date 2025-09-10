//
//  BookTile.swift
//  book-context
//
//  Created by David Hodeffi on 08/09/2025.
//

import SwiftUI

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
