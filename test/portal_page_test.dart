import 'package:flutter_test/flutter_test.dart';
import 'package:geo_connect_espoch/modules/servicios/portal_page.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('admite los portales HTTPS y el acceso oficial de Microsoft', () {
    for (final direccion in [
      'https://yankay2.espoch.edu.ec/',
      'https://elearning.espoch.edu.ec/',
      'https://login.microsoftonline.com/common/oauth2',
    ]) {
      expect(PortalPage.permiteNavegacion(Uri.parse(direccion)), isTrue);
    }
  });

  test('bloquea direcciones que imitan el dominio institucional', () {
    for (final direccion in [
      'http://yankay2.espoch.edu.ec/',
      'https://yankay2.espoch.edu.ec.example.com/',
      'https://example.com/@yankay2.espoch.edu.ec/',
      'https://example.com@yankay2.espoch.edu.ec/',
      'https://espoch.edu.ec:8080/',
      'javascript:alert(1)',
    ]) {
      expect(PortalPage.permiteNavegacion(Uri.parse(direccion)), isFalse);
    }
  });

  testWidgets('muestra el origen si falta el soporte de vista web', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: PortalPage(
          titulo: 'Yankay',
          url: Uri.https('yankay2.espoch.edu.ec', '/'),
        ),
      ),
    );
    expect(find.text('yankay2.espoch.edu.ec'), findsOneWidget);
    expect(
      find.text('Vista web no disponible en este dispositivo.'),
      findsOneWidget,
    );
  });
}
