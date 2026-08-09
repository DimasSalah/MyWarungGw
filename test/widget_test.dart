import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_warung/app/foundation_home_screen.dart';

void main() {
  testWidgets('menampilkan shell aplikasi', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: FoundationHomeScreen()));

    expect(find.text('Toko Sembako'), findsOneWidget);
    expect(find.text('Fondasi aplikasi siap'), findsOneWidget);
  });
}
