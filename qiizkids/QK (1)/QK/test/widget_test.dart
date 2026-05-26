import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:quizkidz/core/app_state.dart';
import 'package:quizkidz/screens/splash_screen.dart';

void main() {
  testWidgets('QuizKidz splash screen shows title', (WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AppState(),
        child: const MaterialApp(home: SplashScreen()),
      ),
    );
    expect(find.text('QuizKidz!'), findsOneWidget);
  });
}
