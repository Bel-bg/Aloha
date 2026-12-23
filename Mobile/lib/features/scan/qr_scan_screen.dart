import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../core/api/aloha_api.dart';
import '../../core/api/api_exception.dart';
import '../../core/api/models.dart';
import '../../core/session/auth_guard.dart';
import '../../core/session/user_session.dart';
import '../../core/storage/app_storage.dart';
import '../../core/widgets/aloha_feedback.dart';

/// Scanner le QR code d'une salle puis envoyer le pointage au serveur
/// (`POST /api/pointages`) avec la position GPS de l'appareil.
///
/// Renvoie l'objet [PointageResult] à l'accueil quand le pointage est accepté.
class QrScanScreen extends StatefulWidget {
  const QrScanScreen({super.key});

  @override
  State<QrScanScreen> createState() => _QrScanScreenState();
}

class _QrScanScreenState extends State<QrScanScreen> {
  MobileScannerController? _controller;
  bool _envoi = false;

  /// Le plugin de scan QR n'existe que sur mobile (et macOS).
  static bool get _supported {
    if (kIsWeb) return false;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
        return true;
      default:
        return false;
    }
  }

  @override
  void initState() {
    super.initState();
    if (_supported) {
      _controller = MobileScannerController(
        formats: const [BarcodeFormat.qrCode],
        facing: CameraFacing.back,
      );
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  void _snack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..removeCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 3),
        ),
      );
  }

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_envoi) return;
    String? code;
    for (final barcode in capture.barcodes) {
      final value = barcode.rawValue?.trim();
      if (value != null && value.isNotEmpty) {
        code = value;
        break;
      }
    }
    if (code == null) return;

    final vecteur = UserSession.instance.faceVector.isNotEmpty
        ? UserSession.instance.faceVector
        : AppStorage.instance.faceVectorPour(UserSession.instance.matricule);
    if (vecteur.isEmpty) {
      _snack(
        'Visage non enrôlé sur cet appareil. Reconnectez-vous ou refaites le scan du visage.',
      );
      return;
    }

    setState(() => _envoi = true);
    try {
      final position = await _positionActuelle();
      final result = await AlohaApi.instance.pointer(
        salleQr: code,
        latitude: position.latitude,
        longitude: position.longitude,
        precisionM: position.accuracy,
        positionSimulee: position.isMocked,
        vecteurVisage: vecteur,
        vivaciteOk: true,
      );
      if (!mounted) return;
      Navigator.of(context).pop(result);
    } catch (error) {
      if (mounted) setState(() => _envoi = false);
      if (!mounted) return;
      if (error is ApiException && await gererErreurAuth(context, error)) {
        return;
      }
      _snack(messageErreur(error));
    }
  }

  Future<Position> _positionActuelle() async {
    final serviceOn = await Geolocator.isLocationServiceEnabled();
    if (!serviceOn) {
      throw ApiException(
        message: 'Activez la localisation (GPS) pour pointer votre présence.',
        code: 'GPS_DESACTIVE',
      );
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      throw ApiException(
        message:
            'Autorisez l\'accès à la position pour pointer votre présence.',
        code: 'GPS_REFUSE',
      );
    }
    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scanner un QR code'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: controller == null
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Le scan du QR code est disponible sur Android et iOS.',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : Stack(
              children: [
                MobileScanner(
                  controller: controller,
                  onDetect: _onDetect,
                  errorBuilder: (context, error) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          'Caméra indisponible : ${error.errorCode.name}.',
                          textAlign: TextAlign.center,
                        ),
                      ),
                    );
                  },
                ),
                if (_envoi)
                  const Positioned.fill(
                    child: ColoredBox(
                      color: Color(0x99000000),
                      child: AlohaLoading(
                        label: 'Localisation et envoi du pointage...',
                        color: Colors.white,
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}
