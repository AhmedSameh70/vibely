
import 'package:get/get.dart';

import '../../domain/entities/user.dart';
import '../../domain/usecases/get_user_profile_usecase.dart';

class ProfileController extends GetxController {
  final GetUserProfileUseCase getUserProfileUseCase;

  ProfileController({
    required this.getUserProfileUseCase,
  });

  // Stores the current user's Firestore profile.
  final Rxn<User> userProfile = Rxn<User>();

  // Tracks the profile loading state.
  final RxBool isLoading = false.obs;

  // Stores any profile loading error.
  final RxnString errorMessage = RxnString();

  /// Loads a user's profile using their Firebase UID.
  Future<void> loadUserProfile(String uid) async {
    try {
      isLoading.value = true;
      errorMessage.value = null;

      final profile = await getUserProfileUseCase(uid);

      if (profile == null) {
        errorMessage.value = 'User profile not found.';
        return;
      }

      userProfile.value = profile;
    } catch (error) {
      errorMessage.value = error.toString();
    } finally {
      isLoading.value = false;
    }
  }
}
