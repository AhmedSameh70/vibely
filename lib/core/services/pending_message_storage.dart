
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PendingMessageStorage {
  static const String _keyPrefix = 'vibely_pending_messages_';

  String _key(String userId) => '$_keyPrefix$userId';

  Future<List<Map<String, dynamic>>> load(String userId) async {
    final preferences = await SharedPreferences.getInstance();
    final key = _key(userId);
    final jsonString = preferences.getString(key);

    debugPrint('[PendingStorage] LOAD key: $key');
    debugPrint(
      '[PendingStorage] Stored data exists: ${jsonString != null}',
    );

    if (jsonString == null || jsonString.isEmpty) {
      debugPrint('[PendingStorage] No saved messages found.');
      return [];
    }

    try {
      final decoded = jsonDecode(jsonString);

      if (decoded is! List) {
        debugPrint('[PendingStorage] Invalid stored data format.');
        return [];
      }

      final messages = decoded
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();

      debugPrint(
        '[PendingStorage] Loaded ${messages.length} messages.',
      );

      return messages;
    } catch (error) {
      debugPrint('[PendingStorage] LOAD ERROR: $error');
      return [];
    }
  }

  Future<void> save(
      String userId,
      List<Map<String, dynamic>> messages,
      ) async {
    final preferences = await SharedPreferences.getInstance();

    final success = await preferences.setString(
      _key(userId),
      jsonEncode(messages),
    );

    debugPrint(
      '[PendingStorage] SAVE success: $success, '
          'messages: ${messages.length}',
    );
  }

  Future<void> upsert(
      String userId,
      Map<String, dynamic> message,
      ) async {
    final messages = await load(userId);

    final index = messages.indexWhere(
          (item) => item['id'] == message['id'],
    );

    if (index == -1) {
      messages.add(message);
    } else {
      messages[index] = message;
    }

    await save(userId, messages);
  }

  Future<void> remove(String userId, String messageId) async {
    final messages = await load(userId);

    messages.removeWhere(
          (item) => item['id'] == messageId,
    );

    await save(userId, messages);
  }

  Future<void> clear(String userId) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(_key(userId));
  }
}
