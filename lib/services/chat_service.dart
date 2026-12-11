import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/constants/app_constants.dart';
import '../core/network/api_client.dart';
import '../models/chat_model.dart';

final chatServiceProvider = Provider<ChatService>((ref) => ChatService(ref.read(dioProvider)));

class ChatService {
  final Dio _dio;
  ChatService(this._dio);

  Future<ChatMessage> sendMessage({
    required String conversationId, required String message,
    String? plantId, String language = 'en',
  }) async {
    try {
      final r = await _dio.post(AppConstants.chatMessage, data: {
        'conversation_id': conversationId, 'message': message,
        if (plantId != null) 'plant_id': plantId, 'language': language,
      });
      return ChatMessage.fromJson(r.data as Map<String, dynamic>);
    } on DioException catch (e) { throw dioErrorToFailure(e); }
  }

  Future<ChatMessage> sendImageMessage({
    required String conversationId, required File imageFile,
    String? question, String language = 'en',
  }) async {
    try {
      final ext = imageFile.path.split('.').last.toLowerCase();
      final formData = FormData.fromMap({
        'image': await MultipartFile.fromFile(imageFile.path, filename: 'chat_image.$ext'),
        'conversation_id': conversationId,
        if (question != null) 'question': question,
        'language': language,
      });
      final r = await _dio.post(AppConstants.chatImageMessage, data: formData);
      return ChatMessage.fromJson(r.data as Map<String, dynamic>);
    } on DioException catch (e) { throw dioErrorToFailure(e); }
  }

  Future<List<Conversation>> getHistory() async {
    try {
      final r = await _dio.get(AppConstants.chatHistory);
      return (r.data as List<dynamic>)
          .map((e) => Conversation.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) { throw dioErrorToFailure(e); }
  }

  Future<void> deleteConversation(String conversationId) async {
    try {
      await _dio.delete('${AppConstants.chatHistory}/$conversationId');
    } on DioException catch (e) { throw dioErrorToFailure(e); }
  }
}
