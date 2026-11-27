import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:supabase_proj/core/profile_service.dart';
import 'package:supabase_proj/models/user_profile.dart';

class ProfileViewModel extends ChangeNotifier {
  final ProfileService _profileService = ProfileService();
  final SupabaseClient _client = Supabase.instance.client;

  // andiamo a prendere il profilo dell'utente, che potrebbe anche essere null (non loggato)
  UserProfile? profile;
  bool isLoading = false;

  Future<void> loadUserProfile() async {
    isLoading = true;
    notifyListeners();
    try {
      profile = await _profileService.fetchUserProfile();
    } catch (e) {
      print('errore carico profilo $e');
    }
    isLoading = false;
    notifyListeners();
  }

  Future<void> createUserProfile(
    String username,
    DateTime birthdate,
    File? avatarFile,
  ) async {
    final id = _client.auth.currentUser?.id;

    if (id == null) return;

    String? avatarUrl;

    if (avatarFile != null) {
      avatarUrl = await _profileService.updateAvatart(id, avatarFile);
    }

    final newProfile = UserProfile(
      id: id,
      username: username,
      birthdate: birthdate,
      avatarUrl: avatarUrl,
    );
    try {
      await _profileService.createUserProfile(newProfile);
      profile = newProfile;
    } catch (e) {
      print('errore creazone profilo $e');
    }

    notifyListeners();
  }

  Future<void> updateUserProfile(
    UserProfile updateUserProfile,
    File? avatarFile,
  ) async {
    try {
      String? avatarUrl = updateUserProfile.avatarUrl;
      if (avatarFile != null) {
        avatarUrl = await _profileService.updateAvatart(
          updateUserProfile.id,
          avatarFile,
        );
      }
      final updatedWithAvatar = UserProfile(
        id: updateUserProfile.id,
        username: updateUserProfile.username,
        birthdate: updateUserProfile.birthdate,
        avatarUrl: avatarUrl,
      );

      await _profileService.updateUserProfile(updatedWithAvatar);
      profile = profile = updatedWithAvatar;
    } catch (e) {
      print('errore aggiornamento profilo $e');
    }

    notifyListeners();
  }
}
