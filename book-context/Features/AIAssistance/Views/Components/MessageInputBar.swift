import SwiftUI

struct MessageInputBar: View {
    @ObservedObject var viewModel: ConversationViewModel
    @FocusState private var isTextFieldFocused: Bool
    
    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 8) {
                TextField("Ask about this text...", text: $viewModel.inputText,axis: .vertical)
                    .textFieldStyle(.roundedBorder)
                    .disabled(viewModel.isLoading)
                    .focused($isTextFieldFocused)
                    .onSubmit {
                        if !viewModel.inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                            Task { await viewModel.sendMessage() }
                        }
                    }
                    .accessibilityLabel("Message input")
                
                Button(action: {
                    Task { await viewModel.sendMessage() }
                }) {
                    Image(systemName: "paperplane.fill")
                        .rotationEffect(.degrees(45))
                }
                .buttonStyle(FeaturedGlassButtonStyle())
                .disabled(viewModel.inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || viewModel.isLoading)
                .accessibilityLabel("Send message")
            }
            .padding(.horizontal)
            .padding(.vertical, 8)
        }
        .background(Color(UIColor.systemBackground))
    }
}

