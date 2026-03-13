import 'package:flutter_test/flutter_test.dart';
import 'package:meditation_guide/main.dart';

void main() {
  testWidgets('App loads splash screen', (WidgetTester tester) async {
    await tester.pumpWidget(const MeditationGuideApp());
    expect(find.text('Meditation Guide'), findsOneWidget);
  });
}
