//
//  ReaderAIButton.swift
//  book-context
//
//  Extracted from PDFReaderView for better readability and reuse within Reading feature.
//

import SwiftUI

struct ReaderAIButton: View {
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Icons.sparkles
                .symbolRenderingMode(.hierarchical)
                .imageScale(.large)
                .font(.system(size: 24, weight: .bold))
                .foregroundStyle(.tint)
                .padding(16)
                .contentShape(Rectangle())
                .accessibilityLabel("Ask AI")
                .accessibilityHint("Open AI assistant for this page")
        }
        .buttonStyle(.plain)
        .padding(.trailing, 20)
        .padding(.bottom, 20)
        .accessibilityIdentifier("PDFReaderView.AIButton")
    }
}


