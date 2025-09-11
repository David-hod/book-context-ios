//
//  CoverImageCache.swift
//  book-context
//
//  Created by David Hodeffi on 10/09/2025.
//

import UIKit
import OSLog

/// Manages cover images for books with memory-efficient caching
@MainActor
class CoverImageCache: ObservableObject {
    private static let logger = Logger(subsystem: "com.bookcontext.app", category: "CoverImageCache")
    
    static let shared = CoverImageCache()
    
    @Published private var coverImages: [UUID: UIImage] = [:]
    
    private init() {}
    
    /// Gets cover image for a book
    func coverImage(for bookId: UUID) -> UIImage? {
        return coverImages[bookId]
    }
    
    /// Sets cover image for a book
    func setCoverImage(_ image: UIImage?, for bookId: UUID) {
        if let image = image {
            coverImages[bookId] = image
            Self.logger.info("Cover image cached for book: \(bookId)")
        } else {
            coverImages.removeValue(forKey: bookId)
            Self.logger.info("Cover image removed for book: \(bookId)")
        }
    }
    
    /// Updates multiple cover images at once
    func updateCoverImages(_ images: [UUID: UIImage]) {
        for (bookId, image) in images {
            coverImages[bookId] = image
        }
        Self.logger.info("Updated \(images.count) cover images")
    }
    
    /// Removes cover image for a book
    func removeCoverImage(for bookId: UUID) {
        coverImages.removeValue(forKey: bookId)
        Self.logger.info("Removed cover image for book: \(bookId)")
    }
    
    /// Clears all cached cover images
    func clearCache() {
        let count = coverImages.count
        coverImages.removeAll()
        Self.logger.info("Cleared \(count) cached cover images")
    }
    
    /// Returns the number of cached images
    var cachedImageCount: Int {
        return coverImages.count
    }
    
    /// Checks if a cover image exists for the given book ID
    func hasCoverImage(for bookId: UUID) -> Bool {
        return coverImages[bookId] != nil
    }
}



