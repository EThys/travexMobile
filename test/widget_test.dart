import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';
import 'package:travex/Apps/MonApplication.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await GetStorage.init();
  });

  testWidgets('Travex démarre sur le splash', (WidgetTester tester) async {
    await tester.pumpWidget(MonApplication());
    expect(find.text('Travex'), findsWidgets);
  });
}
