import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:strivora/main.dart';

void main() {
  // Tall phone-sized screen so the whole login form is visible in tests.
  Future<void> pumpLogin(WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(430, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const StrivoraApp());
    await tester.pumpAndSettle();
  }

  testWidgets('shows the main login elements', (tester) async {
    await pumpLogin(tester);

    expect(find.text('Welcome back.'), findsOneWidget);
    expect(find.text('Keep forging.'), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(2));
    expect(find.text('Log in'), findsOneWidget);
    expect(find.text('Forgot password?'), findsOneWidget);
    expect(find.text('Continue with Google'), findsOneWidget);
    expect(find.text('Create account'), findsOneWidget);
    expect(find.text('0%'), findsOneWidget); // gauge starts empty
  });

  testWidgets('empty form shows required-field errors', (tester) async {
    await pumpLogin(tester);

    await tester.tap(find.text('Log in'));
    await tester.pumpAndSettle();

    expect(find.text('Enter your email'), findsOneWidget);
    expect(find.text('Enter your password'), findsOneWidget);
  });

  testWidgets('invalid email is rejected', (tester) async {
    await pumpLogin(tester);

    await tester.enterText(find.byType(TextFormField).at(0), 'not-an-email');
    await tester.enterText(find.byType(TextFormField).at(1), 'secret123');
    await tester.tap(find.text('Log in'));
    await tester.pumpAndSettle();

    expect(find.text('Enter a valid email address'), findsOneWidget);
  });

  testWidgets('short password is rejected', (tester) async {
    await pumpLogin(tester);

    await tester.enterText(find.byType(TextFormField).at(0), 'alex@mail.com');
    await tester.enterText(find.byType(TextFormField).at(1), '123');
    await tester.tap(find.text('Log in'));
    await tester.pumpAndSettle();

    expect(find.text('Use at least 6 characters'), findsOneWidget);
  });

  testWidgets('gauge reaches full charge with valid input', (tester) async {
    await pumpLogin(tester);

    await tester.enterText(find.byType(TextFormField).at(0), 'alex@mail.com');
    await tester.enterText(find.byType(TextFormField).at(1), 'secret123');
    await tester.pumpAndSettle();

    expect(find.text('Fully charged. Let’s go.'), findsOneWidget);
    expect(find.byIcon(Icons.bolt_rounded), findsOneWidget);
  });

  testWidgets('password visibility can be toggled', (tester) async {
    await pumpLogin(tester);

    expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);
    await tester.tap(find.byIcon(Icons.visibility_off_outlined));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.visibility_outlined), findsOneWidget);
  });
}