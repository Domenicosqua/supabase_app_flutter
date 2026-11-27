import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:supabase_proj/models/user_profile.dart';

class ProfileService {
  final SupabaseClient _client = Supabase.instance.client;

  // metodo per recuperare i dati del profilo utente
  // abbiamo bisogno di un future, il tutto avviene in maniera asincrona
  Future<UserProfile?> fetchUserProfile() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      return null;
    }
    // query al db
    final response = await _client
        .from('profiles')
        .select()
        .eq('id', userId)
        .single();

    return UserProfile.fromMap(response);
  }

  // metodo per la creazione del profilo utente
  Future<void> createUserProfile(UserProfile profile) async {
    await _client.from('profiles').insert(profile.toMap());
  }

  // metodo per la modifica del profilo utente
  Future<void> updateUserProfile(UserProfile profile) async {
    await _client.from('profiles').update(profile.toMap()).eq('id', profile.id);
  }

  // metodo per caricare l'immagine
  Future<String?> updateAvatart(String userId, File file) async {
    final ext = file.path.split('.').last.toLowerCase();
    final filePath =
        '$userId/avatar_${DateTime.now().millisecondsSinceEpoch}.$ext';

    await _client.storage
        .from('media')
        .upload(filePath, file, fileOptions: const FileOptions(upsert: true));

    return _client.storage.from('media').getPublicUrl(filePath);
  }
}
