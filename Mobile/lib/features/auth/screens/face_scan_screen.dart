import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../core/layout/aloha_metrics.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/aloha_screen_shell.dart';

/// Écran « getFace » : visage dans le cercle pointillé et texte de scan.
class FaceScanScreen extends StatefulWidget {
  const FaceScanScreen({super.key});

  @override
  State<FaceScanScreen> createState() => _FaceScanScreenState();
}

class _FaceScanScreenState extends State<FaceScanScreen> {
  static const _scanDuration = Duration(milliseconds: 2600);

  Timer? _timer;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer(_scanDuration, _next);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _next() {
    if (_navigated || !mounted) return;
    _navigated = true;
    _timer?.cancel();
    Navigator.of(context).pushReplacementNamed('/compte');
  }

  @override
  Widget build(BuildContext context) {
    return AlohaScreenShell(
      onTap: _next,
      builder: (context, canvas) {
        final w = canvas.width;
        final h = canvas.height;
        final textSize = w * AlohaMetrics.scanTextFontSize;
        final textTop =
            h * AlohaMetrics.scanTextBaselineY -
            AlohaMetrics.pangolinBaselineRatio * textSize;

        return Stack(
          children: [
            Positioned(
              left: 0,
              top: h * AlohaMetrics.scanImageTop,
              width: w * AlohaMetrics.scanImageWidth,
              height: w * AlohaMetrics.scanImageWidth / AlohaMetrics.scanImageAspect,
              child: Image.asset(
                'assets/images/face_scan.png',
                fit: BoxFit.fill,
                filterQuality: FilterQuality.medium,
                excludeFromSemantics: true,
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              top: textTop,
              child: Text(
                'Scanne en cours...',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Pangolin',
                  fontSize: textSize,
                  height: 1.0,
                  color: AppColors.scanText,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
