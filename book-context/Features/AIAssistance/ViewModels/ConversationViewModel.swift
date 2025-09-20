import Foundation
import SwiftUI

@MainActor
class ConversationViewModel: ObservableObject {
    @Published var conversation: Conversation?
    @Published var inputText: String = ""
    @Published var isLoading: Bool = false
    
    private let conversationService: ConversationService
    
    init(selectedText: String, conversationService: ConversationService = MockConversationService()) {
        self.conversationService = conversationService
        self.conversation = Conversation(selectedText: selectedText)
    }
    
    func sendMessage() async {
        guard conversation != nil, !inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        let userMsg = ConversationMessage.userMessage(inputText)
        self.isLoading = true
        self.inputText = ""
        self.conversation?.messages.append(userMsg)
        self.conversation?.lastUpdated = Date()
        do {
            let aiMsg = try await conversationService.sendMessage(userMsg.content)
            self.conversation?.messages.append(aiMsg)
            self.conversation?.lastUpdated = Date()
        } catch {
            let errorMsg = ConversationMessage.aiResponse("Sorry, something went wrong.")
            self.conversation?.messages.append(errorMsg)
        }
        self.isLoading = false
    }
}
