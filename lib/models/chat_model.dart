enum MessageRole { user, assistant }
enum MessageType { text, image, mixed }

class ChatMessage {
  final String id;
  final String conversationId;
  final MessageRole role;
  final MessageType type;
  final String? text;
  final String? imageUrl;
  final List<String> sources;
  final bool isUncertain;
  final DateTime? createdAt;

  const ChatMessage({
    required this.id,
    required this.conversationId,
    required this.role,
    this.type = MessageType.text,
    this.text,
    this.imageUrl,
    this.sources = const [],
    this.isUncertain = false,
    this.createdAt,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) => ChatMessage(
        id: json['id'] as String,
        conversationId: json['conversation_id'] as String,
        role: json['role'] == 'user' ? MessageRole.user : MessageRole.assistant,
        type: switch (json['type'] as String?) {
          'image' => MessageType.image,
          'mixed' => MessageType.mixed,
          _ => MessageType.text,
        },
        text: json['text'] as String?,
        imageUrl: json['image_url'] as String?,
        sources: (json['sources'] as List<dynamic>? ?? []).map((e) => e.toString()).toList(),
        isUncertain: (json['is_uncertain'] as bool?) ?? false,
        createdAt: json['created_at'] != null
            ? DateTime.tryParse(json['created_at'] as String)
            : null,
      );
}

class Conversation {
  final String id;
  final String? plantId;
  final String? title;
  final List<ChatMessage> messages;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const Conversation({
    required this.id,
    this.plantId, this.title,
    this.messages = const [],
    this.createdAt, this.updatedAt,
  });

  factory Conversation.fromJson(Map<String, dynamic> json) => Conversation(
        id: json['id'] as String,
        plantId: json['plant_id'] as String?,
        title: json['title'] as String?,
        messages: (json['messages'] as List<dynamic>? ?? [])
            .map((e) => ChatMessage.fromJson(e as Map<String, dynamic>))
            .toList(),
        createdAt: json['created_at'] != null
            ? DateTime.tryParse(json['created_at'] as String)
            : null,
        updatedAt: json['updated_at'] != null
            ? DateTime.tryParse(json['updated_at'] as String)
            : null,
      );
}
