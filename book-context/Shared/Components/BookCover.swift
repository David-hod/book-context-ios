//
//  BookCover.swift
//  book-context
//
//  Created by David Hodeffi on 08/09/2025.
//

import SwiftUI

struct BookCover: View {
    let book: Book
    let size: CoverSize
    
    @ObservedObject private var coverCache = CoverImageCache.shared
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    
    enum CoverSize {
        case small, large, featured, hero
        
        var dimensions: (width: CGFloat, height: CGFloat) {
            switch self {
            case .small: return (80, 110)
            case .large: return (120, 160)
            case .featured: return (160, 220)
            case .hero: return (240, 320)  // Much larger for pinned section
            }
        }
        
        var cornerRadius: CGFloat {
            switch self {
            case .small: return 8
            case .large: return 12
            case .featured: return 16
            case .hero: return 20
            }
        }
    }
    
    var body: some View {
        let dims = size.dimensions
        let isPreview = ProcessInfo.processInfo.environment["XCODE_RUNNING_FOR_PREVIEWS"] == "1"
        
        ZStack {
            if isPreview {
                // In previews, avoid PDF/thumbnail work and remote view bridges
                fallbackGradientView
            } else if let coverImage = coverCache.coverImage(for: book.id) {
                // Display actual PDF cover
                Image(uiImage: coverImage)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: dims.width, height: dims.height)
                    .clipped()
                    .clipShape(RoundedRectangle(cornerRadius: size.cornerRadius))
                
                // Subtle glass overlay for consistency (avoid in previews or when transparency reduced)
                if !reduceTransparency && !isPreview {
                    RoundedRectangle(cornerRadius: size.cornerRadius)
                        .fill(
                            LinearGradient(
                                colors: [
                                    .white.opacity(0.10),
                                    .white.opacity(0.02),
                                    .clear,
                                    .white.opacity(0.01)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                }
            } else {
                // Fallback to generic gradient design
                fallbackGradientView
            }
        }
        .frame(width: dims.width, height: dims.height)
        .shadow(color: .black.opacity(0.2), radius: 8, y: 4)
    }
    
    private var fallbackGradientView: some View {
        ZStack {
            // Clean neutral base
            RoundedRectangle(cornerRadius: size.cornerRadius)
                .fill(
                    LinearGradient(
                        colors: [
                            Color(.secondarySystemBackground),
                            Color(.tertiarySystemBackground),
                            Color(.secondarySystemBackground)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            
            // Glass material layer (disabled if Reduce Transparency or Previews)
            if !(reduceTransparency || ProcessInfo.processInfo.environment["XCODE_RUNNING_FOR_PREVIEWS"] == "1") {
                RoundedRectangle(cornerRadius: size.cornerRadius)
                    .fill(.ultraThinMaterial)
            }
            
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
            // Accent tint veil for tinted liquid look
            RoundedRectangle(cornerRadius: size.cornerRadius)
                .fill(Color.accentColor.opacity(0.05))
        }
    }
}
