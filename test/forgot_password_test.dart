import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:campus_hub/forget_password.dart';

void main() {
  testWidgets('Forgot password screen shows the email-code flow', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: ForgotPasswordScreen()),
    );

    expect(find.text('Нууц үг сэргээх'), findsOneWidget);
    expect(find.text('Бүртгэлтэй имэйл'), findsOneWidget);
    expect(find.text('КОД ИЛГЭЭХ'), findsOneWidget);
  });
}
