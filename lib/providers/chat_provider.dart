import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../models/chat_model.dart';
import '../services/chat_service.dart';
import '../core/errors/failures.dart';

class ChatState {
  final String conversationId;
  final List<ChatMessage> messages;
  final bool isLoading;
  final String? errorMessage;
  final String? plantId;
  const ChatState({required this.conversationId, this.messages = const [],
      this.isLoading = false, this.errorMessage, this.plantId});
  ChatState copyWith({List<ChatMessage>? messages, bool? isLoading,
      String? errorMessage, String? plantId}) =>
      ChatState(conversationId: conversationId,
          messages: messages ?? this.messages,
          isLoading: isLoading ?? this.isLoading,
          errorMessage: errorMessage, plantId: plantId ?? this.plantId);
}

class ChatNotifier extends StateNotifier<ChatState> {
  final ChatService _service;
  final String _language;
  ChatNotifier(this._service, {String? plantId, String language = 'en'})
      : _language = language,
        super(ChatState(conversationId: const Uuid().v4(), plantId: plantId));

  Future<void> sendText(String text) async {
    final userMsg = ChatMessage(id: const Uuid().v4(),
        conversationId: state.conversationId, role: MessageRole.user,
        type: MessageType.text, text: text, createdAt: DateTime.now());
    state = state.copyWith(messages: [...state.messages, userMsg], isLoading: true);
    try {
      final reply = await _service.sendMessage(conversationId: state.conversationId,
          message: text, plantId: state.plantId, language: _language);
      state = state.copyWith(messages: [...state.messages, reply], isLoading: false);
    } on Failure catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.message);
    }
  }

  Future<void> sendImage(File imageFile, {String? question}) async {
    final userMsg = ChatMessage(id: const Uuid().v4(),
        conversationId: state.conversationId, role: MessageRole.user,
        type: question != null ? MessageType.mixed : MessageType.image,
        text: question, createdAt: DateTime.now());
    state = state.copyWith(messages: [...state.messages, userMsg], isLoading: true);
    try {
      final reply = await _service.sendImageMessage(conversationId: state.conversationId,
          imageFile: imageFile, question: question, language: _language);
      state = state.copyWith(messages: [...state.messages, reply], isLoading: false);
    } on Failure catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.message);
    }
  }

  void clearError() => state = state.copyWith(errorMessage: null);
}

final chatProvider =
    StateNotifierProvider.family<ChatNotifier, ChatState,
        ({String? plantId, String language})>(
  (ref, params) => ChatNotifier(ref.read(chatServiceProvider),
      plantId: params.plantId, language: params.language));

final chatHistoryProvider = FutureProvider<List<Conversation>>(
    (ref) => ref.read(chatServiceProvider).getHistory());

final selectedLanguageProvider = StateProvider<String>((ref) => 'en');
