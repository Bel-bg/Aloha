import 'package:material_ui/material_ui.dart';

import 'core/theme/app_theme.dart';
import 'features/auth/screens/account_success_screen.dart';
import 'features/auth/screens/aloha_form_view.dart';
import 'features/auth/screens/face_scan_screen.dart';
import 'features/auth/screens/splash_screen.dart';
import 'details_cours_screen.dart';
import 'historique_screen.dart';

class AlohaApp extends StatelessWidget {
  const AlohaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Aloha',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      initialRoute: '/',
      routes: {
        '/': (_) => const SplashScreen(),
        '/matricule': (_) => const MatriculeScreen(),
        '/nom': (_) => const NomScreen(),
        '/email': (_) => const EmailScreen(),
        '/mot-de-passe': (_) => const PasswordScreen(),
        '/scan': (_) => const FaceScanScreen(),
        '/compte': (_) => const AccountSuccessScreen(),
        '/accueil': (_) => const HistoriqueScreen(),
        '/details': (context) {
          final arg = ModalRoute.of(context)?.settings.arguments;
          return DetailsCoursScreen(
            selectedDayIndex: arg is int ? arg : 0,
          );
        },
      },
    );
  }
}
