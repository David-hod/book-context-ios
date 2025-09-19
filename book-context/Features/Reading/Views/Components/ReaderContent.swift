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
    @State private var showAskAIAlert = false
    @State private var selectedText: String? = nil
    
    var body: some View {
        Group {
            if let document = viewModel.document {
                PDFKitReaderRepresentable(document: document, currentPageIndex: $currentPageIndex)
                    .ignoresSafeArea()
                    .accessibilityIdentifier("PDFReaderView.Content")
                    // Observe Ask AI notifications and present alert when triggered
                    .onAppear {
                        NotificationCenter.default.addObserver(forName: .pdfViewDidAskAI, object: nil, queue: .main) { notification in
                            if let text = notification.object as? String {
                                Task { @MainActor in
                                    self.selectedText = text
                                    self.showAskAIAlert = true
                                }
                            }
                        }
                    }
                    .onDisappear {
                        NotificationCenter.default.removeObserver(self, name: .pdfViewDidAskAI, object: nil)
                    }
                    .alert(isPresented: $showAskAIAlert) {
                        Alert(
                            title: Text("Ask AI"),
                            message: Text(selectedText ?? ""),
                            dismissButton: .default(Text("OK"))
                        )
                    }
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


