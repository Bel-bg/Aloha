import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:aloha/app.dart';
import 'package:aloha/core/widgets/aloha_screen_shell.dart';
import 'package:aloha/core/widgets/mascot.dart';

void main() {
  testWidgets('parcours complet : splash, auth, succès, accueil, détails', (
    tester,
  ) async {
    await tester.pumpWidget(const AlohaApp());

    // Splash
    expect(find.text('aloha'), findsOneWidget);
    await tester.tap(find.text('aloha'));
    await tester.pumpAndSettle();

    // Matricule
    expect(find.text('matricule'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'MAT-001');
    await tester.tap(find.byKey(const Key('nextButton')));
    await tester.pumpAndSettle();

    // Nom
    expect(find.text('entrer votre nom'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Belmonde');
    await tester.tap(find.byKey(const Key('nextButton')));
    await tester.pumpAndSettle();

    // Email
    expect(find.text('exemple@gmail.com'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'belmonde@aloha.cm');
    await tester.tap(find.byKey(const Key('nextButton')));
    await tester.pumpAndSettle();

    // Mot de passe
    expect(find.text('*************'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'secret123');
    await tester.tap(find.byKey(const Key('nextButton')));
    await tester.pumpAndSettle();

    // Scan du visage
    expect(find.text('Scanne en cours...'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    // Succès / Mon Compte
    expect(find.text('Mon Compte'), findsOneWidget);
    await tester.tap(find.byKey(const Key('monCompteButton')));
    await tester.pumpAndSettle();

    // Accueil (historique)
    expect(find.text('Historique de Présence'), findsOneWidget);
    expect(find.text('aloha'), findsOneWidget);

    // Accueil -> détails du cours
    await tester.tap(find.text('L'));
    await tester.pumpAndSettle();
    expect(find.text('Algorithmique'), findsOneWidget);

    // Retour à l'accueil
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();
    expect(find.text('Historique de Présence'), findsOneWidget);
  });

  testWidgets('un champ obligatoire vide bloque le passage à l\'écran suivant', (
    tester,
  ) async {
    await tester.pumpWidget(const AlohaApp());
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.pushNamed('/matricule');
    await tester.pumpAndSettle();

    // Champ vide : on reste sur l'écran et un message s'affiche.
    await tester.tap(find.byKey(const Key('nextButton')));
    await tester.pump();
    expect(find.text('Champ obligatoire'), findsOneWidget);
    expect(find.text('matricule'), findsOneWidget);

    // E-mail invalide : bloqué aussi.
    navigator.pushNamed('/email');
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'pas-un-email');
    await tester.tap(find.byKey(const Key('nextButton')));
    await tester.pump();
    expect(find.text('E-mail invalide'), findsOneWidget);
    expect(find.text('exemple@gmail.com'), findsOneWidget);

    // E-mail valide : on passe au mot de passe.
    await tester.enterText(find.byType(TextField), 'belmonde@aloha.cm');
    await tester.tap(find.byKey(const Key('nextButton')));
    await tester.pumpAndSettle();
    expect(find.text('*************'), findsOneWidget);
  });

  testWidgets('les écrans gardent l\'alignement de la maquette en fenêtre bureau', (
    tester,
  ) async {
    // Fenêtre presque carrée comme un navigateur de bureau : la scène doit
    // rester au format téléphone (440 × 956), centrée, sans chevauchement.
    tester.view.physicalSize = const Size(1000, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const AlohaApp());
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.pushReplacementNamed('/matricule');
    await tester.pumpAndSettle();

    final stage = alohaStageSize(const Size(1000, 800));
    final stageLeft = (1000 - stage.width) / 2;
    expect(stage.height, closeTo(800, 0.01));
    expect(stage.width, closeTo(800 * 440 / 956, 0.01));

    final mascot = tester.getRect(find.byType(Mascot));
    final underline = tester.getRect(find.byKey(const Key('fieldUnderline')));
    final field = tester.getRect(find.byType(TextField));

    // Mascotte : carré de 89,17 % de la largeur de scène, à 7,95 % du haut.
    expect(
      mascot.left,
      closeTo(stageLeft + stage.width * (1 - 0.8917) / 2, 0.5),
    );
    expect(mascot.width, closeTo(stage.width * 0.8917, 0.5));
    expect(mascot.top, closeTo(stage.height * 0.0795, 0.5));

    // Trait du champ : de 7,5 % à 91,67 % de la largeur, à 63,03 % du haut.
    expect(underline.left, closeTo(stageLeft + stage.width * 0.0750, 0.5));
    expect(underline.right, closeTo(stageLeft + stage.width * 0.9167, 0.5));
    expect(underline.top, closeTo(stage.height * 0.6303, 1.5));

    // Aucun chevauchement entre la mascotte et le champ.
    expect(mascot.bottom, lessThan(field.top));
    expect(mascot.bottom, lessThan(underline.top));

    // Le bouton flèche est centré à 89,375 % de la largeur, sur le trait.
    final next = tester.getRect(find.byKey(const Key('nextButton')));
    expect(
      (next.left + next.right) / 2,
      closeTo(stageLeft + stage.width * 0.89375, 0.5),
    );
    expect((next.top + next.bottom) / 2, closeTo(stage.height * 0.6053, 0.5));
  });
}
