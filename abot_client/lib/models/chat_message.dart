/// Pengirim pesan dalam percakapan chatbot.
enum MessageSender { user, bot, error }

/// Model satu gelembung pesan di tampilan chat.
class ChatMessage {
  final String id;
  final String text;
  final MessageSender sender;
  final DateTime createdAt;
  final String? serverTimestamp;
  final String? failedInput;

  const ChatMessage({
    required this.id,
    required this.text,
    required this.sender,
    required this.createdAt,
    this.serverTimestamp,
    this.failedInput,
  });

  bool get isUser => sender == MessageSender.user;
  bool get isBot => sender == MessageSender.bot;
  bool get isError => sender == MessageSender.error;
}
