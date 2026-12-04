import 'package:flutter_test/flutter_test.dart';
import 'package:iris_payment/iris_payment.dart';
import 'package:iris_payment_example/main.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('the card follows the AFM field', (tester) async {
    await tester.pumpWidget(const ExampleApp());

    expect(find.text('Καφέ Το Στέκι'), findsOneWidget);
    expect(find.text('ΑΦΜ: 090 000 045'), findsOneWidget);
    expect(find.byType(IrisPaymentCard), findsWidgets);

    await tester.enterText(find.byType(TextFormField), '123456789');
    await tester.pump();

    expect(find.text('Μη έγκυρο ΑΦΜ'), findsOneWidget);
  });
}
