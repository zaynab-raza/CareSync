import 'package:caresync/app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('CareSyncApp builds and renders Home', (WidgetTester tester) async {
    await tester.pumpWidget(const CareSyncApp());

    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.byType(Scaffold), findsWidgets);
  });
}
