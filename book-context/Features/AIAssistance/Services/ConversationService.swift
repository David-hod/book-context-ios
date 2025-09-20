import Foundation

protocol ConversationService: Sendable {
    func sendMessage(_ message: String) async throws -> ConversationMessage
}
