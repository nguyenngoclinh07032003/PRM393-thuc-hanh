/// Mock Authentication Service
/// Simulates backend authentication with delay
class MockAuthService {
  // Mock credentials
  static const String _validEmail = 'user@example.com';
  static const String _validPassword = 'password123';

  /// Simulate authentication with backend delay
  /// Returns mock token on success, null on failure
  Future<String?> login(String email, String password) async {
    // Simulate network delay (1-2 seconds)
    await Future.delayed(const Duration(seconds: 2));

    // Validate credentials
    if (email == _validEmail && password == _validPassword) {
      // Return mock JWT token
      return 'mock_token_${DateTime.now().millisecondsSinceEpoch}';
    }

    return null; // Authentication failed
  }

  /// Validate email format
  bool isValidEmail(String email) {
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    return emailRegex.hasMatch(email);
  }

  /// Get mock user info for demo
  Map<String, String> getMockCredentials() {
    return {
      'email': _validEmail,
      'password': _validPassword,
    };
  }
}
