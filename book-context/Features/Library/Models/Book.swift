//
//  Book.swift
//  book-context
//
//  Created by David Hodeffi on 08/09/2025.
//

import SwiftUI
import Foundation

struct Book: Identifiable, Hashable {
    let id = UUID()
    let title: String
    let author: String
    let genre: String
    let progress: Double // 0.0 to 1.0
    let isRecent: Bool
    let pageCount: Int
    let currentPage: Int
    let pdfFileName: String? // Optional PDF file name in Documents directory
}
