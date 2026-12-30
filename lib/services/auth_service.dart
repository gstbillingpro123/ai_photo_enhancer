import 'package:google_sign_in/google_sign_in.dart';
import '../config/app_constants.dart';
import '../models/user_model.dart';
import 'local_storage_service.dart';

class AuthResult {
  final bool success;
  final String message;
  final UserModel? user;

  const AuthResult({
    required this.success,
    required this.message,
    this.user,
  });
}

class AuthService {
  static final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: ['email', 'profile'],
    serverClientId: AppConstants.googleWebClientId.startsWith('YOUR_')
        ? null
        : AppConstants.googleWebClientId,
  );

  // 1-Click Native Google Sign-In
  static Future<AuthResult> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? account = await _googleSignIn.signIn();
      if (account == null) {
        return const AuthResult(
          success: false,
          message: 'Google Sign-In cancelled by user.',
        );
      }

      final user = UserModel(
        name: account.displayName ?? 'Google Creator',
        emailOrPhone: account.email,
        isGoogleUser: true,
      );

      await LocalStorageService.saveRegisteredUser(user);
      await LocalStorageService.setUserName(user.name);
      await LocalStorageService.setUserEmail(user.emailOrPhone);
      await LocalStorageService.setLoggedIn(true);

      return AuthResult(
        success: true,
        message: 'Welcome ${user.name}!',
        user: user,
      );
    } catch (e) {
      return const AuthResult(
        success: false,
        message: 'Google Sign-In requires Google Cloud SHA-1 setup. Try Email/Phone login or check configuration.',
      );
    }
  }

  // Manual Account Registration
  static Future<AuthResult> registerManual({
    required String name,
    required String emailOrPhone,
    required String password,
  }) async {
    final cleanName = name.trim();
    final cleanContact = emailOrPhone.trim();
    final cleanPass = password.trim();

    if (cleanName.isEmpty || cleanContact.isEmpty || cleanPass.length < 4) {
      return const AuthResult(
        success: false,
        message: 'Please enter name, valid email/phone, and password (min 4 chars).',
      );
    }

    final existingUsers = LocalStorageService.getRegisteredUsers();
    final exists = existingUsers.any(
      (u) => u.emailOrPhone.toLowerCase() == cleanContact.toLowerCase(),
    );

    if (exists) {
      return const AuthResult(
        success: false,
        message: 'Account already exists with this email or mobile number. Please Login.',
      );
    }

    final newUser = UserModel(
      name: cleanName,
      emailOrPhone: cleanContact,
      password: cleanPass,
      isGoogleUser: false,
    );

    await LocalStorageService.saveRegisteredUser(newUser);
    await LocalStorageService.setUserName(newUser.name);
    await LocalStorageService.setUserEmail(newUser.emailOrPhone);
    await LocalStorageService.setLoggedIn(true);

    return AuthResult(
      success: true,
      message: 'Account created successfully!',
      user: newUser,
    );
  }

  // Manual Account Login
  static Future<AuthResult> loginManual({
    required String emailOrPhone,
    required String password,
  }) async {
    final cleanContact = emailOrPhone.trim();
    final cleanPass = password.trim();

    if (cleanContact.isEmpty || cleanPass.isEmpty) {
      return const AuthResult(
        success: false,
        message: 'Please enter email/phone and password.',
      );
    }

    final users = LocalStorageService.getRegisteredUsers();
    for (final user in users) {
      if (user.emailOrPhone.toLowerCase() == cleanContact.toLowerCase()) {
        if (user.password == cleanPass) {
          await LocalStorageService.setUserName(user.name);
          await LocalStorageService.setUserEmail(user.emailOrPhone);
          await LocalStorageService.setLoggedIn(true);
          return AuthResult(
            success: true,
            message: 'Login successful!',
            user: user,
          );
        } else {
          return const AuthResult(
            success: false,
            message: 'Incorrect password. Please try again.',
          );
        }
      }
    }

    return const AuthResult(
      success: false,
      message: 'No account found. Please create a new account first.',
    );
  }

  static Future<void> logout() async {
    try {
      await _googleSignIn.signOut();
    } catch (_) {}
    await LocalStorageService.setLoggedIn(false);
  }
}
