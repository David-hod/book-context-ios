//
//  PDFReaderView.swift
//  book-context
//

import SwiftUI
@preconcurrency import PDFKit
import UIKit

struct PDFReaderView: View {
    @StateObject private var viewModel: PDFReaderViewModel
    @State private var currentPageIndex: Int = 0
    var onAIButtonTap: ((PDFDocument, Int) -> Void)?
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    @Environment(\.colorScheme) private var colorScheme
    
    init(book: Book, onAIButtonTap: ((PDFDocument, Int) -> Void)? = nil) {
        _viewModel = StateObject(wrappedValue: PDFReaderViewModel(book: book))
        self.onAIButtonTap = onAIButtonTap
    }
    
    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            // Liquid Glass-friendly background (parity with LibraryView)
            Group {
                let bg1: Color = (colorScheme == .dark) ? .black : .white
                let bg2: Color = (colorScheme == .dark) ? .black.opacity(0.9) : .gray.opacity(0.06)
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
            .ignoresSafeArea()
            if !reduceTransparency {
                Rectangle().fill(.ultraThinMaterial).ignoresSafeArea()
                Rectangle().fill(Color.accentColor.opacity(0.06)).ignoresSafeArea()
            }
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
            
            if let document = viewModel.document {
                Button {
                    onAIButtonTap?(document, currentPageIndex)
                } label: {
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
        .navigationBarTitleDisplayMode(.inline)
        .task { viewModel.load() }
    }
}

// MARK: - PDFKit Wrapper (scoped to this feature)
private struct PDFKitReaderRepresentable: UIViewRepresentable {
    let document: PDFDocument
    @Binding var currentPageIndex: Int
    
    @MainActor
    class Coordinator: NSObject {
        var parent: PDFKitReaderRepresentable
        init(parent: PDFKitReaderRepresentable) { self.parent = parent }
        
        @objc func pageChanged(_ notification: Notification) {
            guard let pdfView = notification.object as? PDFView,
                  let doc = pdfView.document,
                  let page = pdfView.currentPage else { return }
            let index = doc.index(for: page)
            self.parent.currentPageIndex = index
        }
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }
    
    func makeUIView(context: Context) -> PDFView {
        let pdfView = PDFView()
        pdfView.autoScales = true
        pdfView.displayMode = .singlePageContinuous
        pdfView.displayDirection = .vertical
        pdfView.usePageViewController(true, withViewOptions: [UIPageViewController.OptionsKey.interPageSpacing: 8])
        pdfView.backgroundColor = .clear
        pdfView.document = document
        NotificationCenter.default.addObserver(context.coordinator, selector: #selector(Coordinator.pageChanged(_:)), name: .PDFViewPageChanged, object: pdfView)
        if let page = pdfView.currentPage ?? document.page(at: 0) {
            let index = document.index(for: page)
            DispatchQueue.main.async { self.currentPageIndex = index }
        }
        return pdfView
    }
    
    static func dismantleUIView(_ uiView: PDFView, coordinator: Coordinator) {
        NotificationCenter.default.removeObserver(coordinator, name: .PDFViewPageChanged, object: uiView)
    }
    
    func updateUIView(_ uiView: PDFView, context: Context) {
        if uiView.document !== document {
            uiView.document = document
        }
    }
}


