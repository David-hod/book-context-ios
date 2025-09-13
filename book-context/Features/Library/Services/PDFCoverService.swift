//
//  PDFCoverService.swift
//  book-context
//
//  Created by David Hodeffi on 10/09/2025.
//

import OSLog
import UIKit
import PDFKit

class PDFCoverService: @unchecked Sendable {
    private static let logger = Logger(subsystem: "com.bookcontext.app", category: "PDFCoverService")
    static let defaultPersistedCoverSize = CGSize(width: 240, height: 320)
    
    static let shared = PDFCoverService()
    
    init() {}
    
    /// Generates a cover image from the first page of a PDF
    /// - Parameters:
    ///   - fileName: The PDF file name (should be in the Documents directory)
    ///   - targetSize: The desired size for the cover image
    /// - Returns: UIImage of the PDF's first page, or nil if generation fails
    func generateCoverImage(for fileName: String, targetSize: CGSize) -> UIImage? {
        Self.logger.debug("Generate cover requested for '\(fileName)', size: {width=\(targetSize.width),height=\(targetSize.height)}")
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
        // Avoid heavy PDF work when running SwiftUI previews to prevent remote view services noise
        if ProcessInfo.processInfo.environment["XCODE_RUNNING_FOR_PREVIEWS"] == "1" {
            Self.logger.debug("Skipping PDF cover generation in Previews: \(documentURL.lastPathComponent)")
            return nil
        }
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
        
        // Render the page as an image using PDFPage draw for more control
        let renderer = UIGraphicsImageRenderer(size: targetSize, format: .default())
        let thumbnailImage = renderer.image { ctx in
            UIColor.clear.set()
            ctx.fill(CGRect(origin: .zero, size: targetSize))
            let pdfBox: PDFDisplayBox = .mediaBox
            let pageBounds = firstPage.bounds(for: pdfBox)
            let scale = min(targetSize.width / pageBounds.width, targetSize.height / pageBounds.height)
            let scaledSize = CGSize(width: pageBounds.width * scale, height: pageBounds.height * scale)
            let xOffset = (targetSize.width - scaledSize.width) / 2.0
            let yOffset = (targetSize.height - scaledSize.height) / 2.0
            Self.logger.debug("Rendering page with bounds: {w=\(pageBounds.width),h=\(pageBounds.height)}, scale=\(scale, privacy: .public), offsets: {x=\(xOffset, privacy: .public),y=\(yOffset, privacy: .public)}")
            ctx.cgContext.saveGState()
            // Flip UIKit's Y-down to PDF's Y-up, then translate to center and scale
            ctx.cgContext.translateBy(x: 0, y: targetSize.height)
            ctx.cgContext.scaleBy(x: 1, y: -1)
            ctx.cgContext.translateBy(x: xOffset, y: yOffset)
            ctx.cgContext.scaleBy(x: scale, y: scale)
            firstPage.draw(with: pdfBox, to: ctx.cgContext)
            ctx.cgContext.restoreGState()
        }
        
        Self.logger.info("Successfully generated cover image for: \(documentURL.lastPathComponent)")
        return thumbnailImage
    }
    
    /// Returns the URL for a persisted cover image next to the given PDF URL using naming: <file>.cover.png
    /// - Parameter documentURL: The URL of the PDF document
    /// - Returns: The expected URL of the cover image file
    func coverImageURL(for documentURL: URL) -> URL {
        return documentURL
            .deletingPathExtension()
            .appendingPathExtension("cover")
            .appendingPathExtension("png")
    }
    
    /// Generates and persists a cover image next to the given PDF document if it doesn't already exist
    /// - Parameters:
    ///   - documentURL: The URL of the PDF document
    ///   - targetSize: The desired size for the persisted image
    /// - Returns: The URL of the persisted cover image if successful
    func persistCoverImageIfNeeded(for documentURL: URL, targetSize: CGSize = PDFCoverService.defaultPersistedCoverSize) -> URL? {
        let coverURL = coverImageURL(for: documentURL)
        let fileManager = FileManager.default
        
        if fileManager.fileExists(atPath: coverURL.path) {
            Self.logger.debug("Cover already exists, skipping: \(coverURL.lastPathComponent)")
            return coverURL
        }
        Self.logger.info("Persisting cover for: \(documentURL.lastPathComponent) at: \(coverURL.lastPathComponent) size: {w=\(targetSize.width),h=\(targetSize.height)}")
        
        guard let image = generateCoverImage(from: documentURL, targetSize: targetSize) else {
            Self.logger.error("Failed to generate cover for persistence: \(documentURL.lastPathComponent)")
            return nil
        }
        
        guard let pngData = image.pngData() else {
            Self.logger.error("Failed to encode cover PNG for: \(documentURL.lastPathComponent)")
            return nil
        }
        
        do {
            try pngData.write(to: coverURL, options: [.atomic])
            Self.logger.info("Persisted cover next to PDF: \(coverURL.lastPathComponent)")
            return coverURL
        } catch {
            Self.logger.error("Error writing cover file \(coverURL.lastPathComponent): \(error.localizedDescription)")
            return nil
        }
    }
    
    /// Loads a persisted cover image if available for a given PDF document URL
    /// - Parameter documentURL: The URL of the PDF document
    /// - Returns: UIImage if found on disk, nil otherwise
    func loadPersistedCoverImage(from documentURL: URL) -> UIImage? {
        let coverURL = coverImageURL(for: documentURL)
        guard FileManager.default.fileExists(atPath: coverURL.path) else {
            Self.logger.debug("Persisted cover not found: \(coverURL.lastPathComponent)")
            return nil
        }
        Self.logger.debug("Loading persisted cover: \(coverURL.lastPathComponent)")
        return UIImage(contentsOfFile: coverURL.path)
    }
    
    /// Loads a persisted cover image using the PDF file name (looked up in Documents directory)
    /// - Parameter fileName: PDF file name
    /// - Returns: UIImage if found on disk, nil otherwise
    func loadPersistedCoverImage(for fileName: String) -> UIImage? {
        guard let documentURL = getDocumentURL(for: fileName) else { return nil }
        return loadPersistedCoverImage(from: documentURL)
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
        let fileManager = FileManager.default
        let bundle = Bundle.main
        
        guard let documentsURL = fileManager.urls(for: .documentDirectory, in: .userDomainMask).first else {
            Self.logger.error("Could not access Documents directory for preloading")
            return
        }
        
        let samplePDFs = ["AI_Books_Assistant_Demo", "Clean-Code"]
        
        // Early exit if all sample PDFs and their covers already exist
        let allPresent = samplePDFs.allSatisfy { name in
            let pdfURL = documentsURL.appendingPathComponent("\(name).pdf")
            let coverURL = coverImageURL(for: pdfURL)
            return fileManager.fileExists(atPath: pdfURL.path) && fileManager.fileExists(atPath: coverURL.path)
        }
        if allPresent {
            Self.logger.debug("Preload skipped: all sample PDFs and covers already present")
            return
        }
        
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
            
            // Ensure a persisted cover exists for the preloaded PDF
            _ = persistCoverImageIfNeeded(for: destinationURL, targetSize: Self.defaultPersistedCoverSize)
        }
    }
    
    /// Generates cover images for multiple books concurrently
    /// - Parameters:
    ///   - books: Array of books to generate covers for
    ///   - targetSize: The desired size for the cover images
    ///   - completion: Completion handler with dictionary mapping book IDs to cover images
    func generateCoverImages(for books: [Book], targetSize: CGSize, completion: @escaping @Sendable ([UUID: UIImage]) -> Void) {
        Self.logger.info("Starting dynamic cover generation for \(books.count) books at size {w=\(targetSize.width),h=\(targetSize.height)}")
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
            Self.logger.info("Dynamic cover generation completed. Success: \(coverImages.count)/\(books.filter{ $0.pdfFileName != nil }.count)")
        }
    }

    /// Loads persisted cover images for multiple books concurrently from disk
    /// - Parameters:
    ///   - books: Array of books to load covers for
    ///   - completion: Completion handler with dictionary mapping book IDs to cover images
    func loadPersistedCoverImages(for books: [Book], completion: @escaping @Sendable ([UUID: UIImage]) -> Void) {
        // Avoid IO during SwiftUI previews
        if ProcessInfo.processInfo.environment["XCODE_RUNNING_FOR_PREVIEWS"] == "1" {
            Task { @MainActor in completion([:]) }
            return
        }
        
        Self.logger.info("Loading persisted covers for \(books.count) books")
        Task {
            var coverImages: [UUID: UIImage] = [:]
            
            await withTaskGroup(of: (UUID, UIImage)?.self) { group in
                for book in books {
                    guard let pdfFileName = book.pdfFileName else {
                        Self.logger.debug("Skipping persisted cover load for '\(book.title)': No PDF file specified")
                        continue
                    }
                    
                    group.addTask { [weak self] in
                        guard let self = self, let documentURL = self.getDocumentURL(for: pdfFileName) else {
                            return nil
                        }
                        if let image = self.loadPersistedCoverImage(from: documentURL) {
                            Self.logger.info("Loaded persisted cover for '\(book.title)'")
                            return (book.id, image)
                        } else {
                            Self.logger.warning("No persisted cover found for '\(book.title)' at expected path: \(self.coverImageURL(for: documentURL).lastPathComponent)")
                            return nil
                        }
                    }
                }
                
                for await result in group {
                    if let (bookId, coverImage) = result {
                        coverImages[bookId] = coverImage
                    }
                }
            }
            
            await MainActor.run {
                completion(coverImages)
            }
            Self.logger.info("Persisted cover load completed. Loaded: \(coverImages.count)/\(books.filter{ $0.pdfFileName != nil }.count)")
        }
    }
}
