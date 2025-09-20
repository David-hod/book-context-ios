import Foundation

struct Conversation: Identifiable {
    let id = UUID()
    let selectedText: String
    var messages: [ConversationMessage]
    let createdAt: Date
    var lastUpdated: Date
    
    init(selectedText: String) {
        self.selectedText = selectedText
        self.messages = [] // Start with empty messages - selected text shown in UI header
        self.createdAt = Date()
        self.lastUpdated = self.createdAt
    }
}
