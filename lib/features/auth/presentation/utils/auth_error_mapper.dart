import 'package:firebase_auth/firebase_auth.dart';

String mapAuthError(Object error) {
  if (error is FirebaseAuthException) {
    switch (error.code) {
      case 'email-already-in-use':
        return 'This email is already in use. Try signing in or use a different email.';
      case 'invalid-email':
        return 'Enter a valid email address.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'The email or password is incorrect.';
      case 'weak-password':
        return 'Password is too weak. Use at least 6 characters.';
      case 'network-request-failed':
        return 'A network error occurred. Please try again.';
      case 'operation-not-allowed':
        return 'Email/password sign-in is not enabled in Firebase Authentication for this project.';
      case 'app-not-authorized':
        return 'This app is not authorized to use Firebase Authentication. Check your Firebase web app configuration.';
      case 'invalid-api-key':
        return 'The Firebase API key is invalid or does not match this project.';
      case 'too-many-requests':
        return 'Too many attempts were made. Please wait a moment and try again.';
      case 'web-storage-unsupported':
        return 'Your browser does not support the storage needed for Firebase Authentication.';
      case 'admin-restricted-operation':
        return 'This authentication method is restricted in the current Firebase project settings.';
    }

    if ((error.message ?? '').isNotEmpty) {
      return error.message!;
    }
  }

  final message = error.toString();

  if (message.contains('email-already-in-use')) {
    return 'This email is already in use. Try signing in or use a different email.';
  }
  if (message.contains('invalid-email')) {
    return 'Enter a valid email address.';
  }
  if (message.contains('user-not-found') ||
      message.contains('wrong-password') ||
      message.contains('invalid-credential')) {
    return 'The email or password is incorrect.';
  }
  if (message.contains('weak-password')) {
    return 'Password is too weak. Use at least 6 characters.';
  }
  if (message.contains('network-request-failed')) {
    return 'A network error occurred. Please try again.';
  }
  if (message.contains('operation-not-allowed')) {
    return 'Email/password sign-in is not enabled in Firebase Authentication for this project.';
  }
  if (message.contains('app-not-authorized')) {
    return 'This app is not authorized to use Firebase Authentication. Check your Firebase web app configuration.';
  }
  if (message.contains('invalid-api-key')) {
    return 'The Firebase API key is invalid or does not match this project.';
  }

  return 'Authentication failed. Check Firebase Authentication setup and project configuration.';
}
