import '../database/helpers/db_helper.dart';

class AuthService {
  // Register user
  static Future<void> register(
    String username,
    String password,
    String a1,
    String a2,
    String a3,
  ) async {
    await DBHelper.insertUser({
      'username': username,
      'password': password,
      'q1': a1,
      'q2': a2,
      'q3': a3,
    });
  }

  // Login
  // Login
  static Future<Map<String, dynamic>?> login(
    String username,
    String password,
  ) async {
    final user = await DBHelper.getUser(username);
    if (user != null && user['password'] == password) {
      return user; // return the whole user map
    }
    return null; // return null if login fails
  }

  // Check answers
  static Future<bool> checkAnswers(
    String username,
    String a1,
    String a2,
    String a3,
  ) async {
    final user = await DBHelper.getUser(username);
    if (user != null &&
        user['q1'] == a1 &&
        user['q2'] == a2 &&
        user['q3'] == a3) {
      return true;
    }
    return false;
  }

  // Reset password
  static Future<void> resetPassword(String username, String newPassword) async {
    await DBHelper.updatePassword(username, newPassword);
  }
}
