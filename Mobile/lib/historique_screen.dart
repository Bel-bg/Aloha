import 'package:material_ui/material_ui.dart';

class HistoriqueScreen extends StatefulWidget {
  const HistoriqueScreen({super.key});

  @override
  State<HistoriqueScreen> createState() => _HistoriqueScreenState();
}

class _HistoriqueScreenState extends State<HistoriqueScreen> {
  int _selectedDayIndex = 0;

  final List<Map<String, String>> _weekDays = [
    {'num': '22', 'day': 'L'},
    {'num': '23', 'day': 'M'},
    {'num': '24', 'day': 'M'},
    {'num': '25', 'day': 'J'},
    {'num': '26', 'day': 'V'},
    {'num': '27', 'day': 'S'},
    {'num': '28', 'day': 'D'},
  ];

  final List<List<int>> _heatmapData = List.generate(
    7,
    (_) => List.filled(12, 0),
  );

  Color _getGridColor(int status) {
    switch (status) {
      case 1:
        return const Color(0xFF81C784);
      case 2:
        return const Color(0xFFFFD54F);
      case 3:
        return const Color(0xFFE57373);
      default:
        return const Color(0xFFE6E3DC);
    }
  }

  void _openDetailsScreen() {
    Navigator.of(context).pushNamed('/details', arguments: _selectedDayIndex);
  }

  @override
  Widget build(BuildContext context) {
    const primaryDark = Color(0xFF3A4F66);

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 110),
              child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 12),
                const Center(
                  child: Text(
                    'aloha',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w700,
                      fontStyle: FontStyle.italic,
                      color: primaryDark,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 16,
                  width: double.infinity,
                  child: CustomPaint(painter: _WaveLinePainter()),
                ),
                const SizedBox(height: 20),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Élève',
                            style: TextStyle(
                              fontSize: 13,
                              color: Color(0xFF6B7A8C),
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Belmonde',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1E293B),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(
                        width: 54,
                        height: 54,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            const SizedBox(
                              width: 50,
                              height: 50,
                              child: CircularProgressIndicator(
                                value: 0.85,
                                strokeWidth: 4.5,
                                backgroundColor: Color(0xFFD8DEE6),
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  primaryDark,
                                ),
                              ),
                            ),
                            const Text(
                              '85%',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: primaryDark,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // sélecteur de jours
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(_weekDays.length, (index) {
                      final isSelected = index == _selectedDayIndex;
                      return GestureDetector(
                        onTap: () {
                          setState(() => _selectedDayIndex = index);
                          _openDetailsScreen();
                        },
                        child: Container(
                          width: 42,
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? Colors.white
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: isSelected
                                ? [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.05),
                                      blurRadius: 6,
                                      offset: const Offset(0, 2),
                                    ),
                                  ]
                                : null,
                          ),
                          child: Column(
                            children: [
                              Text(
                                _weekDays[index]['day']!,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: isSelected
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                  color: const Color(0xFF64748D),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ),
                ),

                const SizedBox(height: 28),

                // grille historique de présence
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Historique de Présence',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF475569),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Column(
                        children: _heatmapData.map((row) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: row.map((cell) {
                                return Expanded(
                                  child: AspectRatio(
                                    aspectRatio: 1,
                                    child: Container(
                                      margin: const EdgeInsets.symmetric(
                                        horizontal: 2.5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: _getGridColor(cell),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            ),

            //Bouton Central  bas
            Positioned(
              bottom: 24,
              left: 0,
              right: 0,
              child: Center(
                child: GestureDetector(
                  onTap: _openDetailsScreen,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: const Color(0xFF4A607A).withValues(alpha: 0.25),
                      shape: BoxShape.circle,
                    ),
                    child: Container(
                      width: 54,
                      height: 54,
                      decoration: const BoxDecoration(
                        color: Color(0xFF4A607A),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.qr_code_scanner_rounded,
                        color: Colors.white,
                        size: 26,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WaveLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF3A4F66).withValues(alpha: 0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final path = Path()..moveTo(0, size.height / 2);
    const waveWidth = 45.0;

    for (double x = 0; x < size.width; x += waveWidth) {
      path.quadraticBezierTo(
        x + waveWidth / 4,
        0,
        x + waveWidth / 2,
        size.height / 2,
      );

      path.quadraticBezierTo(
        x + (3 * waveWidth) / 4,
        size.height,
        x + waveWidth,
        size.height / 2,
      );
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
