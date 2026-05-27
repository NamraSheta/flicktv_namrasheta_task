 import 'package:flutter_test/flutter_test.dart';
import 'package:namrasheta_task/main.dart';
import 'package:namrasheta_task/features/onboarding/presentation/widgets/wallet_logo.dart';

void main() {
  testWidgets('Onboarding page and WalletLogo render correctly', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());

    // Allow animation ticker to advance so widgets are rendered
    await tester.pump();

    // Verify that the WalletLogo is present
    expect(find.byType(WalletLogo), findsOneWidget);

    // Verify that the logo text "blinkit" is present
    expect(find.text('blinkit'), findsOneWidget);

    // Verify that the logo text "MONEY" is present
    expect(find.text('MONEY'), findsOneWidget);
  });
}
