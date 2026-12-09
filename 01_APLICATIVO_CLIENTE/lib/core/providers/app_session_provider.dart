import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppSessionState {
  const AppSessionState({
    this.userEmail,
    this.isGuest = true,
    this.unreadNotifications = 2,
  });

  final String? userEmail;
  final bool isGuest;
  final int unreadNotifications;

  bool get isLoggedIn => !isGuest && userEmail != null && userEmail!.isNotEmpty;

  AppSessionState copyWith({
    String? userEmail,
    bool? isGuest,
    int? unreadNotifications,
  }) {
    return AppSessionState(
      userEmail: userEmail ?? this.userEmail,
      isGuest: isGuest ?? this.isGuest,
      unreadNotifications: unreadNotifications ?? this.unreadNotifications,
    );
  }
}

class AppSessionNotifier extends Notifier<AppSessionState> {
  static const _prefsEmailKey = 'rbs_user_email';

  @override
  AppSessionState build() {
    unawaited(_restore());
    return const AppSessionState();
  }

  Future<void> _restore() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final email = prefs.getString(_prefsEmailKey);
      if (email != null && email.isNotEmpty) {
        state = state.copyWith(userEmail: email, isGuest: false);
      }
    } catch (_) {}
  }

  Future<void> signIn(String email) async {
    state = state.copyWith(userEmail: email.trim(), isGuest: false);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefsEmailKey, email.trim());
    } catch (_) {}
  }

  Future<void> continueAsGuest() async {
    state = const AppSessionState(isGuest: true);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_prefsEmailKey);
    } catch (_) {}
  }

  void markAllNotificationsRead() {
    state = state.copyWith(unreadNotifications: 0);
  }
}

final appSessionProvider =
    NotifierProvider<AppSessionNotifier, AppSessionState>(
  AppSessionNotifier.new,
);
