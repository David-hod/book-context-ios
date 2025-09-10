//
//  ContentView.swift
//  book-context
//
//  Created by David Hodeffi on 08/09/2025.
//

import SwiftUI

// MARK: - MAIN VIEW
struct ContentView: View {
    @StateObject private var libraryViewModel = LibraryViewModel()
    
    var body: some View {
        LibraryView(viewModel: libraryViewModel)
            .onAppear {
                libraryViewModel.initializeSelection()
            }
    }
}

#Preview {
    ContentView()
}