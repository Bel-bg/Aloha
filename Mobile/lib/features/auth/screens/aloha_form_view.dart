import 'package:material_ui/material_ui.dart';

import '../../../core/api/aloha_api.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/layout/aloha_metrics.dart';
import '../../../core/session/user_session.dart';
import '../../../core/storage/app_storage.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/aloha_screen_shell.dart';
import '../../../core/widgets/arrow_field.dart';
import '../../../core/widgets/mascot.dart';

/// Gabarit commun des écrans de saisie bleus : la mascotte, le champ souligné
/// et le bouton flèche, positionnés comme dans les frames Figma.
class AlohaFormView extends StatefulWidget {
  const AlohaFormView({
    super.key,
    required this.pose,
    required this.hint,
    required this.fieldKey,
    this.nextRoute,
    required this.fontSizeFactor,
    required this.baselineFactor,
    required this.fieldPadX,
    this.keyboardType,
    this.textInputAction = TextInputAction.next,
    this.textCapitalization = TextCapitalization.none,
    this.obscureText = false,
    this.onValidated,
    this.onSubmit,
    this.flowLabel,
    this.stepLabel,
    this.switchText,
    this.switchRoute,
    this.showBack = true,
  });

  final MascotPose pose;
  final String hint;
  final Key fieldKey;

  /// Route ouverte après validation du champ. Nulle quand [onSubmit] gère
  /// elle-même la navigation (inscription, connexion).
  final String? nextRoute;
  final double fontSizeFactor;
  final double baselineFactor;

  /// Décalage horizontal du texte par rapport au début du trait (fraction W).
  final double fieldPadX;
  final TextInputType? keyboardType;
  final TextInputAction textInputAction;
  final TextCapitalization textCapitalization;
  final bool obscureText;

  /// Appelé avec la valeur saisie quand elle est valide, juste avant de
  /// passer à l'écran suivant.
  final void Function(String value)? onValidated;

  /// Appel réseau de l'étape. Renvoie un message d'erreur à afficher, ou
  /// `null` si tout s'est bien passé. La navigation est alors à sa charge.
  final Future<String?> Function(String value, BuildContext context)? onSubmit;

  /// Nom du parcours affiché sous le champ : « Inscription » ou « Connexion ».
  final String? flowLabel;

  /// Étape en cours dans le parcours, par exemple « Étape 1 sur 4 • Matricule ».
  final String? stepLabel;

  /// Lien vers l'autre parcours : « Déjà un compte ? Se connecter ».
  final String? switchText;
  final String? switchRoute;

  /// Affiche la flèche de retour en haut à gauche.
  final bool showBack;

  @override
  State<AlohaFormView> createState() => _AlohaFormViewState();
}

class _AlohaFormViewState extends State<AlohaFormView> {
  final _controller = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Contrôle la saisie avant de passer à l'écran suivant : un champ vide ou
  /// une adresse e-mail invalide bloque la navigation.
  String? _validate(String value) {
    final text = value.trim();
    if (text.isEmpty) return 'Champ obligatoire';
    if (widget.keyboardType == TextInputType.emailAddress &&
        !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(text)) {
      return 'E-mail invalide';
    }
    return null;
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
      ..removeCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.ink,
          duration: const Duration(seconds: 3),
        ),
      );
  }

  Future<void> _next() async {
    if (_busy) return;
    final error = _validate(_controller.text);
    if (error != null) {
      _showError(error);
      return;
    }

    final value = _controller.text.trim();

    if (widget.onSubmit != null) {
      setState(() => _busy = true);
      String? serverError;
      try {
        serverError = await widget.onSubmit!(value, context);
      } on ApiException catch (e) {
        serverError = e.userMessage;
      } catch (_) {
        serverError = 'Une erreur est survenue. Réessayez.';
      }
      if (!mounted) return;
      setState(() => _busy = false);
      if (serverError != null) {
        _showError(serverError);
        return;
      }
    }

    widget.onValidated?.call(value);

    final route = widget.nextRoute;
    if (route != null && mounted) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      Navigator.of(context).pushNamed(route);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlohaScreenShell(
      builder: (context, canvas) {
        final w = canvas.width;
        final h = canvas.height;
        final fontSize = w * widget.fontSizeFactor;
        final style = TextStyle(
          fontFamily: 'Pangolin',
          fontSize: fontSize,
          height: 1.0,
          color: AppColors.ink,
        );
        final thickness = w * AlohaMetrics.underlineThickness;
        final button = w * AlohaMetrics.arrowDiameter;
        final underlineLeft = w * AlohaMetrics.fieldLeft;
        final fieldLeft = underlineLeft + w * widget.fieldPadX;
        final fieldRight =
            w * AlohaMetrics.arrowCenterX - button / 2 - w * 0.015;
        final fieldTop =
            h * widget.baselineFactor -
            AlohaMetrics.pangolinBaselineRatio * fontSize;

        return Stack(
          children: [
            alohaSquare(
              canvas: canvas,
              widthFactor: AlohaMetrics.mascotFrameWidth,
              topFactor: AlohaMetrics.formMascotTop,
              child: Mascot(pose: widget.pose),
            ),
            // Trait de soulignement du champ.
            Positioned(
              key: const Key('fieldUnderline'),
              left: underlineLeft,
              width: w * AlohaMetrics.fieldRight - underlineLeft,
              top: h * AlohaMetrics.underlineCenterY - thickness / 2,
              height: thickness,
              child: const ColoredBox(color: AppColors.ink),
            ),
            // Saisie, calée sur la ligne de base du champ.
            Positioned(
              left: fieldLeft,
              top: fieldTop,
              width: (fieldRight - fieldLeft).clamp(0.0, w),
              child: AlohaInput(
                key: widget.fieldKey,
                controller: _controller,
                hint: widget.hint,
                style: style,
                obscureText: widget.obscureText,
                keyboardType: widget.keyboardType,
                textInputAction: widget.textInputAction,
                textCapitalization: widget.textCapitalization,
                enabled: !_busy,
                onSubmitted: _next,
              ),
            ),
            // Bouton flèche, posé sur le trait.
            Positioned(
              left: w * AlohaMetrics.arrowCenterX - button / 2,
              top: h * AlohaMetrics.arrowCenterY - button / 2,
              width: button,
              height: button,
              child: ArrowCircleButton(
                diameter: button,
                onTap: _next,
                loading: _busy,
              ),
            ),
            if (widget.showBack)
              Positioned(
                left: w * 0.015,
                top: h * 0.012,
                child: IconButton(
                  key: const Key('backButton'),
                  tooltip: 'Retour',
                  padding: EdgeInsets.zero,
                  constraints: BoxConstraints.tightFor(
                    width: w * 0.12,
                    height: w * 0.12,
                  ),
                  onPressed: _busy
                      ? null
                      : () => Navigator.of(context).maybePop(),
                  icon: Icon(
                    Icons.arrow_back_rounded,
                    color: AppColors.ink,
                    size: w * 0.075,
                  ),
                ),
              ),
            // Parcours en cours : inscription ou connexion, étape et lien vers
            // l'autre parcours.
            if (widget.flowLabel != null)
              Positioned(
                left: w * 0.06,
                right: w * 0.06,
                top: h * 0.69,
                child: Column(
                  children: [
                    Text(
                      widget.flowLabel!,
                      key: const Key('flowTitle'),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Pangolin',
                        fontSize: w * 0.068,
                        height: 1.0,
                        color: AppColors.ink,
                      ),
                    ),
                    if (widget.stepLabel != null) ...[
                      SizedBox(height: h * 0.01),
                      Text(
                        widget.stepLabel!,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'Pangolin',
                          fontSize: w * 0.038,
                          color: AppColors.ink.withValues(alpha: 0.75),
                        ),
                      ),
                    ],
                    if (widget.switchText != null &&
                        widget.switchRoute != null) ...[
                      SizedBox(height: h * 0.012),
                      TextButton(
                        key: const Key('switchFlowButton'),
                        onPressed: _busy
                            ? null
                            : () {
                                ScaffoldMessenger.of(
                                  context,
                                ).hideCurrentSnackBar();
                                Navigator.of(
                                  context,
                                ).pushNamed(widget.switchRoute!);
                              },
                        child: Text(
                          widget.switchText!,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'Pangolin',
                            fontSize: w * 0.036,
                            color: AppColors.ink,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Écran « getMat » : saisie du matricule.
class MatriculeScreen extends StatelessWidget {
  const MatriculeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AlohaFormView(
      pose: MascotPose.jump,
      hint: 'matricule',
      fieldKey: Key('matriculeField'),
      nextRoute: '/nom',
      fontSizeFactor: AlohaMetrics.fieldFontSize,
      baselineFactor: AlohaMetrics.fieldBaselineY,
      fieldPadX: AlohaMetrics.fieldPadX,
      onValidated: saveMatricule,
      flowLabel: 'Inscription',
      stepLabel: 'Étape 1 sur 4 • Matricule',
      switchText: 'Déjà un compte ? Se connecter',
      switchRoute: '/connexion',
    );
  }
}

/// Écran « getName » : saisie du nom.
class NomScreen extends StatelessWidget {
  const NomScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AlohaFormView(
      pose: MascotPose.jump,
      hint: 'entrer votre nom',
      fieldKey: Key('nomField'),
      nextRoute: '/email',
      fontSizeFactor: AlohaMetrics.fieldFontSize,
      baselineFactor: AlohaMetrics.fieldBaselineY,
      fieldPadX: AlohaMetrics.fieldPadX,
      textCapitalization: TextCapitalization.words,
      onValidated: saveNom,
      flowLabel: 'Inscription',
      stepLabel: 'Étape 2 sur 4 • Nom',
      switchText: 'Déjà un compte ? Se connecter',
      switchRoute: '/connexion',
    );
  }
}

/// Écran « getMail » : saisie de l'adresse e-mail.
class EmailScreen extends StatelessWidget {
  const EmailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AlohaFormView(
      pose: MascotPose.jump,
      hint: 'exemple@gmail.com',
      fieldKey: Key('emailField'),
      nextRoute: '/mot-de-passe',
      fontSizeFactor: AlohaMetrics.emailFontSize,
      baselineFactor: AlohaMetrics.emailBaselineY,
      fieldPadX: AlohaMetrics.fieldPadX,
      keyboardType: TextInputType.emailAddress,
      onValidated: saveEmail,
      flowLabel: 'Inscription',
      stepLabel: 'Étape 3 sur 4 • E-mail',
      switchText: 'Déjà un compte ? Se connecter',
      switchRoute: '/connexion',
    );
  }
}

/// Écran « getPassword » : mot de passe, puis activation du compte importé
/// via `POST /api/register`.
class PasswordScreen extends StatelessWidget {
  const PasswordScreen({super.key});

  Future<String?> _inscrire(String password, BuildContext context) async {
    if (password.length < 8) {
      return 'Le mot de passe doit contenir au moins 8 caractères.';
    }
    final session = UserSession.instance;
    final result = await AlohaApi.instance.register(
      matricule: session.matricule,
      nom: session.nom,
      email: session.email,
      password: password,
    );
    await AppStorage.instance.saveToken(result.token);
    session.applyUser(result.user);
    if (context.mounted) {
      Navigator.of(
        context,
      ).pushNamedAndRemoveUntil(session.routeApresConnexion, (route) => false);
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return AlohaFormView(
      pose: MascotPose.shy,
      hint: '*************',
      fieldKey: const Key('passwordField'),
      fontSizeFactor: AlohaMetrics.passwordFontSize,
      baselineFactor: AlohaMetrics.passwordBaselineY,
      fieldPadX: AlohaMetrics.passwordPadX,
      obscureText: true,
      textInputAction: TextInputAction.done,
      onSubmit: _inscrire,
      flowLabel: 'Inscription',
      stepLabel: 'Étape 4 sur 4 • Mot de passe',
      switchText: 'Déjà un compte ? Se connecter',
      switchRoute: '/connexion',
    );
  }
}
