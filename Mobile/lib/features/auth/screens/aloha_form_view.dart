import 'package:material_ui/material_ui.dart';

import '../../../core/layout/aloha_metrics.dart';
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
    required this.nextRoute,
    required this.fontSizeFactor,
    required this.baselineFactor,
    required this.fieldPadX,
    this.keyboardType,
    this.textInputAction = TextInputAction.next,
    this.textCapitalization = TextCapitalization.none,
    this.obscureText = false,
  });

  final MascotPose pose;
  final String hint;
  final Key fieldKey;
  final String nextRoute;
  final double fontSizeFactor;
  final double baselineFactor;

  /// Décalage horizontal du texte par rapport au début du trait (fraction W).
  final double fieldPadX;
  final TextInputType? keyboardType;
  final TextInputAction textInputAction;
  final TextCapitalization textCapitalization;
  final bool obscureText;

  @override
  State<AlohaFormView> createState() => _AlohaFormViewState();
}

class _AlohaFormViewState extends State<AlohaFormView> {
  final _controller = TextEditingController();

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

  void _next() {
    final error = _validate(_controller.text);
    if (error != null) {
      ScaffoldMessenger.of(context)
        ..removeCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(error),
            behavior: SnackBarBehavior.floating,
            backgroundColor: AppColors.ink,
            duration: const Duration(seconds: 2),
          ),
        );
      return;
    }
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    Navigator.of(context).pushNamed(widget.nextRoute);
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
        final fieldRight = w * AlohaMetrics.arrowCenterX - button / 2 - w * 0.015;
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
                onSubmitted: _next,
              ),
            ),
            // Bouton flèche, posé sur le trait.
            Positioned(
              left: w * AlohaMetrics.arrowCenterX - button / 2,
              top: h * AlohaMetrics.arrowCenterY - button / 2,
              width: button,
              height: button,
              child: ArrowCircleButton(diameter: button, onTap: _next),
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
    );
  }
}

/// Écran « getPassword » : saisie du mot de passe.
class PasswordScreen extends StatelessWidget {
  const PasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AlohaFormView(
      pose: MascotPose.shy,
      hint: '*************',
      fieldKey: Key('passwordField'),
      nextRoute: '/scan',
      fontSizeFactor: AlohaMetrics.passwordFontSize,
      baselineFactor: AlohaMetrics.passwordBaselineY,
      fieldPadX: AlohaMetrics.passwordPadX,
      obscureText: true,
      textInputAction: TextInputAction.done,
    );
  }
}
