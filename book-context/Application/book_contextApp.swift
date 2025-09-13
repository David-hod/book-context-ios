//
//  book_contextApp.swift
//  book-context
//
//  Created by David Hodeffi on 08/09/2025.
//

import SwiftUI
import OSLog

@main
struct book_contextApp: App {
    private static let logger = Logger(subsystem: "com.bookcontext.app", category: "App")
    private let coverRepository: CoverRepository = DefaultCoverRepository()
    var body: some Scene {
        WindowGroup {
            ContentView()
                .task {
                    coverRepository.preloadSamplePDFsIfNeeded()
                    Self.logger.info("App preload completed")
                }
        }
    }
}
