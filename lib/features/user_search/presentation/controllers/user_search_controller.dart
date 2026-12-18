
import 'package:get/get.dart';

import '../../domain/entities/public_user.dart';
import '../../domain/usecases/search_user_by_username_usecase.dart';

class UserSearchController extends GetxController {
  final SearchUserByUsernameUseCase searchUserByUsernameUseCase;

  UserSearchController({
    required this.searchUserByUsernameUseCase,
  });

  // Search screen state.
  final RxBool isLoading = false.obs;
  final RxBool hasSearched = false.obs;
  final Rxn<PublicUser> searchResult = Rxn<PublicUser>();
  final RxnString errorMessage = RxnString();

  Future<void> searchUser(String username) async {
    final normalizedUsername = username.trim().toLowerCase();

    // Validate the search input.
    if (normalizedUsername.isEmpty) {
      searchResult.value = null;
      errorMessage.value = 'Please enter a username.';
      hasSearched.value = false;
      return;
    }

    try {
      isLoading.value = true;
      hasSearched.value = true;
      searchResult.value = null;
      errorMessage.value = null;

      // Execute the search through the domain use case.
      final user = await searchUserByUsernameUseCase(
        normalizedUsername,
      );

      if (user == null) {
        errorMessage.value = 'No user found with this username.';
        return;
      }

      searchResult.value = user;
    } catch (error) {
      errorMessage.value = 'Something went wrong. Please try again.';
    } finally {
      isLoading.value = false;
    }
  }

  // Reset the search state.
  void clearSearch() {
    searchResult.value = null;
    errorMessage.value = null;
    hasSearched.value = false;
  }
}
