import Foundation

struct ConversationMessage: Identifiable, Sendable {
    let id = UUID()
    let content: String
    let isFromUser: Bool
    let timestamp: Date
    
    static func userMessage(_ content: String) -> ConversationMessage {
        ConversationMessage(content: content, isFromUser: true, timestamp: Date())
    }
    
    static func aiResponse(_ content: String) -> ConversationMessage {
        ConversationMessage(content: content, isFromUser: false, timestamp: Date())
    }
}
