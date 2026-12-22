import 'package:material_ui/material_ui.dart';

class DetailsCoursScreen extends StatefulWidget {
  final int selectedDayIndex;

  const DetailsCoursScreen({super.key, this.selectedDayIndex = 0});

  @override
  State<DetailsCoursScreen> createState() => _DetailsCoursScreenState();
}

class _DetailsCoursScreenState extends State<DetailsCoursScreen> {
  late int _selectedDayIndex;

  final List<Map<String, String>> _weekDays = [
    {'num': '22', 'day': 'L'},
    {'num': '23', 'day': 'M'},
    {'num': '24', 'day': 'M'},
    {'num': '25', 'day': 'J'},
    {'num': '26', 'day': 'V'},
    {'num': '27', 'day': 'S'},
    {'num': '28', 'day': 'D'},
  ];

  final List<Map<String, dynamic>> _courses = [
    {
      'title': 'Algorithmique',
      'subtitle': 'Arrivée : 07h55 • Présent',
      'status': 'present',
    },
    {
      'title': 'Base de données',
      'subtitle': 'Arrivée : 08h14 • Retard',
      'status': 'late',
    },
    {
      'title': 'Programmation Web',
      'subtitle': 'Arrivée : 10h00 • Présent',
      'status': 'present',
    },
    {'title': 'Architecture Réseau', 'subtitle': 'Absent', 'status': 'absent'},
  ];

  @override
  void initState() {
    super.initState();
    _selectedDayIndex = widget.selectedDayIndex;
  }

  @override
  Widget build(BuildContext context) {
    const primaryDark = Color(0xFF3A4F66);

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Column(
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

                // Elève + Mascotte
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
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            border: Border.all(color: primaryDark, width: 2),
                          ),
                          child: const Icon(
                            Icons.sentiment_satisfied_alt,
                            color: primaryDark,
                            size: 32,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Sélecteur de jours
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(_weekDays.length, (index) {
                      final isSelected = index == _selectedDayIndex;
                      return GestureDetector(
                        onTap: () {
                          setState(() => _selectedDayIndex = index);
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
                                _weekDays[index]['num']!,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: isSelected
                                      ? FontWeight.bold
                                      : FontWeight.w500,
                                  color: const Color(0xFF334155),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _weekDays[index]['day']!,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: isSelected
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                  color: const Color(0xFF64748B),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ),
                ),

                const SizedBox(height: 20),

                // Panneau bleu des cours
                Expanded(
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 90),
                    decoration: const BoxDecoration(
                      color: Color(0xFF9AC5EC),
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(28),
                      ),
                    ),
                    child: Column(
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Container(
                            width: 42,
                            height: 4,
                            decoration: BoxDecoration(
                              color: primaryDark.withValues(alpha: 0.5),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Expanded(
                          child: ListView.separated(
                            itemCount: _courses.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 12),
                            itemBuilder: (context, index) {
                              final course = _courses[index];
                              return _CourseCard(
                                title: course['title'],
                                subtitle: course['subtitle'],
                                status: course['status'],
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            // Bouton central bas
            Positioned(
              bottom: 24,
              left: 0,
              right: 0,
              child: Center(
                child: GestureDetector(
                  onTap: () => Navigator.pop(context),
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

class _CourseCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String status;

  const _CourseCard({
    required this.title,
    required this.subtitle,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    IconData icon;
    Color iconColor;
    switch (status) {
      case 'present':
        icon = Icons.check_circle;
        iconColor = const Color(0xFF4CAF50);
        break;
      case 'late':
        icon = Icons.watch_later;
        iconColor = const Color(0xFFFFCA28);
        break;
      default:
        icon = Icons.cancel;
        iconColor = const Color(0xFFEF5350);
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFFB3D4F2),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF6B9AC4), width: 1),
      ),
      child: Row(
        children: [
          Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 24),
          ),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E293B),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 12.5,
                  color: Color(0xFF334155),
                ),
              ),
            ],
          ),
        ],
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
