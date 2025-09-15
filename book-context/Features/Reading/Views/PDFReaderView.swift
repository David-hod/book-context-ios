//
//  PDFReaderView.swift
//  book-context
//

import SwiftUI
@preconcurrency import PDFKit
import UIKit
import OSLog

struct PDFReaderView: View {
    @StateObject private var viewModel: PDFReaderViewModel
    var onAIButtonTap: ((PDFDocument, Int) -> Void)?
    private static let logger = Logger(subsystem: "com.bookcontext.app", category: "PDFReaderView")
    
    init(book: Book, onAIButtonTap: ((PDFDocument, Int) -> Void)? = nil) {
        _viewModel = StateObject(wrappedValue: PDFReaderViewModel(book: book))
        self.onAIButtonTap = onAIButtonTap
    }
    
    init(viewModel: PDFReaderViewModel, onAIButtonTap: ((PDFDocument, Int) -> Void)? = nil) {
        _viewModel = StateObject(wrappedValue: viewModel)
        self.onAIButtonTap = onAIButtonTap
    }
    
    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            ReaderBackground()
            ReaderContent(
                viewModel: viewModel,
                currentPageIndex: Binding(
                    get: { viewModel.currentPageIndex },
                    set: { viewModel.currentPageIndex = $0 }
                )
            )
            
            if let document = viewModel.document {
                ReaderAIButton {
                    Self.logger.info("AI button tapped at page: \(self.viewModel.currentPageIndex)")
                    onAIButtonTap?(document, viewModel.currentPageIndex)
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .task { viewModel.load() }
    }
}

// Components moved to Features/Reading/Views/Components
