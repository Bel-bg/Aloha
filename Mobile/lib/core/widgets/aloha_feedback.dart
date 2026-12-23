import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Indicateur de chargement centré, avec un libellé facultatif.
///
/// À utiliser pour tout état de chargement plein écran ou d'une zone :
/// même taille, même couleur et même texte partout dans l'app.
class AlohaLoading extends StatelessWidget {
  const AlohaLoading({
    super.key,
    this.label,
    this.color = AppColors.ink,
    this.size = 28,
  });

  final String? label;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: size,
            height: size,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: color,
              backgroundColor: color.withValues(alpha: 0.15),
            ),
          ),
          if (label != null) ...[
            const SizedBox(height: 12),
            Text(
              label!,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Pangolin',
                fontSize: 14,
                color: color.withValues(alpha: 0.85),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// État d'erreur : message lisible et bouton « Réessayer ».
class AlohaErrorView extends StatelessWidget {
  const AlohaErrorView({
    super.key,
    required this.message,
    required this.onRetry,
    this.retryKey,
    this.color = AppColors.ink,
  });

  final String message;
  final VoidCallback onRetry;
  final Key? retryKey;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off_rounded, size: 40, color: color.withValues(alpha: 0.6)),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: color),
            ),
            const SizedBox(height: 8),
            TextButton.icon(
              key: retryKey,
              onPressed: onRetry,
              icon: Icon(Icons.refresh_rounded, size: 18, color: color),
              label: Text(
                'Réessayer',
                style: TextStyle(
                  fontFamily: 'Pangolin',
                  fontSize: 15,
                  color: color,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Bloc gris qui pulse doucement : remplace le contenu pendant le premier
/// chargement au lieu d'afficher des valeurs vides ou fausses.
class AlohaSkeleton extends StatefulWidget {
  const AlohaSkeleton({
    super.key,
    this.width,
    this.height = 14,
    this.radius = 8,
    this.color = const Color(0xFFD8DEE6),
  });

  final double? width;
  final double height;
  final double radius;
  final Color color;

  @override
  State<AlohaSkeleton> createState() => _AlohaSkeletonState();
}

class _AlohaSkeletonState extends State<AlohaSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return Opacity(
            opacity: 0.45 + 0.45 * _controller.value,
            child: Container(
              width: widget.width ?? double.infinity,
              height: widget.height,
              decoration: BoxDecoration(
                color: widget.color,
                borderRadius: BorderRadius.circular(widget.radius),
              ),
            ),
          );
        },
      ),
    );
  }
}
