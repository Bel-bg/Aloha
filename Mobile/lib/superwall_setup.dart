import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:superwallkit_flutter/superwallkit_flutter.dart';

import 'core/theme/app_colors.dart';

/// Vrai uniquement quand Superwall a confirmé sa configuration.
final ValueNotifier<bool> _ready = ValueNotifier<bool>(false);

/// Configure Superwall au démarrage de l'application.
///
/// Ne fait rien sur le web, ni sur les plateformes non mobiles, ni sans clé
/// publique `pk_` fournie par `--dart-define-from-file=.env`. Sans clé,
/// l'application reste en accès libre.
void configureSuperwall() {
  if (kIsWeb) {
    return;
  }

  final String key;
  switch (defaultTargetPlatform) {
    case TargetPlatform.iOS:
      key = const String.fromEnvironment('SUPERWALL_IOS_API_KEY');
      break;
    case TargetPlatform.android:
      key = const String.fromEnvironment('SUPERWALL_ANDROID_API_KEY');
      break;
    default:
      return;
  }

  if (key.isEmpty || !key.startsWith('pk_')) {
    return;
  }

  final options = SuperwallOptions();
  if (kDebugMode) {
    options.testModeBehavior = TestModeBehavior.always;
  }

  try {
    Superwall.configure(
      key,
      options: options,
      completion: () async {
        try {
          _ready.value =
              await Superwall.shared.getConfigurationStatus() ==
                  ConfigurationStatus.configured;
        } catch (_) {}
      },
    );
  } catch (_) {
    // Une erreur de démarrage laisse l'application en accès libre.
  }
}

/// Bouton « Upgrade » : ouvre le paywall `campaign_trigger` quand Superwall est
/// prêt. Il ne montre rien tant que la configuration n'est pas confirmée.
class SuperwallUpgradeButton extends StatelessWidget {
  const SuperwallUpgradeButton({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: _ready,
      builder: (context, ready, _) {
        if (!ready) {
          return const SizedBox.shrink();
        }
        return TextButton(
          key: const Key('upgradeButton'),
          onPressed: () async {
            try {
              await Superwall.shared.registerPlacement('campaign_trigger');
            } catch (_) {
              // Paywall indisponible : l'application garde son accès libre.
            }
          },
          style: TextButton.styleFrom(
            foregroundColor: AppColors.cream,
            backgroundColor: AppColors.ink,
            shape: const StadiumBorder(),
          ),
          child: const Text('Upgrade'),
        );
      },
    );
  }
}
