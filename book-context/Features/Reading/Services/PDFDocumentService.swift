//
//  PDFDocumentService.swift
//  book-context
//

import Foundation
@preconcurrency import PDFKit
import OSLog

enum PDFDocumentServiceError: LocalizedError {
    case missingFileName
    case documentsDirectoryUnavailable
    case fileNotFound(String)
    case invalidDocument(String)
    
    var errorDescription: String? {
        switch self {
        case .missingFileName:
            return "No PDF file associated with this book."
        case .documentsDirectoryUnavailable:
            return "Documents directory is not accessible."
        case .fileNotFound(let name):
            return "PDF file not found: \(name)."
        case .invalidDocument(let name):
            return "Failed to open PDF: \(name)."
        }
    }
}

@MainActor
final class PDFDocumentService {
    private static let logger = Logger(subsystem: "com.bookcontext.app", category: "PDFDocumentService")
    
    @MainActor
    func loadDocument(for book: Book) async throws -> PDFDocument {
        guard let fileName = book.pdfFileName, !fileName.isEmpty else {
            Self.logger.error("Missing PDF file name for book: \(book.title)")
            throw PDFDocumentServiceError.missingFileName
        }
        
        let url = try await documentURL(forFileName: fileName)
        
        return try await withCheckedThrowingContinuation { continuation in
            Task(priority: .userInitiated) {
                if let document = PDFDocument(url: url) {
                    Self.logger.info("Loaded PDF document: \(url.lastPathComponent)")
                    continuation.resume(returning: document)
                } else {
                    Self.logger.error("Invalid PDF at URL: \(url.path, privacy: .public)")
                    continuation.resume(throwing: PDFDocumentServiceError.invalidDocument(url.lastPathComponent))
                }
            }
        }
    }
    
    private func documentURL(forFileName fileName: String) async throws -> URL {
        let fileManager = FileManager.default
        guard let documentsURL = fileManager.urls(for: .documentDirectory, in: .userDomainMask).first else {
            Self.logger.error("Documents directory not available")
            throw PDFDocumentServiceError.documentsDirectoryUnavailable
        }
        let url = documentsURL.appendingPathComponent(fileName)
        if fileManager.fileExists(atPath: url.path) {
            return url
        }
        Self.logger.warning("PDF not found in Documents: \(fileName, privacy: .public)")
        throw PDFDocumentServiceError.fileNotFound(fileName)
    }
}


