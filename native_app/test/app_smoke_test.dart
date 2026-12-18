import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hausa_novels/src/home/home_data.dart';
import 'package:hausa_novels/src/home/home_provider.dart';
import 'package:hausa_novels/src/screens/home_screen.dart';
import 'package:hausa_novels/src/theme/hn_theme.dart';

void main() {
  testWidgets('renders Hausa Novels home shell', (tester) async {
    await tester.pumpWidget(ProviderScope(
      overrides: [
        homeDataProvider.overrideWith((ref) async => const HomeData(books: [], audiobooks: [])),
      ],
      child: MaterialApp(theme: HnTheme.dark, home: const HomeScreen()),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Stories that stay\nwith you.'), findsOneWidget);
    expect(find.text('Audiobooks'), findsOneWidget);
    expect(find.text('Books to read'), findsOneWidget);
  });
}

