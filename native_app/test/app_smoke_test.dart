import 'package:flutter_test/flutter_test.dart';
import 'package:hausa_novels/src/app.dart';

void main() {
  testWidgets('renders Hausa Novels home shell', (tester) async {
    await tester.pumpWidget(const HausaNovelsApp());
    expect(find.text('Stories that stay\nwith you.'), findsOneWidget);
    expect(find.text('Continue listening'), findsOneWidget);
    expect(find.text('Audio'), findsOneWidget);
  });
}

