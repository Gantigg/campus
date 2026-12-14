import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'login.dart';
import 'password_validation.dart';
import 'password_requirements.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final TextEditingController _identifierController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  bool obscurePassword = true;
  bool obscureConfirmPassword = true;
  bool _isLoading = false;

  static const Color wine3 = kDeep;
  static const Color darkText = kInk;
  static const Color inputFillColor = kSoft;

  @override
  void dispose() {
    _identifierController.dispose();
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
        backgroundColor: isError ? wine3 : const Color(0xFF1E6F50),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Future<void> _handleResetPassword() async {
    final identifier = _identifierController.text.trim();
    final password = _passwordController.text;
    final confirmPassword = _confirmPasswordController.text;

    if (identifier.isEmpty) {
      _showMessage(
          'Ð˜-Ð¼ÑÐ¹Ð» Ñ…Ð°ÑÐ³ ÑÑÐ²ÑÐ» ÑƒÑ‚Ð°ÑÐ½Ñ‹ Ð´ÑƒÐ³Ð°Ð°Ñ€аа Ð¾Ñ€ÑƒÑƒлна ÑƒÑƒ.');
      return;
    }

    final passwordError = validateNewPassword(password);
    if (passwordError != null) {
      _showMessage(passwordError);
      return;
    }

    if (password != confirmPassword) {
      _showMessage(
          'Ð¨Ð¸Ð½Ñ Ð½ÑƒÑƒÑ† үгүүд Ñ…Ð¾Ð¾Ñ€ондоо Ñ‚Ð°Ð°Ñ€Ð°Ñ…гүй байна.');
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Ð¥ÑÑ€ÑÐ² AuthService Ð´ÑÑÑ€ resetPassword Ð¼ÐµÑ‚од Ð½ÑÐ¼ÑÑÐ½ бол ÑÐ½Ð´ Ð´ÑƒÑƒдна:
      // final res = await AuthService.resetPassword(
      //   identifier: identifier,
      //   newPassword: password,
      // );
      await Future.delayed(const Duration(milliseconds: 600));

      if (!mounted) return;
      _showMessage('ÐÑƒÑƒÑ† үг Ð°Ð¼Ð¶Ð¸Ð»Ñ‚Ñ‚ай ÑˆÐ¸Ð½ÑÑ‡Ð»ÑÐ³Ð´Ð»ÑÑ!',
          isError: false);

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const SchoolLoginScreen()),
      );
    } catch (_) {
      _showMessage('ÐÑƒÑƒÑ† үг ÑˆÐ¸Ð½ÑÑ‡Ð»ÑÑ…ÑÐ´ алдаа Ð³Ð°Ñ€лаа.');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;

    return Scaffold(
      backgroundColor: kSoft,
      body: Stack(
        children: [
          Container(
            width: double.infinity,
            height: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [kInk, kPri, kSoft],
                stops: [0, 0.38, 1],
              ),
            ),
          ),
          Positioned(
            top: -110,
            right: -85,
            child: Container(
              width: 270,
              height: 270,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: kAcc.withValues(alpha: 0.18),
              ),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 85, sigmaY: 85),
                child: const SizedBox.expand(),
              ),
            ),
          ),
          Positioned(
            bottom: 30,
            left: -100,
            child: Container(
              width: 280,
              height: 280,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: kAcc.withValues(alpha: 0.12),
              ),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 90, sigmaY: 90),
                child: const SizedBox.expand(),
              ),
            ),
          ),
          Positioned(
            top: 92,
            left: screenWidth * 0.24,
            child: const Icon(Icons.auto_awesome, color: kAcc, size: 17),
          ),
          Positioned(
            top: 104,
            right: screenWidth * 0.2,
            child: const Icon(Icons.auto_awesome, color: kAcc, size: 15),
          ),
          SafeArea(
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: EdgeInsets.fromLTRB(
                16,
                24,
                16,
                MediaQuery.viewInsetsOf(context).bottom + 24,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.topCenter,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 108),
                        child: _buildResetCard(),
                      ),
                      const Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        child: Center(child: AnimatedSnailMascot()),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResetCard() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(34),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(22, 28, 22, 26),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(34),
          border: Border.all(color: kSoft, width: 1.2),
          boxShadow: [
            BoxShadow(
              color: kPri.withValues(alpha: 0.13),
              blurRadius: 34,
              offset: const Offset(0, 16),
            ),
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.18),
              blurRadius: 26,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Ð¨Ð¸Ð½Ñ Ð½ÑƒÑƒÑ† үг Ò¯Ò¯ÑÐ³ÑÑ…',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: darkText,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Ð‘Ò¯Ñ€Ñ‚Ð³ÑÐ»Ñ‚ÑÐ¹ и-Ð¼ÑÐ¹Ð» ÑÑÐ²ÑÐ» ÑƒÑ‚Ð°ÑÐ½Ñ‹ Ð´ÑƒÐ³Ð°Ð°Ñ€ болон ÑˆÐ¸Ð½Ñ Ð½ÑƒÑƒÑ† Ò¯Ð³ÑÑ Ð¾Ñ€ÑƒÑƒлна ÑƒÑƒ.',
              style: TextStyle(fontSize: 13, color: kAcc, height: 1.4),
            ),
            const SizedBox(height: 22),
            _buildLabel('Ð˜-Ð¼ÑÐ¹Ð» / Ð£Ñ‚Ð°ÑÐ½Ñ‹ Ð´ÑƒÐ³Ð°Ð°Ñ€'),
            const SizedBox(height: 8),
            _buildTextField(
              controller: _identifierController,
              hintText: 'name@example.com ÑÑÐ²ÑÐ» 9911xxxx',
              icon: Icons.person_outline_rounded,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 20),
            _buildLabel('Ð¨Ð¸Ð½Ñ Ð½ÑƒÑƒÑ† үг'),
            const SizedBox(height: 8),
            _buildTextField(
              controller: _passwordController,
              hintText: '8-20 Ñ‚ÑÐ¼Ð´ÑÐ³Ñ‚, Ñ‚ом/жижиг Ò¯ÑÑÐ³, Ñ‚оо',
              icon: Icons.lock_outline_rounded,
              inputFormatters: [LengthLimitingTextInputFormatter(20)],
              isPassword: true,
              obscureText: obscurePassword,
              textInputAction: TextInputAction.next,
              onTogglePassword: () {
                setState(() {
                  obscurePassword = !obscurePassword;
                });
              },
            ),
            const SizedBox(height: 12),
            PasswordRequirements(
              controller: _passwordController,
              activeColor: kPri,
              textColor: darkText,
              mutedColor: kAcc,
            ),
            const SizedBox(height: 20),
            _buildLabel('ÐÑƒÑƒÑ† үг Ð±Ð°Ñ‚Ð°Ð»Ð³Ð°Ð°Ð¶ÑƒÑƒÐ»Ð°Ñ…'),
            const SizedBox(height: 8),
            _buildTextField(
              controller: _confirmPasswordController,
              hintText:
                  'Ð¨Ð¸Ð½Ñ Ð½ÑƒÑƒÑ† Ò¯Ð³ÑÑ Ð´Ð°Ð²Ñ‚ан Ð¾Ñ€ÑƒÑƒлна ÑƒÑƒ',
              icon: Icons.lock_outline_rounded,
              inputFormatters: [LengthLimitingTextInputFormatter(20)],
              isPassword: true,
              obscureText: obscureConfirmPassword,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _handleResetPassword(),
              onTogglePassword: () {
                setState(() {
                  obscureConfirmPassword = !obscureConfirmPassword;
                });
              },
            ),
            const SizedBox(height: 8),
            PasswordMatchHint(
              passwordController: _passwordController,
              confirmationController: _confirmPasswordController,
              activeColor: kPri,
              textColor: darkText,
              mutedColor: kAcc,
            ),
            const SizedBox(height: 24),
            Container(
              width: double.infinity,
              height: 50,
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [kPri, kDark, kDeep]),
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: kPri.withValues(alpha: 0.28),
                    blurRadius: 18,
                    offset: const Offset(0, 7),
                  ),
                ],
              ),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  shape: const StadiumBorder(),
                ),
                onPressed: _isLoading ? null : _handleResetPassword,
                child: _isLoading
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.4,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        'ÐÐ£Ð£Ð¦ Ò®Ð“ Ð¨Ð˜ÐÐ­Ð§Ð›ЭХ',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 16),
            Center(
              child: TextButton(
                onPressed: _isLoading
                    ? null
                    : () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const SchoolLoginScreen(),
                          ),
                        );
                      },
                child: const Text(
                  'ÐÑÐ²Ñ‚Ñ€ÑÑ… Ñ…ÑÑÑÐ³ Ñ€үү Ð±ÑƒÑ†Ð°Ñ…',
                  style: TextStyle(
                    color: kPri,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
          ],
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
        color: darkText,
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    TextInputAction? textInputAction,
    List<TextInputFormatter>? inputFormatters,
    ValueChanged<String>? onSubmitted,
    bool isPassword = false,
    bool obscureText = false,
    VoidCallback? onTogglePassword,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      inputFormatters: inputFormatters,
      onSubmitted: onSubmitted,
      style: const TextStyle(fontSize: 13.5, color: darkText),
      decoration: InputDecoration(
        filled: true,
        fillColor: inputFillColor,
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
      ),
    );
  }
}
