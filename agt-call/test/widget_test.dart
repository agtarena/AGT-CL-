import 'package:flutter_test/flutter_test.dart';
import 'package:agt_call/app.dart';

void main() {
  testWidgets('AGT CALL abre a tela de configuração sem credenciais', (tester) async {
    await tester.pumpWidget(const AgtCallApp(isConfigured: false));
    expect(find.text('AGT CALL'), findsOneWidget);
    expect(
      find.textContaining('Configure SUPABASE_URL'),
      findsOneWidget,
    );
  });
}
