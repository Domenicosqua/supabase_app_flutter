import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:supabase_proj/core/auth_service.dart';

class AuthViewModel extends ChangeNotifier {
  final AuthService _authService = AuthService();

  bool isLoading = false;

  Session? session; // Session fa parte del pacchetto supabase, sto andando ad immagazzinare tutte le info sulla sessione corrente come il token ecc, se è null non c'è un utente loggato

  AuthViewModel() {
    session = _authService.currentSession; // vogliamo sapere se c'è una sessione attiva immagazzinata in supa
  }

  // metodo per il login
  Future<void> login(String email, String password) async {
    isLoading = true;
    notifyListeners();

    try {
      final response = await _authService.signIn(email, password);
      session = response.session;
    } catch (e) {
      print('$e');
    }

    isLoading = false;
    notifyListeners();
  }

  // metodo per registrarsi
  Future<void> register(String email, String password) async {
    isLoading = true;
    notifyListeners();

    try {
      final response = await _authService.signUp(email, password);
      session = response.session;
    } catch (e) {
      print('$e');
    }

    isLoading = false;
    notifyListeners();
  }

  // metodo per il signout
  Future<void> logout() async {
    await _authService.signOut();
    session = null;
    notifyListeners();
  }
}
