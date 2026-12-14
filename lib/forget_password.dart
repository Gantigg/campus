import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'api_service.dart';
import 'login.dart';
import 'password_requirements.dart';
import 'password_validation.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _api = ApiService();
  final _emailController = TextEditingController();
  final _codeController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _codeRequested = false;
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _codeController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _showMessage(String message, {bool isError = true}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? kDeep : const Color(0xFF1E6F50),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Future<void> _requestCode() async {
    final email = _emailController.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      _showMessage('Бүртгэлтэй имэйл хаягаа зөв оруулна уу.');
      return;
    }

    setState(() => _isLoading = true);
    try {
      await _api.requestPasswordReset(email: email);
      if (!mounted) return;
      setState(() => _codeRequested = true);
      _showMessage(
        'Хэрэв энэ имэйл бүртгэлтэй бол баталгаажуулах код илгээгдсэн. '
        'Inbox болон Spam хавтсаа шалгана уу.',
        isError: false,
      );
    } on ApiException catch (error) {
      _showMessage(error.message);
    } on Exception {
      _showMessage('Сервертэй холбогдож чадсангүй. Дахин оролдоно уу.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _resetPassword() async {
    final email = _emailController.text.trim();
    final code = _codeController.text.trim();
    final password = _passwordController.text;
    final confirmPassword = _confirmPasswordController.text;

    if (code.length != 6) {
      _showMessage('Имэйлээр ирсэн 6 оронтой кодыг оруулна уу.');
      return;
    }
    final passwordError = validateNewPassword(password);
    if (passwordError != null) {
      _showMessage(passwordError);
      return;
    }
    if (password != confirmPassword) {
      _showMessage('Шинэ нууц үг хоорондоо таарахгүй байна.');
      return;
    }

    setState(() => _isLoading = true);
    try {
      await _api.confirmPasswordReset(
        email: email,
        code: code,
        newPassword: password,
        confirmPassword: confirmPassword,
      );
      if (!mounted) return;
      _showMessage('Нууц үг амжилттай шинэчлэгдлээ.', isError: false);
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const SchoolLoginScreen()),
      );
    } on ApiException catch (error) {
      _showMessage(error.message);
    } on Exception {
      _showMessage('Сервертэй холбогдож чадсангүй. Дахин оролдоно уу.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _changeEmail() {
    setState(() {
      _codeRequested = false;
      _codeController.clear();
      _passwordController.clear();
      _confirmPasswordController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kSoft,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [kInk, kPri, kSoft],
            stops: [0, 0.38, 1],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Card(
                  color: Colors.white,
                  elevation: 12,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 30, 24, 22),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Icon(
                          _codeRequested
                              ? Icons.mark_email_read_outlined
                              : Icons.lock_reset_rounded,
                          size: 46,
                          color: kPri,
                        ),
                        const SizedBox(height: 14),
                        Text(
                          _codeRequested
                              ? 'Имэйлээ баталгаажуулна уу'
                              : 'Нууц үг сэргээх',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: kInk,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _codeRequested
                              ? 'Имэйлээр ирсэн 6 оронтой код болон шинэ нууц үгээ оруулна уу.'
                              : 'Бүртгэлтэй имэйл хаяг руу баталгаажуулах код илгээнэ.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: kAcc,
                            fontSize: 14,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 24),
                        _buildLabel('Бүртгэлтэй имэйл'),
                        const SizedBox(height: 8),
                        _buildTextField(
                          controller: _emailController,
                          hintText: 'name@example.com',
                          icon: Icons.email_outlined,
                          keyboardType: TextInputType.emailAddress,
                          enabled: !_codeRequested,
                        ),
                        if (_codeRequested) ...[
                          const SizedBox(height: 18),
                          _buildLabel('Баталгаажуулах код'),
                          const SizedBox(height: 8),
                          _buildTextField(
                            controller: _codeController,
                            hintText: '6 оронтой код',
                            icon: Icons.password_rounded,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(6),
                            ],
                          ),
                          const SizedBox(height: 18),
                          _buildLabel('Шинэ нууц үг'),
                          const SizedBox(height: 8),
                          _buildTextField(
                            controller: _passwordController,
                            hintText: '8-20 тэмдэгт',
                            icon: Icons.lock_outline_rounded,
                            inputFormatters: [
                              LengthLimitingTextInputFormatter(20),
                            ],
                            isPassword: true,
                            obscureText: _obscurePassword,
                            onTogglePassword: () => setState(
                              () => _obscurePassword = !_obscurePassword,
                            ),
                          ),
                          const SizedBox(height: 12),
                          PasswordRequirements(
                            controller: _passwordController,
                            activeColor: kPri,
                            textColor: kInk,
                            mutedColor: kAcc,
                          ),
                          const SizedBox(height: 18),
                          _buildLabel('Шинэ нууц үгээ давтах'),
                          const SizedBox(height: 8),
                          _buildTextField(
                            controller: _confirmPasswordController,
                            hintText: 'Шинэ нууц үгээ дахин оруулна уу',
                            icon: Icons.lock_outline_rounded,
                            inputFormatters: [
                              LengthLimitingTextInputFormatter(20),
                            ],
                            isPassword: true,
                            obscureText: _obscureConfirmPassword,
                            onTogglePassword: () => setState(
                              () => _obscureConfirmPassword =
                                  !_obscureConfirmPassword,
                            ),
                          ),
                        ],
                        const SizedBox(height: 22),
                        SizedBox(
                          height: 50,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: kPri,
                              foregroundColor: Colors.white,
                              shape: const StadiumBorder(),
                            ),
                            onPressed: _isLoading
                                ? null
                                : _codeRequested
                                    ? _resetPassword
                                    : _requestCode,
                            child: _isLoading
                                ? const SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.4,
                                      color: Colors.white,
                                    ),
                                  )
                                : Text(
                                    _codeRequested
                                        ? 'НУУЦ ҮГ ШИНЭЧЛЭХ'
                                        : 'КОД ИЛГЭЭХ',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 0.6,
                                    ),
                                  ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        if (_codeRequested)
                          TextButton(
                            onPressed: _isLoading ? null : _requestCode,
                            child: const Text('Код дахин илгээх'),
                          ),
                        TextButton(
                          onPressed: _isLoading
                              ? null
                              : _codeRequested
                                  ? _changeEmail
                                  : () => Navigator.pushReplacement(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              const SchoolLoginScreen(),
                                        ),
                                      ),
                          child: Text(
                            _codeRequested
                                ? 'Имэйл хаяг солих'
                                : 'Нэвтрэх хэсэг рүү буцах',
                            style: const TextStyle(
                              color: kPri,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: kInk,
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? inputFormatters,
    bool enabled = true,
    bool isPassword = false,
    bool obscureText = false,
    VoidCallback? onTogglePassword,
  }) {
    return TextField(
      controller: controller,
      enabled: enabled,
      obscureText: obscureText,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      style: const TextStyle(fontSize: 14, color: kInk),
      decoration: InputDecoration(
        filled: true,
        fillColor: kSoft,
        hintText: hintText,
        hintStyle: const TextStyle(color: kAcc, fontSize: 13),
        prefixIcon: Icon(icon, color: kPri, size: 20),
        suffixIcon: isPassword
            ? IconButton(
                icon: Icon(
                  obscureText
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: kPri,
                  size: 20,
                ),
                onPressed: onTogglePassword,
              )
            : null,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 14,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: kAcc.withValues(alpha: 0.28)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: kPri, width: 1.4),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: kAcc.withValues(alpha: 0.18)),
        ),
      ),
    );
  }
}
