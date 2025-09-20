import Foundation

final class MockConversationService: ConversationService, Sendable {
    func sendMessage(_ message: String) async throws -> ConversationMessage {
        try await Task.sleep(nanoseconds: 1_000_000_000) // 1 second delay
        let response = "AI: This is a mock response to: \(message)"
        return ConversationMessage.aiResponse(response)
    }
}
