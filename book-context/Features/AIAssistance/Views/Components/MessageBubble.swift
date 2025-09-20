import SwiftUI

struct MessageBubble: View {
    let message: ConversationMessage
    
    var body: some View {
        HStack {
            if message.isFromUser {
                Spacer()
            }
            VStack(alignment: message.isFromUser ? .trailing : .leading, spacing: 2) {
                Text(message.content)
                    .font(.body)
                    .foregroundColor(message.isFromUser ? Color.white : Color.primary)
                    .padding(12)
                    .background(
                        message.isFromUser ? Color.accentColor : Color(.systemGray5)
                    )
                    .cornerRadius(16)
                    .frame(maxWidth: 320, alignment: message.isFromUser ? .trailing : .leading)
                Text(message.timestamp, style: .time)
                    .font(.caption2)
                    .foregroundColor(.secondary)
                    .padding(message.isFromUser ? .trailing : .leading, 8)
            }
            if !message.isFromUser {
                Spacer()
            }
        }
        .padding(.horizontal, 4)
        .padding(.vertical, 2)
    }
}
