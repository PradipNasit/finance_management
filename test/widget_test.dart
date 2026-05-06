import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:finance_management/main.dart';

void main() {
  testWidgets('App builds', (WidgetTester tester) async {
    await Supabase.initialize(
      url: 'https://example.supabase.co',
      anonKey: 'anon-key',
    );

    await tester.pumpWidget(const FinanceTrackerApp());
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
