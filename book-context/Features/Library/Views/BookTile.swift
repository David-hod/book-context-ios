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
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    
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
                                .foregroundStyle(.primary)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 3)
                                .background(
                                    reduceTransparency ? AnyShapeStyle(Color(.tertiarySystemBackground)) : AnyShapeStyle(.ultraThinMaterial),
                                    in: Capsule()
                                )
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
                                .fill(Color(.systemFill).opacity(0.8))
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
                        .stroke(Color.accentColor.opacity(0.9), lineWidth: 2)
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
                    .foregroundStyle(.primary)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                
                Text(book.author)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                
                Text(book.genre)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(
                        reduceTransparency ? AnyShapeStyle(Color(.tertiarySystemBackground).opacity(0.6)) : AnyShapeStyle(.ultraThinMaterial.opacity(0.4)),
                        in: Capsule()
                    )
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
