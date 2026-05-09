import 'package:flutter_test/flutter_test.dart';

import 'package:uts_pemrograman_mobile/main.dart';
import 'package:uts_pemrograman_mobile/screens/home_screen.dart';

void main() {
  testWidgets('shows the UTS landing screen', (WidgetTester tester) async {
    await tester.pumpWidget(const UTSApp());

    expect(
      find.text('UTS Pemrograman Mobile - Bubble Sort dan Linear Search'),
      findsOneWidget,
    );
    expect(
      find.text('Muhamad Ar Rasyid Rizki Oktavian • NIM 2306045'),
      findsOneWidget,
    );
    expect(find.byType(HomeScreen), findsOneWidget);
  });
}
