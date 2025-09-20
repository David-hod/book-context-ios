import SwiftUI

struct ConversationView: View {
    let selectedText: String
    @StateObject private var viewModel: ConversationViewModel
    @Environment(\.dismiss) private var dismiss
    @FocusState private var isTextFieldFocused: Bool
    
    init(selectedText: String) {
        self.selectedText = selectedText
        _viewModel = StateObject(wrappedValue: ConversationViewModel(selectedText: selectedText))
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                // Selected text display - following liquid glass principles
                VStack(alignment: .leading, spacing: 8) {
                    Text("Selected Text")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    
                    Text(selectedText.isEmpty ? "No text selected" : selectedText)
                        .font(.body)
                        .padding()
                        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
                        .accessibilityIdentifier("ConversationView.SelectedText")
                }
                .padding(.horizontal)
                
                // Conversation area
                ScrollView {
                    LazyVStack(spacing: 12) {
                        if let conversation = viewModel.conversation {
                            ForEach(conversation.messages) { message in
                                MessageBubble(message: message)
                            }
                        }
                    }
                    .padding(.horizontal)
                }
                
                Spacer(minLength: 0)
                
                // Input area with liquid glass background
                VStack(spacing: 0) {
                    Divider()
                    
                    HStack(spacing: 12) {
                        TextField("Ask about this text...", text: $viewModel.inputText, axis: .vertical)
                            .textFieldStyle(.plain)
                            .focused($isTextFieldFocused)
                            .lineLimit(1...4)
                        
                        Button {
                            Task {
                                await viewModel.sendMessage()
                            }
                        } label: {
                            Image(systemName: "arrow.up.circle.fill")
                                .font(.title2)
                                .foregroundStyle(.white)
                                .background(Color.accentColor, in: Circle())
                        }
                        .disabled(viewModel.inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    }
                    .padding()
                    .background(.regularMaterial)
                }
            }
            .navigationTitle("Ask AI")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
        // Remove custom backgrounds to allow liquid glass effect
        .onAppear {
            isTextFieldFocused = true
        }
    }
}