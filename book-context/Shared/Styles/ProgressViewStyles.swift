//
//  ProgressViewStyles.swift
//  book-context
//
//  Created by David Hodeffi on 08/09/2025.
//

import SwiftUI

// MARK: - ENHANCED GLASS PROGRESS STYLE
struct EnhancedGlassProgressStyle: ProgressViewStyle {
    func makeBody(configuration: Configuration) -> some View {
        let progress = configuration.fractionCompleted ?? 0.0
        
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                // Background track
                RoundedRectangle(cornerRadius: 6)
                    .fill(.ultraThinMaterial)
                    .frame(height: 6)
                    .overlay(
                        RoundedRectangle(cornerRadius: 6)
                            .stroke(.white.opacity(0.1), lineWidth: 0.5) 
                            
                    )
                
                // Progress fill
                RoundedRectangle(cornerRadius: 6)
                    .fill(
                        LinearGradient(
                            colors: [
                                .white.opacity(0.9),
                                .white.opacity(0.7)
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: geometry.size.width * CGFloat(progress), height: 6)
                    .overlay(
                        RoundedRectangle(cornerRadius: 6)
                            .fill(.white.opacity(0.2))
                    )
                    .animation(.spring(response: 1.0, dampingFraction: 0.8), value: progress)
            }
        }
        .frame(height: 6)
    }
}
