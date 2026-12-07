import 'package:caresync/app.dart';
import 'package:caresync/data/care_sync_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('CareSyncApp builds and renders Home', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final store = CareSyncStore(prefs);
    await store.load();

    await tester.pumpWidget(CareSyncApp(store: store));

    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.byType(Scaffold), findsWidgets);
  });
}
