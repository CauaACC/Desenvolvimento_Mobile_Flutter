import 'package:flutter_test/flutter_test.dart';

import 'package:sabore/Principal.dart';

void main() {
  testWidgets('HomePage mostra identidade do Saborê', (tester) async {
    await tester.pumpWidget(const Principal());
    await tester.pump();
    expect(find.text('Saborê'), findsOneWidget);
    expect(find.text('Receitas'), findsOneWidget);
    expect(find.text('Buscar receitas'), findsOneWidget);
  });
}
