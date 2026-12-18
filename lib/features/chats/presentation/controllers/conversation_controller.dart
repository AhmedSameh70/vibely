
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../../../profile/domain/usecases/get_public_user_by_id_usecase.dart';
import '../../../user_search/domain/entities/public_user.dart';
import '../../domain/entities/conversation.dart';
import '../../domain/usecases/get_or_create_conversation_usecase.dart';
import '../../domain/usecases/watch_user_conversations_usecase.dart';

class ConversationController extends GetxController {
  final GetOrCreateConversationUseCase getOrCreateConversationUseCase;
  final WatchUserConversationsUseCase watchUserConversationsUseCase;
  final GetPublicUserByIdUseCase getPublicUserByIdUseCase;

  ConversationController({
    required this.getOrCreateConversationUseCase,
    required this.watchUserConversationsUseCase,
    required this.getPublicUserByIdUseCase,
  });

  final RxBool isLoading = false.obs;
  final RxBool isWatchingConversations = false.obs;

  final Rxn<Conversation> currentConversation = Rxn<Conversation>();
  final RxList<Conversation> conversations = <Conversation>[].obs;

  // Stores the other participant's public profile for each conversation.
  final RxMap<String, PublicUser> otherUsers = <String, PublicUser>{}.obs;

  final RxnString errorMessage = RxnString();

  StreamSubscription<List<Conversation>>? _conversationsSubscription;

  // Prevents duplicate profile requests for the same user.
  final Set<String> _loadedUserIds = {};

  // Starts a conversation or retrieves an existing one.
  Future<Conversation?> startConversation({
    required String currentUserId,
    required String otherUserId,
  }) async {
    if (isLoading.value) return null;

    try {
      isLoading.value = true;
      errorMessage.value = null;

      final conversation = await getOrCreateConversationUseCase(
        currentUserId: currentUserId,
        otherUserId: otherUserId,
      );

      currentConversation.value = conversation;
      return conversation;
    } catch (error, stackTrace) {
      debugPrint('Start conversation error: $error');
      debugPrint('Stack trace: $stackTrace');

      errorMessage.value = 'Unable to start conversation. Please try again.';
      return null;
    } finally {
      isLoading.value = false;
    }
  }

  // Watches all conversations belonging to the current user.
  void watchConversations(String userId) {
    if (userId.isEmpty) return;

    _conversationsSubscription?.cancel();

    conversations.clear();
    otherUsers.clear();
    _loadedUserIds.clear();

    isWatchingConversations.value = true;
    errorMessage.value = null;

    _conversationsSubscription = watchUserConversationsUseCase(userId).listen(
          (updatedConversations) {
        conversations.assignAll(updatedConversations);
        isWatchingConversations.value = false;

        _loadOtherUsers(updatedConversations, userId);
      },
      onError: (error, stackTrace) {
        debugPrint('Watch conversations error: $error');
        debugPrint('Stack trace: $stackTrace');

        errorMessage.value = 'Unable to load conversations.';
        isWatchingConversations.value = false;
      },
    );
  }

  // Loads the public profile of the other participant in each conversation.


  // Loads the public profile of the other participant in each conversation.
  Future<void> _loadOtherUsers(
      List<Conversation> updatedConversations,
      String currentUserId,
      ) async {
    for (final conversation in updatedConversations) {
      final otherUserId = conversation.participantIds.firstWhereOrNull(
            (id) => id != currentUserId,
      );

      if (otherUserId == null || _loadedUserIds.contains(otherUserId)) {
        continue;
      }

      _loadedUserIds.add(otherUserId);

      try {
        final publicUser = await getPublicUserByIdUseCase(otherUserId);

        if (publicUser != null) {
          otherUsers[conversation.id] = publicUser;
        } else {
          _loadedUserIds.remove(otherUserId);
        }
      } catch (error, stackTrace) {
        debugPrint('Load public profile error: $error');
        debugPrint('Stack trace: $stackTrace');

        _loadedUserIds.remove(otherUserId);
      }
    }
  }



  @override
  void onClose() {
    _conversationsSubscription?.cancel();
    super.onClose();
  }
}
