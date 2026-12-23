import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:aloha/app.dart';
import 'package:aloha/core/api/aloha_api.dart';
import 'package:aloha/core/api/models.dart';
import 'package:aloha/core/attendance/attendance_week.dart';
import 'package:aloha/core/face/face_vector.dart';
import 'package:aloha/core/session/user_session.dart';
import 'package:aloha/core/storage/app_storage.dart';
import 'package:aloha/core/widgets/aloha_screen_shell.dart';
import 'package:aloha/core/widgets/mascot.dart';
import 'package:image/image.dart' as img;

class _FakeAlohaApi extends AlohaApi {
  _FakeAlohaApi() : super(baseUrl: 'http://fake/api');

  String statut = 'visage_requis';
  String matricule = 'MAT-001';
  String nom = 'Belmonde';
  String email = 'belmonde@aloha.cm';
  List<PointageItem> historiqueItems = const [];

  @override
  Future<AuthResult> register({
    required String matricule,
    required String nom,
    required String email,
    required String password,
  }) async {
    this.matricule = matricule;
    this.nom = nom;
    this.email = email;
    return AuthResult(
      user: StudentUser(
        matricule: matricule,
        nom: nom,
        email: email,
        statut: statut,
      ),
      token: 'jeton-test',
    );
  }

  @override
  Future<StudentUser> me() async => StudentUser(
    matricule: matricule,
    nom: nom,
    email: email,
    statut: statut,
  );

  @override
  Future<Statistiques> statistiques() async => const Statistiques(
    seancesAttendues: 4,
    presences: 2,
    retards: 0,
    aVerifier: 0,
    refuses: 0,
    absences: 2,
    tauxPresence: 50,
    tauxAbsence: 50,
  );

  @override
  Future<List<PointageItem>> historique() async => historiqueItems;

  @override
  Future<List<Seance>> seancesAujourdhui() async => const [
    Seance(
      creneauId: 1,
      cours: 'Algorithmique',
      debut: '08:00',
      fin: '10:00',
      salle: 'A1',
    ),
  ];

  @override
  Future<StudentUser> enrollFace({
    required List<double> vector,
    required Uint8List photoBytes,
    required String filename,
  }) async => me();

  @override
  Future<void> logout() async {}

  @override
  Future<PointageResult> pointer({
    required String salleQr,
    required double latitude,
    required double longitude,
    required double precisionM,
    required bool positionSimulee,
    required List<double> vecteurVisage,
    required bool vivaciteOk,
  }) async => PointageResult(
    id: 1,
    statut: 'a_l_heure',
    heureArrivee: DateTime(2026, 1, 1, 8, 5),
    cours: 'Algorithmique',
    debut: '08:00',
    fin: '10:00',
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _FakeAlohaApi api;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await AppStorage.instance.load();
    api = _FakeAlohaApi();
    AlohaApi.instance = api;
    UserSession.instance.clear();
  });

  testWidgets('inscription : le compte est créé puis le visage est demandé', (
    tester,
  ) async {
    await tester.pumpWidget(const AlohaApp());

    // Splash
    expect(find.text('aloha'), findsOneWidget);
    await tester.tap(find.text('aloha'));
    await tester.pumpAndSettle();

    // Matricule : parcours « Inscription » clairement affiché.
    expect(find.text('matricule'), findsOneWidget);
    expect(find.text('Inscription'), findsOneWidget);
    expect(find.text('Étape 1 sur 4 • Matricule'), findsOneWidget);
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

    // Mot de passe : inscription via l'API simulée (statut visage_requis).
    expect(find.text('*************'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'secret123');
    await tester.tap(find.byKey(const Key('nextButton')));
    await tester.pumpAndSettle();

    // Le serveur renvoie visage_requis : écran de scan du visage.
    // Sans caméra sur la machine de test : message d'erreur et visuel.
    await tester.pump(const Duration(seconds: 3));
    await tester.pump();
    expect(
      find.text('Caméra indisponible — touchez pour réessayer'),
      findsOneWidget,
    );
    expect(
      find.text(
        'Caméra indisponible : impossible d\'enrôler votre visage. '
        'Touchez l\'écran pour réessayer.',
      ),
      findsOneWidget,
    );
    expect(AppStorage.instance.token, 'jeton-test');
  });

  testWidgets('connexion d\'un compte actif : accueil et détails via l\'API', (
    tester,
  ) async {
    api
      ..statut = 'actif'
      ..matricule = 'MAT-001'
      ..nom = 'Belmonde'
      ..email = 'belmonde@aloha.cm';
    final week = currentWeekDays();
    final indexAutreJour = (todayIndex() + 3) % 7;
    api.historiqueItems = [
      PointageItem(
        id: 7,
        statut: 'a_l_heure',
        date: week[indexAutreJour].date,
        heureArrivee: DateTime(
          week[indexAutreJour].date.year,
          week[indexAutreJour].date.month,
          week[indexAutreJour].date.day,
          8,
          5,
        ),
        cours: 'Histoire',
        debut: '08:00',
        fin: '10:00',
      ),
    ];
    UserSession.instance.setFaceVector(const [0.1, 0.2, 0.3]);
    await AppStorage.instance.saveToken('jeton-test');

    await tester.pumpWidget(const AlohaApp());
    // Le splash recharge le profil (/me) et propose d'ouvrir l'accueil.
    await tester.pumpAndSettle();
    await tester.tap(find.text('aloha'));
    await tester.pumpAndSettle();

    expect(find.text('Historique de Présence'), findsOneWidget);
    expect(find.text('Belmonde'), findsOneWidget);
    expect(find.text('MAT-001 • belmonde@aloha.cm'), findsOneWidget);
    expect(find.text('50%'), findsOneWidget);

    // Détails d'un autre jour : pointages de l'historique.
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.pushNamed('/details', arguments: indexAutreJour);
    await tester.pumpAndSettle();
    expect(find.text('Histoire'), findsOneWidget);
    expect(find.text('Belmonde'), findsOneWidget);
    navigator.pop();
    await tester.pumpAndSettle();

    // Détails d'aujourd'hui : séances du jour.
    navigator.pushNamed('/details', arguments: todayIndex());
    await tester.pumpAndSettle();
    expect(find.text('Algorithmique'), findsOneWidget);
    expect(find.text('08:00 - 10:00 • Non pointé'), findsOneWidget);
    navigator.pop();
    await tester.pumpAndSettle();

    // Le bouton du bas ouvre l'écran de scan du QR code.
    await tester.tap(find.byKey(const Key('scanQrButton')));
    await tester.pumpAndSettle();
    expect(find.text('Scanner un QR code'), findsOneWidget);
  });

  testWidgets('le splash sépare la connexion et l\'inscription', (tester) async {
    api.statut = 'actif';
    await tester.pumpWidget(const AlohaApp());
    expect(find.byKey(const Key('loginButton')), findsOneWidget);
    expect(find.byKey(const Key('registerButton')), findsOneWidget);
    await tester.tap(find.byKey(const Key('loginButton')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('loginMatriculeField')), findsOneWidget);
    expect(find.text('Connexion'), findsOneWidget);
    expect(find.text('Étape 1 sur 2 • Matricule'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'MAT-001');
    await tester.tap(find.byKey(const Key('nextButton')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('loginPasswordField')), findsOneWidget);
    expect(find.text('Étape 2 sur 2 • Mot de passe'), findsOneWidget);

    // Le lien « Pas encore de compte ? S'inscrire » ouvre l'inscription.
    await tester.tap(find.byKey(const Key('switchFlowButton')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('matriculeField')), findsOneWidget);
    expect(find.text('Inscription'), findsOneWidget);
  });

  test('le vecteur du visage est enregistré dans la session', () {
    final image = img.Image(width: 64, height: 64);
    for (var y = 0; y < 64; y++) {
      for (var x = 0; x < 64; x++) {
        image.setPixelRgb(x, y, x * 4, y * 4, 128);
      }
    }
    final vector = faceVectorFromImage(img.encodePng(image));
    expect(vector.length, 256);
    expect(vector.every((v) => v.isFinite), isTrue);

    UserSession.instance.setFaceVector(vector);
    expect(UserSession.instance.faceVector.length, 256);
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

    // Mot de passe trop court : bloqué avant l'appel réseau.
    await tester.enterText(find.byType(TextField), 'court');
    await tester.tap(find.byKey(const Key('nextButton')));
    await tester.pump();
    expect(
      find.text('Le mot de passe doit contenir au moins 8 caractères.'),
      findsOneWidget,
    );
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
