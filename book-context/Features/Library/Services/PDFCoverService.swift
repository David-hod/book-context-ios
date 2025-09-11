//
//  PDFCoverService.swift
//  book-context
//
//  Created by David Hodeffi on 10/09/2025.
//

import UIKit
import PDFKit
import OSLog

class PDFCoverService: @unchecked Sendable {
    private static let logger = Logger(subsystem: "com.bookcontext.app", category: "PDFCoverService")
    
    static let shared = PDFCoverService()
    
    init() {}
    
    /// Generates a cover image from the first page of a PDF
    /// - Parameters:
    ///   - fileName: The PDF file name (should be in the Documents directory)
    ///   - targetSize: The desired size for the cover image
    /// - Returns: UIImage of the PDF's first page, or nil if generation fails
    func generateCoverImage(for fileName: String, targetSize: CGSize) -> UIImage? {
        guard let documentURL = getDocumentURL(for: fileName) else {
            Self.logger.error("Failed to construct URL for PDF file: '\(fileName)' - Documents directory not accessible")
            return nil
        }
        
        // Check if file exists
        guard FileManager.default.fileExists(atPath: documentURL.path) else {
            Self.logger.warning("PDF file not found: '\(fileName)' at path: \(documentURL.path)")
            Self.logger.info("To fix: Add '\(fileName)' to the app's Documents directory or update the book's pdfFileName")
            return nil
        }
        
        return generateCoverImage(from: documentURL, targetSize: targetSize)
    }
    
    /// Generates a cover image from a PDF document URL
    /// - Parameters:
    ///   - documentURL: The URL of the PDF document
    ///   - targetSize: The desired size for the cover image
    /// - Returns: UIImage of the PDF's first page, or nil if generation fails
    func generateCoverImage(from documentURL: URL, targetSize: CGSize) -> UIImage? {
        Self.logger.info("Attempting to generate cover for: \(documentURL.lastPathComponent)")
        
        // Load the PDF document
        guard let pdfDocument = PDFDocument(url: documentURL) else {
            Self.logger.error("Invalid PDF document: '\(documentURL.lastPathComponent)' - File may be corrupted or not a valid PDF")
            return nil
        }
        
        // Get the first page
        guard let firstPage = pdfDocument.page(at: 0) else {
            Self.logger.error("PDF document has no pages: '\(documentURL.lastPathComponent)' - Empty or invalid PDF")
            return nil
        }
        
        // Render the page as an image
        let thumbnailImage = firstPage.thumbnail(of: targetSize, for: .mediaBox)
        
        Self.logger.info("Successfully generated cover image for: \(documentURL.lastPathComponent)")
        return thumbnailImage
    }
    
    /// Gets the URL for a PDF file in the Documents directory
    /// - Parameter fileName: The name of the PDF file
    /// - Returns: URL pointing to the file in the Documents directory
    func getDocumentURL(for fileName: String) -> URL? {
        let fileManager = FileManager.default
        guard let documentsURL = fileManager.urls(for: .documentDirectory, in: .userDomainMask).first else {
            Self.logger.error("Could not access Documents directory")
            return nil
        }
        
        // Log the actual Documents path for development
        Self.logger.info("Documents directory path: \(documentsURL.path)")
        
        return documentsURL.appendingPathComponent(fileName)
    }
    
    /// Preloads sample PDF files from app bundle to Documents directory for development/testing
    /// In production, users import their own PDFs - no sample data needed
    func preloadPDFsIfNeeded() {
        #if DEBUG
        let fileManager = FileManager.default
        let bundle = Bundle.main
        
        guard let documentsURL = fileManager.urls(for: .documentDirectory, in: .userDomainMask).first else {
            Self.logger.error("Could not access Documents directory for preloading")
            return
        }
        
        let samplePDFs = ["AI_Books_Assistant_Demo", "Clean-Code"]
        
        for pdfName in samplePDFs {
            let destinationURL = documentsURL.appendingPathComponent("\(pdfName).pdf")
            
            // Check if the file already exists in the Documents directory
            if !fileManager.fileExists(atPath: destinationURL.path) {
                // Get source URL from app bundle
                guard let sourceURL = bundle.url(forResource: pdfName, withExtension: "pdf") else {
                    Self.logger.warning("PDF not found in app bundle: \(pdfName).pdf")
                    continue
                }
                
                do {
                    try fileManager.copyItem(at: sourceURL, to: destinationURL)
                    Self.logger.info("Successfully preloaded PDF to Documents directory: \(pdfName).pdf")
                } catch {
                    Self.logger.error("Error preloading file \(pdfName).pdf: \(error.localizedDescription)")
                }
            } else {
                Self.logger.debug("PDF already exists in Documents: \(pdfName).pdf")
            }
        }
        #else
        Self.logger.info("Production build - no sample PDFs preloaded. Users will import their own PDFs.")
        #endif
    }
    
    /// Generates cover images for multiple books concurrently
    /// - Parameters:
    ///   - books: Array of books to generate covers for
    ///   - targetSize: The desired size for the cover images
    ///   - completion: Completion handler with dictionary mapping book IDs to cover images
    func generateCoverImages(for books: [Book], targetSize: CGSize, completion: @escaping @Sendable ([UUID: UIImage]) -> Void) {
        Task {
            var coverImages: [UUID: UIImage] = [:]
            
            // Use TaskGroup for concurrent processing with proper isolation
            await withTaskGroup(of: (UUID, UIImage)?.self) { group in
                for book in books {
                    guard let pdfFileName = book.pdfFileName else { 
                        Self.logger.warning("Skipping cover generation for '\(book.title)': No PDF file specified")
                        continue 
                    }
                    
                    group.addTask { [weak self] in
                        if let coverImage = self?.generateCoverImage(for: pdfFileName, targetSize: targetSize) {
                            Self.logger.info("Cover generated successfully for '\(book.title)' from '\(pdfFileName)'")
                            return (book.id, coverImage)
                        } else {
                            Self.logger.warning("Cover generation failed for '\(book.title)' from '\(pdfFileName)'")
                        }
                        return nil
                    }
                }
                
                for await result in group {
                    if let (bookId, coverImage) = result {
                        coverImages[bookId] = coverImage
                    }
                }
            }
            
            // Call completion on main queue
            await MainActor.run {
                completion(coverImages)
            }
        }
    }
}
