import 'dart:ui';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'api_service.dart';
import 'forget_password.dart';
import 'models.dart';

const kInk = Color(0xFF35131E);
const kDeep = Color(0xFF541D30);
const kDark = Color(0xFF70263F);
const kPri = Color(0xFF8D1538);
const kAcc = Color(0xFFA34C68);
const kSoft = Color(0xFFFBE9EE);

enum _SnailMood { watching, hiding, peeking, oops, welcome }

class AnimatedSnailMascot extends StatefulWidget {
  const AnimatedSnailMascot({super.key, this.width = 190, this.height = 118});

  final double width;
  final double height;

  @override
  AnimatedSnailMascotState createState() => AnimatedSnailMascotState();
}

class AnimatedSnailMascotState extends State<AnimatedSnailMascot>
    with TickerProviderStateMixin {
  late final AnimationController _idleController;
  late final AnimationController _reactionController;
  _SnailMood _mood = _SnailMood.watching;

  bool get isReacting => _reactionController.isAnimating;

  @override
  void initState() {
    super.initState();
    _idleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );
    if (!WidgetsBinding.instance.runtimeType
        .toString()
        .contains('TestWidgets')) {
      _idleController.repeat(reverse: true);
    }
    _reactionController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..addStatusListener(_onReactionStatusChanged);
  }

  void showRegistrationReaction({required bool success}) {
    setState(() {
      _mood = success ? _SnailMood.welcome : _SnailMood.oops;
    });
    _reactionController.forward(from: 0);
  }

  void _onReactionStatusChanged(AnimationStatus status) {
    if (status == AnimationStatus.completed && mounted) {
      setState(() {
        _mood = _SnailMood.watching;
      });
    }
  }

  @override
  void dispose() {
    _idleController.dispose();
    _reactionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final animation = Listenable.merge([_idleController, _reactionController]);

    return SizedBox(
      height: widget.height,
      width: widget.width,
      child: AnimatedBuilder(
        animation: animation,
        builder: (context, child) {
          final idlePhase = math.sin(_idleController.value * math.pi);
          final idleBob = -8 * idlePhase;
          final idleTilt = 0.06 * math.sin(_idleController.value * math.pi * 2);
          final idleLook = 0.7 * math.sin(_idleController.value * math.pi * 2);
          final reactionProgress = _reactionController.value;
          final reactionJump = _mood == _SnailMood.welcome
              ? -14 * 4 * reactionProgress * (1 - reactionProgress)
              : 0.0;
          final shakeAngle = _mood == _SnailMood.oops
              ? 0.16 *
                  math.sin(reactionProgress * math.pi * 8) *
                  (1 - reactionProgress)
              : 0.0;

          return Transform.translate(
            offset: Offset(0, idleBob + reactionJump),
            child: Transform.rotate(
              angle: idleTilt + shakeAngle,
              child: Transform.scale(
                scaleX: 1 - idlePhase * 0.02,
                scaleY: 1 + idlePhase * 0.03,
                child: CustomPaint(
                  size: Size(widget.width, widget.height),
                  painter: _TuckStyleSnailPainter(
                    eyeHideProgress: 0,
                    peekProgress: 0,
                    lookProgress: idleLook,
                    mood: _mood,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class SchoolLoginScreen extends StatefulWidget {
  const SchoolLoginScreen({super.key});

  @override
  State<SchoolLoginScreen> createState() => _SchoolLoginScreenState();
}

class _SchoolLoginScreenState extends State<SchoolLoginScreen>
    with TickerProviderStateMixin {
  bool rememberMe = false;
  bool obscurePassword = true;
  bool _isLoading = false;

  final _formKey = GlobalKey<FormState>();
  final _studentCodeController = TextEditingController();
  final _passwordController = TextEditingController();

  final _studentCodeFocus = FocusNode();
  final _passwordFocus = FocusNode();

  // 0.0 = нүд ил гарсан, 1.0 = нүд толгой дотор орж алга болсон
  late final AnimationController _eyeHideController;
  // 0.0 = шагайгаагүй, 1.0 = зүүн нүд нь дээш гарч шагайх
  late final AnimationController _peekController;
  // Алдаа гарвал толгой сэгсрэх
  late final AnimationController _shakeController;
  // Зөөлөн амьд хөдөлгөөн
  late final AnimationController _idleController;

  _SnailMood _mood = _SnailMood.watching;
  double _lookProgress = 0.0; // -1.0 .. 1.0

  @override
  void initState() {
    super.initState();

    _eyeHideController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    );

    _peekController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
    );

    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 460),
    );

    _idleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );
    if (!WidgetsBinding.instance.runtimeType
        .toString()
        .contains('TestWidgets')) {
      _idleController.repeat(reverse: true);
    }

    _studentCodeFocus.addListener(_updateSnailState);
    _passwordFocus.addListener(_updateSnailState);
    _studentCodeController.addListener(_onCodeChanged);
    _passwordController.addListener(_onPasswordChanged);
  }

  void _onCodeChanged() {
    final len = _studentCodeController.text.length;
    setState(() {
      _lookProgress = ((len / 10.0) * 2.0 - 1.0).clamp(-1.0, 1.0);
    });
  }

  void _onPasswordChanged() {
    if (_passwordFocus.hasFocus) {
      _updateSnailState();
    }
  }

  void _updateSnailState() {
    if (!mounted) return;

    if (_passwordFocus.hasFocus) {
      if (!obscurePassword) {
        // Харах товч дарсан үед: нүд нуугдмал хэвээр байснаа нэг нүд дээш гарч шагайна
        _mood = _SnailMood.peeking;
        _eyeHideController.value = 1.0;
        _peekController.forward();
      } else {
        // Нууц үг бичих үед: нүд дотогш орж байхгүй болно
        _mood = _SnailMood.hiding;
        _peekController.reverse();
        _eyeHideController.forward();
      }
    } else {
      if (!obscurePassword) {
        _mood = _SnailMood.peeking;
        _eyeHideController.value = 1.0;
        _peekController.forward();
      } else {
        _mood = _SnailMood.watching;
        _peekController.reverse();
        _eyeHideController.reverse();
      }
    }
    setState(() {});
  }

  void _triggerOopsReaction() {
    setState(() => _mood = _SnailMood.oops);
    _peekController.reverse();
    _eyeHideController.reverse();
    _shakeController.forward(from: 0.0).then((_) {
      if (mounted) {
        _updateSnailState();
      }
    });
  }

  Future<void> _onLoginPressed() async {
    if (_isLoading) return;
    FocusScope.of(context).unfocus();
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) {
      _triggerOopsReaction();
      return;
    }

    setState(() {
      _isLoading = true;
      _mood = _SnailMood.welcome;
    });
    _peekController.reverse();
    _eyeHideController.reverse();

    try {
      await app.login(
        _studentCodeController.text.trim(),
        _passwordController.text,
      );
      if (!mounted) return;
      Navigator.of(context).pushNamedAndRemoveUntil('/', (_) => false);
    } on ApiException catch (error) {
      if (!mounted) return;
      _triggerOopsReaction();
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(error.message),
            backgroundColor: kDeep,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        );
    } on Exception {
      if (!mounted) return;
      _triggerOopsReaction();
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: const Text(
                'Сервертэй холбогдож чадсангүй. Интернетээ шалгана уу.'),
            backgroundColor: kDeep,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _studentCodeFocus.removeListener(_updateSnailState);
    _passwordFocus.removeListener(_updateSnailState);
    _studentCodeController.removeListener(_onCodeChanged);
    _passwordController.removeListener(_onPasswordChanged);

    _studentCodeFocus.dispose();
    _passwordFocus.dispose();
    _eyeHideController.dispose();
    _peekController.dispose();
    _shakeController.dispose();
    _idleController.dispose();
    _studentCodeController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;

    return Scaffold(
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
                stops: [0.0, 0.38, 1.0],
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
                        child: _buildLoginCard(),
                      ),
                      Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        child: Center(child: _buildSnailMascot()),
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

  Widget _buildLoginCard() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(34),
      child: Container(
        key: const ValueKey('login-card'),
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
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildAuthToggle(),
              const SizedBox(height: 28),
              _buildLabelWithIcon(Icons.person_outline_rounded, 'Оюутны код'),
              const SizedBox(height: 8),
              _buildGlassTextField(
                controller: _studentCodeController,
                focusNode: _studentCodeFocus,
                hintText: 'Оюутны кодоо оруулна уу',
                keyboardType: TextInputType.text,
                inputFormatters: [
                  LengthLimitingTextInputFormatter(10),
                  FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9]')),
                ],
                validator: (value) {
                  final code = value?.trim() ?? '';
                  if (code.isEmpty) {
                    return 'Оюутны кодоо оруулна уу';
                  }
                  if (!RegExp(r'^[a-zA-Z0-9]{1,10}$').hasMatch(code)) {
                    return '10 хүртэл англи үсэг, тоо оруулна уу';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              _buildLabelWithIcon(Icons.lock_outline_rounded, 'Нууц үг'),
              const SizedBox(height: 8),
              _buildGlassTextField(
                controller: _passwordController,
                focusNode: _passwordFocus,
                hintText: 'Нууц үгээ оруулна уу',
                isPassword: true,
                obscureText: obscurePassword,
                inputFormatters: [LengthLimitingTextInputFormatter(64)],
                onTogglePassword: () {
                  setState(() {
                    obscurePassword = !obscurePassword;
                  });
                  _updateSnailState();
                },
                validator: (value) {
                  final password = value ?? '';
                  if (password.isEmpty) {
                    return 'Нууц үгээ оруулна уу';
                  }
                  if (password.length < 8) {
                    return 'Нууц үг хамгийн багадаа 8 тэмдэгттэй';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      SizedBox(
                        height: 22,
                        width: 22,
                        child: Checkbox(
                          value: rememberMe,
                          activeColor: kPri,
                          checkColor: Colors.white,
                          side: const BorderSide(color: kAcc, width: 1.5),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(5),
                          ),
                          onChanged: (value) {
                            setState(() {
                              rememberMe = value ?? false;
                            });
                          },
                        ),
                      ),
                      const SizedBox(width: 7),
                      const Text(
                        'Намайг сана',
                        style: TextStyle(
                          fontSize: 12,
                          color: kInk,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const ForgotPasswordScreen(),
                        ),
                      );
                    },
                    child: const Text(
                      'Нууц үгээ мартаад\nбайна уу?',
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontSize: 12,
                        color: kPri,
                        fontWeight: FontWeight.w600,
                        height: 1.3,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Container(
                width: double.infinity,
                height: 50,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [kPri, kDark, kDeep]),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.2),
                  ),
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
                  onPressed: _isLoading ? null : _onLoginPressed,
                  child: _isLoading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          'НЭВТРЭХ',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.8,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAuthToggle() {
    Widget tab(String label, {required bool selected, VoidCallback? onTap}) {
      return Expanded(
        child: GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            decoration: BoxDecoration(
              gradient:
                  selected ? const LinearGradient(colors: [kPri, kDark]) : null,
              borderRadius: BorderRadius.circular(24),
              boxShadow: selected
                  ? [
                      BoxShadow(
                        color: kPri.withValues(alpha: 0.26),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ]
                  : null,
            ),
            alignment: Alignment.center,
            child: Text(
              label,
              style: TextStyle(
                color: selected ? Colors.white : kDeep,
                fontSize: 14,
                fontWeight: selected ? FontWeight.bold : FontWeight.w600,
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      height: 52,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: kSoft,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: kAcc.withValues(alpha: 0.28)),
      ),
      child: Row(
        children: [
          tab('Нэвтрэх', selected: true),
          tab(
            'Бүртгүүлэх',
            selected: false,
            onTap: () => Navigator.pushReplacementNamed(context, '/register'),
          ),
        ],
      ),
    );
  }

  Widget _buildSnailMascot() {
    final listenable = Listenable.merge([
      _eyeHideController,
      _peekController,
      _shakeController,
      _idleController,
    ]);

    return SizedBox(
      key: const ValueKey('snail-mascot'),
      height: 118,
      width: 190,
      child: AnimatedBuilder(
        animation: listenable,
        builder: (context, child) {
          // Алдаа гарвал толгой зүүн баруун сэгсэрнэ
          final shakeAngle = _shakeController.isAnimating
              ? 0.16 *
                  (1.0 - _shakeController.value) *
                  ((_shakeController.value * 12.56637) % 6.28318 - 3.14159)
                      .abs() /
                  3.14159 *
                  (_shakeController.value * 6 % 2 < 1 ? 1 : -1)
              : 0.0;

          final idleBob = (_idleController.value - 0.5) * 2.5;
          final idleTilt = (_idleController.value - 0.5) * 0.025;

          return Transform.translate(
            offset: Offset(0, idleBob),
            child: Transform.rotate(
              angle: shakeAngle + idleTilt,
              child: CustomPaint(
                size: const Size(190, 118),
                painter: _TuckStyleSnailPainter(
                  eyeHideProgress: _eyeHideController.value,
                  peekProgress: _peekController.value,
                  lookProgress: _lookProgress,
                  mood: _mood,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildLabelWithIcon(IconData icon, String label) {
    return Row(
      children: [
        Icon(icon, color: kPri, size: 18),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: kInk,
          ),
        ),
      ],
    );
  }

  Widget _buildGlassTextField({
    required TextEditingController controller,
    required FocusNode focusNode,
    required String hintText,
    bool isPassword = false,
    bool obscureText = false,
    VoidCallback? onTogglePassword,
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? inputFormatters,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      focusNode: focusNode,
      keyboardType: keyboardType,
      obscureText: obscureText,
      inputFormatters: inputFormatters,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      validator: validator,
      style: const TextStyle(fontSize: 14, color: kInk),
      cursorColor: kPri,
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: const TextStyle(color: kAcc, fontSize: 13),
        filled: true,
        fillColor: kSoft,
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
          borderSide: BorderSide(color: kAcc.withValues(alpha: 0.28), width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: kPri, width: 1.4),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: kPri, width: 1.2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: kPri, width: 1.5),
        ),
        errorStyle: const TextStyle(color: kPri, fontSize: 11),
      ),
    );
  }
}

class _TuckStyleSnailPainter extends CustomPainter {
  final double
      eyeHideProgress; // 0 = нүд дээр, 1 = толгой дотор орж байхгүй болно
  final double peekProgress; // 0 = нуугдмал, 1 = зүүн нүд дээш гарч шагайх
  final double lookProgress; // -1.0 .. 1.0
  final _SnailMood mood;

  _TuckStyleSnailPainter({
    required this.eyeHideProgress,
    required this.peekProgress,
    required this.lookProgress,
    required this.mood,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final leftBase = Offset(w * 0.35, h * 0.57);
    final rightBase = Offset(w * 0.45, h * 0.56);

    // Зүүн нүдний байрлал:
    // eyeHideProgress = 1 үед толгой дотор орно, харин peekProgress > 0 үед дээш гарч шагайна
    final leftVisibleFactor =
        (1.0 - eyeHideProgress) + (peekProgress * eyeHideProgress);
    final leftEyePos = Offset(
      leftBase.dx - leftVisibleFactor * 5.5,
      leftBase.dy - leftVisibleFactor * (h * 0.34),
    );

    // Баруун нүдний байрлал:
    // eyeHideProgress = 1 үед толгой дотор бүрэн орж алга болно
    final rightVisibleFactor = 1.0 - eyeHideProgress;
    final rightEyePos = Offset(
      rightBase.dx + rightVisibleFactor * 4.0,
      rightBase.dy - rightVisibleFactor * (h * 0.37),
    );

    // 1. НҮД БА ТЭМТРҮҮЛ (Биеийн ард/дотороос гарч ирэх мэт зурагдана)
    if (leftVisibleFactor > 0.04) {
      _drawEyeStalk(
        canvas: canvas,
        base: leftBase,
        eyePos: leftEyePos,
        scale: leftVisibleFactor.clamp(0.0, 1.0),
        isPeeking: peekProgress > 0.25 && eyeHideProgress > 0.5,
      );
    }

    if (rightVisibleFactor > 0.04) {
      _drawEyeStalk(
        canvas: canvas,
        base: rightBase,
        eyePos: rightEyePos,
        scale: rightVisibleFactor.clamp(0.0, 1.0),
        isPeeking: false,
      );
    }

    // 2. ЭМГЭН ХУМХАЙН БИЕ
    final bodyPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Colors.white, kSoft],
      ).createShader(Rect.fromLTWH(0, h * 0.45, w, h * 0.55));

    final bodyPath = Path()
      ..moveTo(w * 0.21, h * 0.88)
      ..quadraticBezierTo(w * 0.23, h * 0.53, w * 0.43, h * 0.53)
      ..quadraticBezierTo(w * 0.61, h * 0.53, w * 0.71, h * 0.74)
      ..quadraticBezierTo(w * 0.85, h * 0.76, w * 0.90, h * 0.88)
      ..quadraticBezierTo(w * 0.55, h * 0.94, w * 0.21, h * 0.88)
      ..close();

    canvas.drawPath(bodyPath, bodyPaint);

    // Толгойн дээд хэсгийн зөөлөн гэрэлтэлт
    final headHighlightPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.32);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.37, h * 0.59),
        width: 25,
        height: 13,
      ),
      headHighlightPaint,
    );

    final cheekPaint = Paint()..color = kAcc.withValues(alpha: 0.7);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.255, h * 0.75),
        width: 11,
        height: 7,
      ),
      cheekPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(w * 0.49, h * 0.75), width: 11, height: 7),
      cheekPaint,
    );

    // 3. ХУЯГ (Спираль хээтэй)
    final shellCenter = Offset(w * 0.68, h * 0.57);
    final shellRadius = h * 0.36;

    final shellPaint = Paint()
      ..shader = const RadialGradient(
        center: Alignment(-0.28, -0.3),
        radius: 0.95,
        colors: [kAcc, kPri, kDeep],
      ).createShader(Rect.fromCircle(center: shellCenter, radius: shellRadius));

    canvas.drawCircle(shellCenter, shellRadius, shellPaint);

    final spiralPaint = Paint()
      ..color = kSoft.withValues(alpha: 0.8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;

    final spiralPath = Path()
      ..moveTo(shellCenter.dx + shellRadius * 0.56, shellCenter.dy)
      ..arcTo(
        Rect.fromCircle(center: shellCenter, radius: shellRadius * 0.56),
        0,
        4.7,
        false,
      )
      ..arcTo(
        Rect.fromCircle(center: shellCenter, radius: shellRadius * 0.28),
        4.7,
        4.5,
        false,
      );
    canvas.drawPath(spiralPath, spiralPaint);

    // 4. АЛДААНЫ ҮЕД ХӨМСӨГ ХУРААГДАХ (Гайхсан / бухимдсан хөмсөг + ам)
    final faceDarkPaint = Paint()
      ..color = kInk
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;

    if (mood == _SnailMood.oops) {
      // Хураагдсан гайхсан хөмсөг
      canvas.drawLine(
        Offset(w * 0.27, h * 0.63),
        Offset(w * 0.34, h * 0.66),
        faceDarkPaint,
      );
      canvas.drawLine(
        Offset(w * 0.46, h * 0.63),
        Offset(w * 0.39, h * 0.66),
        faceDarkPaint,
      );

      // Гайхсан дугуй ам ("o")
      canvas.drawCircle(Offset(w * 0.37, h * 0.75), 4.0, faceDarkPaint);
    } else {
      // Энгийн инээмсэглэсэн ам
      canvas.drawArc(
        Rect.fromCenter(
          center: Offset(w * 0.37, h * 0.72),
          width: 10,
          height: 6,
        ),
        0.2,
        2.7,
        false,
        faceDarkPaint,
      );
    }
  }

  void _drawEyeStalk({
    required Canvas canvas,
    required Offset base,
    required Offset eyePos,
    required double scale,
    required bool isPeeking,
  }) {
    final stalkPaint = Paint()
      ..color = kAcc
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.8 * scale
      ..strokeCap = StrokeCap.round;

    final midPoint = Offset(
      (base.dx + eyePos.dx) / 2,
      (base.dy + eyePos.dy) / 2 - 2,
    );

    final stalkPath = Path()
      ..moveTo(base.dx, base.dy)
      ..quadraticBezierTo(midPoint.dx, midPoint.dy, eyePos.dx, eyePos.dy);
    canvas.drawPath(stalkPath, stalkPaint);

    final eyeRadius = 7.4 * scale;
    canvas.drawCircle(eyePos, eyeRadius, Paint()..color = Colors.white);

    final lookX = isPeeking ? 2.4 : (lookProgress * 2.5);
    final lookY = isPeeking ? 1.4 : (mood == _SnailMood.oops ? -1.0 : 0.0);
    final pupilPos = Offset(eyePos.dx + lookX, eyePos.dy + lookY);

    canvas.drawCircle(pupilPos, 3.8 * scale, Paint()..color = kInk);
    canvas.drawCircle(
      Offset(pupilPos.dx - 1.2 * scale, pupilPos.dy - 1.2 * scale),
      1.3 * scale,
      Paint()..color = Colors.white,
    );
  }

  @override
  bool shouldRepaint(covariant _TuckStyleSnailPainter oldDelegate) {
    return oldDelegate.eyeHideProgress != eyeHideProgress ||
        oldDelegate.peekProgress != peekProgress ||
        oldDelegate.lookProgress != lookProgress ||
        oldDelegate.mood != mood;
  }
}
