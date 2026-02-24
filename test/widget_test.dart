// This is a basic Flutter widget test.

import 'package:flutter_test/flutter_test.dart';
import 'package:depsurvey/main.dart';

void main() {
  testWidgets('App loads correctly', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const SurveyApp());
    
    // Verify the app loads
    expect(find.text('NOVAREA'), findsOneWidget);
  });
}
