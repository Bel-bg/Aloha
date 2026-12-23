import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;

/// Côté du vecteur de visage : 16 × 16 = 256 valeurs.
const int kFaceVectorSide = 16;

/// Transforme une photo en signature vectorielle légère du visage.
///
/// L'image est réduite à 16 × 16 pixels, convertie en luminance puis centrée
/// et normalisée. Le résultat est une liste de 256 nombres (norme 1), assez
/// petite pour être envoyée plus tard à un backend de reconnaissance.
List<double> faceVectorFromImage(Uint8List bytes) {
  final decoded = img.decodeImage(bytes);
  if (decoded == null) return const <double>[];

  final small = img.copyResize(
    decoded,
    width: kFaceVectorSide,
    height: kFaceVectorSide,
    interpolation: img.Interpolation.average,
  );

  final luminance = <double>[];
  for (final pixel in small) {
    luminance.add(
      (0.299 * pixel.r + 0.587 * pixel.g + 0.114 * pixel.b) / 255.0,
    );
  }

  final mean =
      luminance.reduce((a, b) => a + b) / luminance.length;
  final centered = luminance.map((v) => v - mean).toList();

  var sumSquares = 0.0;
  for (final v in centered) {
    sumSquares += v * v;
  }
  final norm = math.sqrt(sumSquares);
  if (norm == 0) return centered;

  return centered.map((v) => v / norm).toList();
}
