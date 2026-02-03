import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';

import '../models/user.dart';
import 'firebase_auth_service.dart';
import 'i_auth_service.dart';

/// Provider for the User Hive box
/// Must be overridden in ProviderScope with the actual box
final userBoxProvider = Provider<Box<User>>((ref) {
  throw UnimplementedError(
    'userBoxProvider must be overridden in ProviderScope',
  );
});

/// Provider for the auth service implementation
final authServiceProvider = Provider<IAuthService>((ref) {
  final userBox = ref.watch(userBoxProvider);
  return FirebaseAuthService(userBox: userBox);
});

/// Stream provider for auth state changes
/// 
/// Emits the current user when auth state changes (sign in/out).
/// Used for reactive UI updates.
/// 
/// Requirements: 1.3
final authStateProvider = StreamProvider<User?>((ref) {
  final authService = ref.watch(authServiceProvider);
  return authService.authStateChanges;
});

/// Provider for the current authenticated user
/// 
/// Returns null if no user is authenticated.
final currentUserProvider = Provider<User?>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.when(
    data: (user) => user,
    loading: () => null,
    error: (_, __) => null,
  );
});

/// Provider to check if user is authenticated
final isAuthenticatedProvider = Provider<bool>((ref) {
  final user = ref.watch(currentUserProvider);
  return user != null;
});

/// Provider to check if user is an admin
final isAdminProvider = Provider<bool>((ref) {
  final user = ref.watch(currentUserProvider);
  return user?.role == UserRole.admin;
});

/// Provider for auth loading state
final authLoadingProvider = Provider<bool>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.isLoading;
});
