//
//  ReaderBackground.swift
//  book-context
//
//  Extracted from PDFReaderView for better readability and reuse within Reading feature.
//

import SwiftUI

struct ReaderBackground: View {
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    @Environment(\.colorScheme) private var colorScheme
    
    var body: some View {
        ZStack {
            let bg1: Color = (colorScheme == .dark) ? .black : .white
            let bg2: Color = (colorScheme == .dark) ? .black.opacity(0.9) : .gray.opacity(0.06)
            Group {
                if reduceTransparency {
                    bg1
                } else {
                    LinearGradient(
                        colors: [bg1, bg2],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                }
            }
            if !reduceTransparency {
                Rectangle().fill(.ultraThinMaterial)
                Rectangle().fill(Color.accentColor.opacity(0.06))
            }
        }
        .ignoresSafeArea()
    }
}


