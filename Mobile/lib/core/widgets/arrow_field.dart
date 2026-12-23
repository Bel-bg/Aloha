import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Saisie de texte de la maquette : police Pangolin, sans cadre ni fond,
/// calée sur la ligne de base du champ.
class AlohaInput extends StatelessWidget {
  const AlohaInput({
    super.key,
    required this.controller,
    required this.hint,
    required this.style,
    required this.onSubmitted,
    this.obscureText = false,
    this.enabled = true,
    this.keyboardType,
    this.textInputAction = TextInputAction.next,
    this.textCapitalization = TextCapitalization.none,
  });

  final TextEditingController controller;
  final String hint;
  final TextStyle style;
  final VoidCallback onSubmitted;
  final bool obscureText;

  /// Faux pendant un appel réseau : la saisie est bloquée.
  final bool enabled;
  final TextInputType? keyboardType;
  final TextInputAction textInputAction;
  final TextCapitalization textCapitalization;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      enabled: enabled,
      obscureText: obscureText,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      textCapitalization: textCapitalization,
      autocorrect: !obscureText,
      enableSuggestions: !obscureText,
      maxLines: 1,
      cursorColor: AppColors.ink,
      cursorWidth: 2,
      style: style,
      onSubmitted: (_) => onSubmitted(),
      decoration: InputDecoration(
        isCollapsed: true,
        isDense: true,
        filled: false,
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        contentPadding: EdgeInsets.zero,
        hintText: hint,
        hintStyle: style,
      ),
    );
  }
}

/// Bouton rond bleu encre avec une flèche crème, à droite du trait de champ.
class ArrowCircleButton extends StatelessWidget {
  const ArrowCircleButton({
    super.key,
    required this.diameter,
    required this.onTap,
    this.loading = false,
  });

  final double diameter;
  final VoidCallback? onTap;

  /// Vrai pendant un appel réseau : la flèche laisse place à un indicateur et
  /// le bouton n'est plus cliquable.
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: loading ? 'Chargement' : 'Suivant',
      child: SizedBox(
        width: diameter,
        height: diameter,
        child: Material(
          color: AppColors.ink,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: const Key('nextButton'),
            customBorder: const CircleBorder(),
            onTap: loading ? null : onTap,
            child: Center(
              child: loading
                  ? SizedBox(
                      width: diameter * 0.45,
                      height: diameter * 0.45,
                      child: const CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: AppColors.cream,
                      ),
                    )
                  : Transform.translate(
                      offset: Offset(diameter * 0.010, -diameter * 0.006),
                      child: SizedBox(
                        width: diameter * 0.634,
                        height: diameter * 0.380,
                        child: const CustomPaint(painter: _ArrowPainter()),
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ArrowPainter extends CustomPainter {
  const _ArrowPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    // Épaisseur du trait : ≈ 6 % du diamètre du cercle (soit ≈ 9,5 % de la
    // largeur de la flèche).
    final thickness = w * 0.0946;
    final paint = Paint()
      ..color = AppColors.cream
      ..style = PaintingStyle.stroke
      ..strokeWidth = thickness
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final tipX = w - thickness / 2;
    final cy = h / 2;
    final headBack = tipX - w * 0.347;
    final path = Path()
      ..moveTo(thickness / 2, cy)
      ..lineTo(tipX, cy)
      ..moveTo(headBack, thickness / 2)
      ..lineTo(tipX, cy)
      ..lineTo(headBack, h - thickness / 2);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _ArrowPainter oldDelegate) => false;
}
