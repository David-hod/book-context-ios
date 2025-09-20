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
            self?.askAI(nil) // Reuse the existing method to avoid duplication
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

/// Minimal wrapper for CustomPDFView - only handles SwiftUI integration
struct CustomPDFViewWrapper: UIViewRepresentable {
    let document: PDFDocument
    
    func makeUIView(context: Context) -> CustomPDFView {
        let pdfView = CustomPDFView()
        pdfView.autoScales = true
        pdfView.displayMode = .singlePageContinuous
        pdfView.displayDirection = .vertical
        pdfView.usePageViewController(true, withViewOptions: [UIPageViewController.OptionsKey.interPageSpacing: 8])
        pdfView.backgroundColor = .clear
        pdfView.document = document
        return pdfView
    }
    
    func updateUIView(_ uiView: CustomPDFView, context: Context) {
        if uiView.document !== document {
            uiView.document = document
        }
    }
}

// Notification name for bridging Ask AI action to SwiftUI
extension Notification.Name {
    static let pdfViewDidAskAI = Notification.Name("pdfViewDidAskAI")
}


