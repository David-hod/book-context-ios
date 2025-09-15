//
//  ReaderContent.swift
//  book-context
//
//  Extracted from PDFReaderView for better readability and reuse within Reading feature.
//

import SwiftUI
@preconcurrency import PDFKit

struct ReaderContent: View {
    @ObservedObject var viewModel: PDFReaderViewModel
    @Binding var currentPageIndex: Int
    
    var body: some View {
        Group {
            if let document = viewModel.document {
                PDFKitReaderRepresentable(document: document, currentPageIndex: $currentPageIndex)
                    .ignoresSafeArea()
                    .accessibilityIdentifier("PDFReaderView.Content")
            } else if viewModel.isLoading {
                ProgressView("Opening PDF...")
                    .progressViewStyle(EnhancedGlassProgressStyle())
                    .accessibilityIdentifier("PDFReaderView.Loading")
            } else if let error = viewModel.error {
                ContentUnavailableView("Unable to open PDF", systemImage: IconNames.docRichtext, description: Text(error.localizedDescription))
                    .accessibilityIdentifier("PDFReaderView.Error")
            } else {
                ProgressView("Preparing...")
                    .progressViewStyle(EnhancedGlassProgressStyle())
                    .accessibilityIdentifier("PDFReaderView.Preparing")
            }
        }
    }
}


