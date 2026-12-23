import 'package:material_ui/material_ui.dart';

import 'core/api/aloha_api.dart';
import 'core/api/api_exception.dart';
import 'core/api/models.dart';
import 'core/attendance/attendance_week.dart';
import 'core/session/auth_guard.dart';
import 'core/session/user_session.dart';
import 'core/widgets/aloha_feedback.dart';

/// Détails des cours d'un jour : les séances du jour (`GET /api/seances/
/// aujourdhui`) ou les pointages de l'historique (`GET /api/me/historique`).
class DetailsCoursScreen extends StatefulWidget {
  final int selectedDayIndex;

  const DetailsCoursScreen({super.key, this.selectedDayIndex = 0});

  @override
  State<DetailsCoursScreen> createState() => _DetailsCoursScreenState();
}

class _DetailsCoursScreenState extends State<DetailsCoursScreen> {
  late int _selectedDayIndex;
  late final List<AttendanceDay> _weekDays = currentWeekDays();

  bool _chargement = true;
  String? _erreur;
  List<_LigneCours> _cours = const [];

  @override
  void initState() {
    super.initState();
    _selectedDayIndex = widget.selectedDayIndex;
    _charger();
  }

  static bool _memeJour(DateTime? a, DateTime b) =>
      a != null && a.year == b.year && a.month == b.month && a.day == b.day;

  Future<void> _charger() async {
    if (!mounted) return;
    setState(() {
      _chargement = true;
      _erreur = null;
    });
    final date = _weekDays[_selectedDayIndex].date;
    final estAujourdhui = _memeJour(DateTime.now(), date);

    try {
      final lignes = <_LigneCours>[];
      if (estAujourdhui) {
        final seances = await AlohaApi.instance.seancesAujourdhui();
        for (final s in seances) {
          final statut = s.pointageStatut;
          final heure = s.pointageHeure != null
              ? DateTime.tryParse(s.pointageHeure!)?.toLocal()
              : null;
          final String sousTitre;
          if (statut == null) {
            sousTitre = '${s.debut} - ${s.fin} • Non pointé';
          } else {
            final h = heure == null
                ? ''
                : ' ${heure.hour.toString().padLeft(2, '0')}:${heure.minute.toString().padLeft(2, '0')}';
            sousTitre = 'Arrivée :$h • ${libelleStatut(statut)}';
          }
          lignes.add(
            _LigneCours(
              title: s.cours,
              subtitle: sousTitre,
              status: _statutCarte(statut),
            ),
          );
        }
      } else {
        final historique = await AlohaApi.instance.historique();
        for (final p in historique.where((p) => _memeJour(p.date, date))) {
          lignes.add(
            _LigneCours(
              title: p.cours,
              subtitle: 'Arrivée : ${p.heureArriveeLabel} • ${libelleStatut(p.statut)}',
              status: _statutCarte(p.statut),
            ),
          );
        }
      }
      if (!mounted) return;
      setState(() {
        _cours = lignes;
        _chargement = false;
      });
    } catch (error) {
      if (!mounted) return;
      if (error is ApiException && await gererErreurAuth(context, error)) {
        return;
      }
      if (!mounted) return;
      setState(() {
        _erreur = messageErreur(error);
        _chargement = false;
      });
    }
  }

  String _statutCarte(String? statut) {
    switch (statut) {
      case 'a_l_heure':
        return 'present';
      case 'en_retard':
      case 'a_verifier':
        return 'late';
      default:
        return 'absent';
    }
  }

  @override
  Widget build(BuildContext context) {
    const primaryDark = Color(0xFF3A4F66);
    final session = UserSession.instance;
    final name = session.nom.isEmpty ? '—' : session.nom;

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

                // Élève + retour
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Élève',
                            style: TextStyle(
                              fontSize: 13,
                              color: Color(0xFF6B7A8C),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            name,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1E293B),
                            ),
                          ),
                          if (session.matricule.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(
                              session.matricule,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ],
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
                          _charger();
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
                                      color: Colors.black.withValues(
                                        alpha: 0.05,
                                      ),
                                      blurRadius: 6,
                                      offset: const Offset(0, 2),
                                    ),
                                  ]
                                : null,
                          ),
                          child: Column(
                            children: [
                              Text(
                                _weekDays[index].number,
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
                                _weekDays[index].label,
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
                        Expanded(child: _contenu()),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            // Bouton central bas : retour à l'accueil.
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

  Widget _contenu() {
    if (_chargement) {
      return const AlohaLoading(
        label: 'Chargement des cours...',
        color: Color(0xFF3A4F66),
      );
    }
    if (_erreur != null) {
      return AlohaErrorView(
        message: _erreur!,
        onRetry: _charger,
        retryKey: const Key('retryDetailsButton'),
        color: const Color(0xFF1E293B),
      );
    }
    if (_cours.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.event_busy_rounded, size: 36, color: Color(0xFF3A4F66)),
            SizedBox(height: 8),
            Text(
              'Aucun cours ce jour.',
              style: TextStyle(fontSize: 14, color: Color(0xFF334155)),
            ),
          ],
        ),
      );
    }
    return ListView.separated(
      itemCount: _cours.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final course = _cours[index];
        return _CourseCard(
          title: course.title,
          subtitle: course.subtitle,
          status: course.status,
        );
      },
    );
  }
}

class _LigneCours {
  const _LigneCours({
    required this.title,
    required this.subtitle,
    required this.status,
  });

  final String title;
  final String subtitle;
  final String status;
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
          Expanded(
            child: Column(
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
