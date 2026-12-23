import 'dart:async';

import 'package:camera/camera.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/api/aloha_api.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/face/face_vector.dart';
import '../../../core/layout/aloha_metrics.dart';
import '../../../core/session/user_session.dart';
import '../../../core/storage/app_storage.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/aloha_screen_shell.dart';

/// Écran « getFace » : caméra (ou visuel de remplacement), autorisation,
/// capture du visage puis enrôlement via `POST /api/me/visage`.
class FaceScanScreen extends StatefulWidget {
  const FaceScanScreen({super.key});

  @override
  State<FaceScanScreen> createState() => _FaceScanScreenState();
}

class _FaceScanScreenState extends State<FaceScanScreen> {
  static const _scanDuration = Duration(milliseconds: 2600);

  Timer? _timer;
  CameraController? _controller;
  bool _navigated = false;
  bool _enrolement = false;
  bool _cameraEnAttente = true;
  int _tentativesCamera = 0;

  @override
  void initState() {
    super.initState();
    _startCamera();
    _timer = Timer(_scanDuration, _next);
  }

  /// Ouvre la caméra frontale. L'initialisation demande l'autorisation
  /// d'accès à la caméra à l'utilisateur. Si elle est refusée ou si la
  /// plateforme n'a pas de caméra, on garde le visuel de remplacement.
  Future<void> _startCamera() async {
    try {
      // Délai maximal : une caméra qui ne répond pas ne doit pas bloquer
      // l'écran indéfiniment.
      final cameras = await availableCameras().timeout(
        const Duration(seconds: 5),
      );
      if (cameras.isEmpty) return;
      final front = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );
      final controller = CameraController(
        front,
        ResolutionPreset.low,
        enableAudio: false,
      );
      await controller.initialize().timeout(const Duration(seconds: 5));
      if (!mounted) {
        await controller.dispose();
        return;
      }
      if (mounted) setState(() => _controller = controller);
    } catch (_) {
      // Permission refusée ou caméra indisponible : visuel de remplacement.
    } finally {
      if (mounted) setState(() => _cameraEnAttente = false);
    }
  }

  Future<void> _next() async {
    if (_navigated || !mounted) return;

    final controller = _controller;
    // La caméra peut mettre un peu de temps à s'ouvrir : on attend encore
    // un peu avant de déclarer la caméra indisponible.
    if (controller == null && _cameraEnAttente && _tentativesCamera < 30) {
      _tentativesCamera++;
      _timer?.cancel();
      _timer = Timer(const Duration(milliseconds: 300), _next);
      return;
    }
    if (controller == null || !controller.value.isInitialized) {
      _showError(
        "Caméra indisponible : impossible d'enrôler votre visage. "
        "Touchez l'écran pour réessayer.",
      );
      return;
    }

    _navigated = true;
    _timer?.cancel();
    setState(() => _enrolement = true);

    try {
      final picture = await controller.takePicture();
      final bytes = await picture.readAsBytes();
      final vector = faceVectorFromImage(bytes);
      if (vector.isEmpty) {
        throw ApiException(
          message: 'La photo du visage est illisible. Réessayez.',
        );
      }

      final user = await AlohaApi.instance.enrollFace(
        vector: vector,
        photoBytes: bytes,
        filename: picture.name,
      );
      await AppStorage.instance.saveFaceVector(
        vector,
        matricule: user.matricule,
      );
      UserSession.instance
        ..setFaceVector(vector)
        ..applyUser(user);

      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed('/compte');
    } catch (error) {
      _navigated = false;
      if (mounted) setState(() => _enrolement = false);
      _showError(messageErreur(error));
    }
  }

  void _showError(String message) {
    if (!mounted) return;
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

  @override
  void dispose() {
    _timer?.cancel();
    _controller?.dispose();
    super.dispose();
  }

  Widget _preview(double width, double height) {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) {
      return Image.asset(
        'assets/images/face_scan.png',
        fit: BoxFit.fill,
        filterQuality: FilterQuality.medium,
        excludeFromSemantics: true,
      );
    }
    final preview = controller.value.previewSize;
    return ClipRect(
      child: FittedBox(
        fit: BoxFit.cover,
        child: SizedBox(
          width: preview?.height ?? width,
          height: preview?.width ?? height,
          child: CameraPreview(controller),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasCamera = _controller?.value.isInitialized ?? false;
    return AlohaScreenShell(
      onTap: _next,
      builder: (context, canvas) {
        final w = canvas.width;
        final h = canvas.height;
        final textSize = w * AlohaMetrics.scanTextFontSize;
        final textTop =
            h * AlohaMetrics.scanTextBaselineY -
            AlohaMetrics.pangolinBaselineRatio * textSize;
        final imageWidth = w * AlohaMetrics.scanImageWidth;
        final imageHeight = imageWidth / AlohaMetrics.scanImageAspect;

        final String label;
        if (_enrolement) {
          label = 'Enrôlement en cours...';
        } else if (hasCamera) {
          label = 'Scanne en cours...';
        } else if (_cameraEnAttente) {
          label = 'Préparation de la caméra...';
        } else {
          label = 'Caméra indisponible — touchez pour réessayer';
        }

        return Stack(
          children: [
            Positioned(
              left: 0,
              top: h * AlohaMetrics.scanImageTop,
              width: imageWidth,
              height: imageHeight,
              child: _preview(imageWidth, imageHeight),
            ),
            Positioned(
              left: 0,
              right: 0,
              top: textTop,
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Pangolin',
                  fontSize: textSize,
                  height: 1.0,
                  color: AppColors.scanText,
                ),
              ),
            ),
            if (_enrolement || _cameraEnAttente)
              Positioned(
                left: 0,
                right: 0,
                top: textTop + textSize * 1.7,
                child: const Center(
                  child: SizedBox(
                    width: 26,
                    height: 26,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: AppColors.ink,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
