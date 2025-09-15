//
//  PDFKitView.swift
//  book-context
//
//  Extracted wrapper for PDFView used by PDFReaderView content.
//

import SwiftUI
@preconcurrency import PDFKit
import UIKit

struct PDFKitReaderRepresentable: UIViewRepresentable {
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


