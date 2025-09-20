//
//  ReaderContent.swift
//  book-context
//
//  Extracted from PDFReaderView for better readability and reuse within Reading feature.
//

import SwiftUI
@preconcurrency import PDFKit

struct ConversationData: Identifiable {
    let id = UUID()
    let selectedText: String
}

struct ReaderContent: View {
    @ObservedObject var viewModel: PDFReaderViewModel
    @State private var conversationData: ConversationData?
    
    var body: some View {
        Group {
            if let document = viewModel.document {
                CustomPDFViewWrapper(document: document)
                    .ignoresSafeArea()
                    .accessibilityIdentifier("PDFReaderView.Content")
                    // Observe Ask AI notifications and present sheet when triggered
                    .onAppear {
                        NotificationCenter.default.addObserver(forName: .pdfViewDidAskAI, object: nil, queue: .main) { notification in
                            if let text = notification.object as? String, !text.isEmpty {
                                Task { @MainActor in
                                    self.conversationData = ConversationData(selectedText: text)
                                }
                            }
                        }
                    }
                    .onDisappear {
                        NotificationCenter.default.removeObserver(self, name: .pdfViewDidAskAI, object: nil)
                    }
                    .sheet(item: $conversationData) { data in
                        ConversationView(selectedText: data.selectedText)
                            .presentationDetents([.large])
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



