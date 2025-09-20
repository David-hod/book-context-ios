//
//  PDFReaderView.swift
//  book-context
//

import SwiftUI
@preconcurrency import PDFKit
import OSLog

struct PDFReaderView: View {
    @StateObject private var viewModel: PDFReaderViewModel
    private static let logger = Logger(subsystem: "com.bookcontext.app", category: "PDFReaderView")
    
    init(book: Book) {
        _viewModel = StateObject(wrappedValue: PDFReaderViewModel(book: book))
    }
    
    init(viewModel: PDFReaderViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }
    
    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            ReaderBackground()
            ReaderContent(viewModel: viewModel)
            
            // Note: ReaderAIButton removed - Ask AI now works via text selection context menu
        }
        .navigationBarTitleDisplayMode(.inline)
        .task { viewModel.load() }
    }
}

// Components moved to Features/Reading/Views/Components
