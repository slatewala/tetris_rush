import 'package:flutter_test/flutter_test.dart';

import 'package:tetris_rush/main.dart';
import 'package:tetris_rush/services/score_service.dart';

void main() {
  testWidgets('App renders start screen', (WidgetTester tester) async {
    final scoreService = ScoreService();
    await tester.pumpWidget(TetrisRushApp(scoreService: scoreService));
    expect(find.text('TETRIS'), findsOneWidget);
    expect(find.text('RUSH'), findsOneWidget);
    expect(find.text('PLAY'), findsOneWidget);
  });
}
