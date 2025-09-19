//
//  PDFKitView.swift
//  book-context
//
//  Extracted wrapper for PDFView used by PDFReaderView content.
//

import SwiftUI
@preconcurrency import PDFKit
import UIKit
import OSLog

@MainActor
class CustomPDFView: PDFView {
    static let logger = Logger(subsystem: "com.bookcontext.app", category: "CustomPDFView")
    /// Closure to bridge the Ask AI action to SwiftUI/Coordinator
    var onAskAI: ((String) -> Void)?

    override var canBecomeFirstResponder: Bool { true }

    /// Only allow Ask AI when there is a non-empty selection
    override func canPerformAction(_ action: Selector, withSender sender: Any?) -> Bool {
        let isAskAI = (action == #selector(askAI(_:)))
        let canPerform = isAskAI ? (self.currentSelection?.string?.isEmpty == false) : super.canPerformAction(action, withSender: sender)
        return canPerform
    }

    /// Handler for the Ask AI menu action
    @objc func askAI(_ sender: Any?) {
        guard let selectedText = self.currentSelection?.string else { return }
        NotificationCenter.default.post(name: .pdfViewDidAskAI, object: selectedText)
        Self.logger.info("Ask AI selected text: \(selectedText)")
    }

    /// Customize the context menu to add the Ask AI action
    override func buildMenu(with builder: UIMenuBuilder) {
        super.buildMenu(with: builder)
        let askAI = UIAction(
            title: "Ask AI",
            image: nil,
            identifier: UIAction.Identifier("com.bookcontext.askAI")
        ) { [weak self] _ in
            guard let self = self, let selectedText = self.currentSelection?.string else { return }
            NotificationCenter.default.post(name: .pdfViewDidAskAI, object: selectedText)
            Self.logger.info("Ask AI selected text: \(selectedText)")
        }
        let askAIMenu = UIMenu(
            title: "",
            image: nil,
            identifier: UIMenu.Identifier("com.bookcontext.menu.askAI"),
            options: .displayInline,
            children: [askAI]
        )
        builder.insertChild(askAIMenu, atStartOfMenu: .standardEdit)
    }
}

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
        func handleAskAI(_ selectedText: String) {
            // Post notification to bridge to SwiftUI
            NotificationCenter.default.post(name: .pdfViewDidAskAI, object: selectedText)
            CustomPDFView.logger.info("Ask AI selected text: \(selectedText)")
        }
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }
    
    func makeUIView(context: Context) -> PDFView {
        let pdfView = CustomPDFView()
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
        // Bridge Ask AI action to Coordinator
        pdfView.onAskAI = { selectedText in
            context.coordinator.handleAskAI(selectedText)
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

// Notification name for bridging Ask AI action to SwiftUI
extension Notification.Name {
    static let pdfViewDidAskAI = Notification.Name("pdfViewDidAskAI")
}


