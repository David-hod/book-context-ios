//
//  CoverRepository.swift
//  book-context
//
//  Created by Assistant on 13/09/2025.
//

import Foundation
import UIKit
import OSLog

protocol CoverRepository {
    func preloadSamplePDFsIfNeeded()
    func loadPersistedCovers(for books: [Book], completion: @escaping @Sendable ([UUID: UIImage]) -> Void)
    func regenerateAndLoadCover(for book: Book, completion: @escaping @MainActor (UIImage?) -> Void)
}

final class DefaultCoverRepository: CoverRepository {
    private static let logger = Logger(subsystem: "com.bookcontext.app", category: "CoverRepository")
    
    func preloadSamplePDFsIfNeeded() {
        PDFCoverService.shared.preloadPDFsIfNeeded()
    }
    
    func loadPersistedCovers(for books: [Book], completion: @escaping @Sendable ([UUID: UIImage]) -> Void) {
        PDFCoverService.shared.loadPersistedCoverImages(for: books, completion: completion)
    }
    
    func regenerateAndLoadCover(for book: Book, completion: @escaping @MainActor (UIImage?) -> Void) {
        guard let pdfFileName = book.pdfFileName else {
            Self.logger.warning("Cannot regenerate cover: no PDF file for book \(book.title)")
            Task { @MainActor in completion(nil) }
            return
        }
        Task {
            if let documentURL = PDFCoverService.shared.getDocumentURL(for: pdfFileName) {
                _ = PDFCoverService.shared.persistCoverImageIfNeeded(for: documentURL)
                let image = PDFCoverService.shared.loadPersistedCoverImage(from: documentURL)
                await MainActor.run { completion(image) }
            } else {
                await MainActor.run { completion(nil) }
            }
        }
    }
}
