import 'package:flutter/material.dart';

// ─────────────────────────────────────────────
// ENTRY POINT
// ─────────────────────────────────────────────
void main() {
  runApp(const SignupApp());
}

// ─────────────────────────────────────────────
// ROOT APP
// ─────────────────────────────────────────────
class SignupApp extends StatelessWidget {
  const SignupApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lab 7 – Signup Form',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.grey.shade50,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.indigo, width: 2),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.red),
          ),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
      home: const SignupScreen(),
    );
  }
}

// ─────────────────────────────────────────────
// SIGNUP SCREEN – StatefulWidget
// ─────────────────────────────────────────────
class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  // STEP 2 – GlobalKey để điều khiển FormState
  final _formKey = GlobalKey<FormState>();

  // Controllers để đọc giá trị field
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  // STEP 5 – FocusNode cho từng field
  final _nameFocus = FocusNode();
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();
  final _confirmFocus = FocusNode();

  // Optional Enhancement – hiện/ẩn mật khẩu
  bool _obscurePassword = true;
  bool _obscureConfirm = true;

  // Optional Enhancement – checkbox Terms & Conditions
  bool _acceptTerms = false;

  // STEP 6 – Async email check state
  bool _isCheckingEmail = false;

  // Password strength state (tính toán theo thời gian thực)
  String _passwordStrength = '';
  Color _strengthColor = Colors.transparent;

  @override
  void dispose() {
    // Giải phóng tài nguyên khi widget bị dispose
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    _nameFocus.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    _confirmFocus.dispose();
    super.dispose();
  }

  // ─────────────────────────────────────────────
  // STEP 4 – VALIDATORS (tách thành hàm riêng)
  // ─────────────────────────────────────────────

  /// Validate Full Name: bắt buộc nhập
  String? _validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Full name is required';
    }
    if (value.trim().length < 2) {
      return 'Name must be at least 2 characters';
    }
    return null;
  }

  /// Validate Email: bắt buộc + định dạng hợp lệ
  String? _validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email is required';
    }
    // Kiểm tra có chứa @ và . tối thiểu
    final emailRegex = RegExp(r'^[\w\.-]+@[\w\.-]+\.\w{2,}$');
    if (!emailRegex.hasMatch(value.trim())) {
      return 'Enter a valid email address';
    }
    return null;
  }

  /// Validate Password: tối thiểu 8 ký tự + ít nhất 1 chữ số
  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    if (value.length < 8) {
      return 'Password must be at least 8 characters';
    }
    if (!RegExp(r'[0-9]').hasMatch(value)) {
      return 'Password must contain at least 1 digit';
    }
    return null;
  }

  /// Validate Confirm Password: phải trùng với password
  String? _validateConfirm(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password';
    }
    if (value != _passwordController.text) {
      return 'Passwords do not match';
    }
    return null;
  }

  // ─────────────────────────────────────────────
  // Optional – Password Strength Calculator
  // ─────────────────────────────────────────────
  void _updatePasswordStrength(String value) {
    String strength;
    Color color;

    if (value.isEmpty) {
      strength = '';
      color = Colors.transparent;
    } else if (value.length < 6) {
      strength = 'Weak';
      color = Colors.red;
    } else if (value.length < 8 || !RegExp(r'[0-9]').hasMatch(value)) {
      strength = 'Medium';
      color = Colors.orange;
    } else if (value.length >= 8 &&
        RegExp(r'[0-9]').hasMatch(value) &&
        RegExp(r'[A-Z]').hasMatch(value) &&
        RegExp(r'[^a-zA-Z0-9]').hasMatch(value)) {
      strength = 'Strong';
      color = Colors.green;
    } else {
      strength = 'Medium';
      color = Colors.orange;
    }

    setState(() {
      _passwordStrength = strength;
      _strengthColor = color;
    });
  }

  // ─────────────────────────────────────────────
  // STEP 6 – SUBMIT với async email check
  // ─────────────────────────────────────────────
  Future<void> _submit() async {
    // 1. Chạy validate toàn bộ form trước
    final isValid = _formKey.currentState!.validate();
    if (!isValid) return;

    // 2. Kiểm tra Terms & Conditions
    if (!_acceptTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please accept the Terms & Conditions'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    // 3. Async email check (simulate API call)
    setState(() => _isCheckingEmail = true);

    // Giả lập gọi API sau 2 giây
    await Future.delayed(const Duration(seconds: 2));

    // Giả lập logic: email bắt đầu bằng "taken" → đã tồn tại
    final email = _emailController.text.trim();
    if (email.toLowerCase().startsWith('taken')) {
      setState(() => _isCheckingEmail = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('This email is already taken. Please use another.'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    setState(() => _isCheckingEmail = false);

    // 4. Save form data
    _formKey.currentState!.save();

    // 5. Hiển thị thông báo thành công
    if (mounted) {
      _showSuccessDialog();
    }
  }

  /// Dialog thành công sau khi đăng ký
  void _showSuccessDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.check_circle, color: Colors.green, size: 48),
        title: const Text('Registration Successful'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Welcome, ${_nameController.text.trim()}!'),
            const SizedBox(height: 8),
            Text(
              'Account created for ${_emailController.text.trim()}',
              style: const TextStyle(color: Colors.grey, fontSize: 13),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              // Reset form sau khi đăng ký thành công
              _formKey.currentState!.reset();
              _nameController.clear();
              _emailController.clear();
              _passwordController.clear();
              _confirmController.clear();
              setState(() {
                _acceptTerms = false;
                _passwordStrength = '';
              });
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────
  // BUILD
  // ─────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      // STEP 5 – Tap ngoài form để dismiss keyboard
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: const Text('Create Account'),
          centerTitle: true,
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          elevation: 0,
        ),
        body: SafeArea(
          // STEP 5 – Wrap trong ListView tránh overflow khi keyboard mở
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            children: [
              // Header
              _buildHeader(),
              const SizedBox(height: 28),

              // Form với autovalidateMode.onUserInteraction
              Form(
                key: _formKey,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // ── LAB 7.1: Full Name ──
                    _buildLabel('Full Name'),
                    const SizedBox(height: 6),
                    _buildNameField(),
                    const SizedBox(height: 16),

                    // ── LAB 7.1: Email ──
                    _buildLabel('Email Address'),
                    const SizedBox(height: 6),
                    _buildEmailField(),
                    const SizedBox(height: 16),

                    // ── LAB 7.2: Password ──
                    _buildLabel('Password'),
                    const SizedBox(height: 6),
                    _buildPasswordField(),
                    // Password strength indicator
                    if (_passwordStrength.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      _buildStrengthIndicator(),
                    ],
                    const SizedBox(height: 16),

                    // ── LAB 7.2: Confirm Password ──
                    _buildLabel('Confirm Password'),
                    const SizedBox(height: 6),
                    _buildConfirmField(),
                    const SizedBox(height: 20),

                    // ── Optional: Terms & Conditions ──
                    _buildTermsCheckbox(),
                    const SizedBox(height: 24),

                    // ── Submit Button ──
                    _buildSubmitButton(),

                    const SizedBox(height: 16),

                    // Hint về async check
                    Center(
                      child: Text(
                        'Tip: Use "taken@example.com" to test async check',
                        style: TextStyle(
                            fontSize: 11, color: Colors.grey.shade400),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────
  // UI HELPER WIDGETS
  // ─────────────────────────────────────────────

  Widget _buildHeader() {
    return Column(
      children: [
        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            color: Colors.indigo.shade50,
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.person_add,
              size: 36, color: Colors.indigo),
        ),
        const SizedBox(height: 16),
        const Text(
          'Sign Up',
          style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 6),
        Text(
          'Create your account to get started',
          style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
        ),
      ],
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
          fontSize: 13, fontWeight: FontWeight.w600, color: Colors.black87),
    );
  }

  /// Full Name field
  Widget _buildNameField() {
    return TextFormField(
      controller: _nameController,
      focusNode: _nameFocus,
      validator: _validateName,
      textCapitalization: TextCapitalization.words,
      // STEP 5 – TextInputAction.next để chuyển focus sang field tiếp theo
      textInputAction: TextInputAction.next,
      onFieldSubmitted: (_) =>
          FocusScope.of(context).requestFocus(_emailFocus),
      decoration: const InputDecoration(
        hintText: 'Enter your full name',
        prefixIcon: Icon(Icons.person_outline),
      ),
    );
  }

  /// Email field
  Widget _buildEmailField() {
    return TextFormField(
      controller: _emailController,
      focusNode: _emailFocus,
      validator: _validateEmail,
      keyboardType: TextInputType.emailAddress,
      textInputAction: TextInputAction.next,
      onFieldSubmitted: (_) =>
          FocusScope.of(context).requestFocus(_passwordFocus),
      decoration: const InputDecoration(
        hintText: 'Enter your email address',
        prefixIcon: Icon(Icons.email_outlined),
      ),
    );
  }

  /// Password field với show/hide toggle
  Widget _buildPasswordField() {
    return TextFormField(
      controller: _passwordController,
      focusNode: _passwordFocus,
      validator: _validatePassword,
      obscureText: _obscurePassword,
      textInputAction: TextInputAction.next,
      onChanged: _updatePasswordStrength, // Cập nhật strength theo thời gian thực
      onFieldSubmitted: (_) =>
          FocusScope.of(context).requestFocus(_confirmFocus),
      decoration: InputDecoration(
        hintText: 'Minimum 8 characters, 1 digit',
        prefixIcon: const Icon(Icons.lock_outline),
        // Optional – Show/Hide password button
        suffixIcon: IconButton(
          icon: Icon(
              _obscurePassword ? Icons.visibility_off : Icons.visibility),
          onPressed: () =>
              setState(() => _obscurePassword = !_obscurePassword),
        ),
      ),
    );
  }

  /// Password strength indicator bar
  Widget _buildStrengthIndicator() {
    double strengthValue = switch (_passwordStrength) {
      'Weak' => 0.33,
      'Medium' => 0.66,
      'Strong' => 1.0,
      _ => 0.0,
    };

    return Row(
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: strengthValue,
              backgroundColor: Colors.grey.shade200,
              valueColor:
                  AlwaysStoppedAnimation<Color>(_strengthColor),
              minHeight: 6,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          _passwordStrength,
          style: TextStyle(
              fontSize: 12,
              color: _strengthColor,
              fontWeight: FontWeight.w600),
        ),
      ],
    );
  }

  /// Confirm Password field
  Widget _buildConfirmField() {
    return TextFormField(
      controller: _confirmController,
      focusNode: _confirmFocus,
      validator: _validateConfirm,
      obscureText: _obscureConfirm,
      // STEP 5 – TextInputAction.done cho field cuối
      textInputAction: TextInputAction.done,
      onFieldSubmitted: (_) => _submit(),
      decoration: InputDecoration(
        hintText: 'Re-enter your password',
        prefixIcon: const Icon(Icons.lock_outline),
        suffixIcon: IconButton(
          icon: Icon(
              _obscureConfirm ? Icons.visibility_off : Icons.visibility),
          onPressed: () =>
              setState(() => _obscureConfirm = !_obscureConfirm),
        ),
      ),
    );
  }

  /// Terms & Conditions checkbox
  Widget _buildTermsCheckbox() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Checkbox(
          value: _acceptTerms,
          onChanged: (v) => setState(() => _acceptTerms = v ?? false),
          activeColor: Colors.indigo,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(4)),
        ),
        Expanded(
          child: GestureDetector(
            onTap: () => setState(() => _acceptTerms = !_acceptTerms),
            child: Padding(
              padding: const EdgeInsets.only(top: 12),
              child: RichText(
                text: TextSpan(
                  style: const TextStyle(
                      fontSize: 13, color: Colors.black87),
                  children: [
                    const TextSpan(text: 'I agree to the '),
                    TextSpan(
                      text: 'Terms & Conditions',
                      style: TextStyle(
                          color: Colors.indigo.shade600,
                          fontWeight: FontWeight.w600,
                          decoration: TextDecoration.underline),
                    ),
                    const TextSpan(text: ' and '),
                    TextSpan(
                      text: 'Privacy Policy',
                      style: TextStyle(
                          color: Colors.indigo.shade600,
                          fontWeight: FontWeight.w600,
                          decoration: TextDecoration.underline),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Submit button – disabled + loading khi đang async check
  Widget _buildSubmitButton() {
    return SizedBox(
      height: 52,
      child: ElevatedButton(
        // Disable khi đang check email
        onPressed: _isCheckingEmail ? null : _submit,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.indigo,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12)),
          elevation: 2,
        ),
        child: _isCheckingEmail
            // Loading indicator khi đang async check
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2.5,
                ),
              )
            : const Text(
                'Create Account',
                style: TextStyle(
                    fontSize: 16, fontWeight: FontWeight.w600),
              ),
      ),
    );
  }
}
