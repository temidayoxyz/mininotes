import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mininotes/main.dart';
import 'package:mininotes/store/notes_store.dart';

void main() {
  testWidgets('app boots, seeds notes and lists them',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final store = NotesStore();
    await store.load();

    await tester.pumpWidget(MiniNotesApp(store: store));
    await tester.pumpAndSettle();

    // Seeded welcome note shows up in the ls-style list.
    expect(find.text('welcome.txt'), findsOneWidget);
    expect(find.text('3 notes'), findsOneWidget);

    // The grep bar is present.
    expect(find.text('grep '), findsOneWidget);
  });
}
