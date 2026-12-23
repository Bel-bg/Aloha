import 'package:material_ui/material_ui.dart';

import 'core/api/aloha_api.dart';
import 'core/api/api_exception.dart';
import 'core/api/models.dart';
import 'core/attendance/attendance_week.dart';
import 'core/session/auth_guard.dart';
import 'core/session/user_session.dart';
import 'core/theme/app_colors.dart';
import 'core/widgets/aloha_feedback.dart';

class HistoriqueScreen extends StatefulWidget {
  const HistoriqueScreen({super.key});

  @override
  State<HistoriqueScreen> createState() => _HistoriqueScreenState();
}

class _HistoriqueScreenState extends State<HistoriqueScreen> {
  static const _primaryDark = Color(0xFF3A4F66);

  late int _selectedDayIndex = todayIndex();
  bool _chargement = true;
  String? _erreur;
  Statistiques? _stats;
  List<PointageItem> _historique = const <PointageItem>[];

  /// Vrai quand les données ont déjà été chargées au moins une fois : les
  /// rafraîchissements suivants gardent le contenu affiché.
  bool get _aDesDonnees => _stats != null;

  @override
  void initState() {
    super.initState();
    _charger();
  }

  Future<void> _charger() async {
    if (!mounted) return;
    setState(() {
      _chargement = true;
      _erreur = null;
    });
    try {
      final resultats = await Future.wait<Object>([
        AlohaApi.instance.me(),
        AlohaApi.instance.statistiques(),
        AlohaApi.instance.historique(),
      ]);
      if (!mounted) return;
      UserSession.instance.applyUser(resultats[0] as StudentUser);
      setState(() {
        _stats = resultats[1] as Statistiques;
        _historique = resultats[2] as List<PointageItem>;
        _chargement = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      if (await gererErreurAuth(context, e)) return;
      if (mounted) {
        setState(() {
          _erreur = e.userMessage;
          _chargement = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _erreur = 'Impossible de charger vos données. Réessayez.';
          _chargement = false;
        });
      }
    }
  }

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

  static bool _memeJour(DateTime? a, DateTime b) =>
      a != null && a.year == b.year && a.month == b.month && a.day == b.day;

  bool _present(DateTime day) => _historique.any(
    (p) =>
        _memeJour(p.date, day) &&
        const ['a_l_heure', 'en_retard', 'a_verifier'].contains(p.statut),
  );

  /// Grille d'historique : la première ligne représente la semaine en cours.
  /// Une case est verte les jours où une présence a été pointée.
  List<List<int>> _buildHeatmap(List<AttendanceDay> week) {
    final data = List.generate(7, (_) => List.filled(12, 0));
    for (var index = 0; index < week.length; index++) {
      if (_present(week[index].date)) data[0][index] = 1;
    }
    return data;
  }

  Future<void> _openDetailsScreen(int dayIndex) async {
    await Navigator.of(context).pushNamed('/details', arguments: dayIndex);
    if (mounted) _charger();
  }

  Future<void> _seDeconnecter() async {
    await seDeconnecter(context);
  }

  Future<void> _openQrScanner() async {
    final result = await Navigator.of(context).pushNamed('/scan-qr');
    if (!mounted) return;
    if (result is PointageResult) {
      final heure = result.heureLabel.isEmpty ? '' : ' à ${result.heureLabel}';
      ScaffoldMessenger.of(context)
        ..removeCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              'Présence enregistrée : ${libelleStatut(result.statut)}$heure',
            ),
            behavior: SnackBarBehavior.floating,
            backgroundColor: AppColors.ink,
            duration: const Duration(seconds: 3),
          ),
        );
      _charger();
    }
  }

  @override
  Widget build(BuildContext context) {
    final week = currentWeekDays();

    return Scaffold(
      body: SafeArea(
        child: ListenableBuilder(
          listenable: UserSession.instance,
          builder: (context, _) {
            final session = UserSession.instance;
            final premierChargement = _chargement && !_aDesDonnees;
            final rafraichissement = _chargement && _aDesDonnees;

            return Stack(
              children: [
                Column(
                  children: [
                    // Fine barre de progression pendant un rafraîchissement :
                    // le contenu déjà chargé reste visible et utilisable.
                    if (rafraichissement)
                      const LinearProgressIndicator(
                        minHeight: 3,
                        color: _primaryDark,
                        backgroundColor: Color(0xFFD8DEE6),
                      ),
                    Expanded(
                      child: RefreshIndicator(
                        color: _primaryDark,
                        onRefresh: _charger,
                        child: SingleChildScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.only(bottom: 110),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _entete(),
                              const SizedBox(height: 20),
                              if (premierChargement)
                                const _AccueilSquelette()
                              else if (_erreur != null && !_aDesDonnees)
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 24,
                                    vertical: 40,
                                  ),
                                  child: AlohaErrorView(
                                    key: const Key('erreurAccueil'),
                                    message: _erreur!,
                                    onRetry: _charger,
                                    retryKey: const Key('retryButton'),
                                  ),
                                )
                              else ...[
                                if (_erreur != null) _bandeauErreur(_erreur!),
                                _profil(session),
                                const SizedBox(height: 24),
                                _selecteurJours(week),
                                const SizedBox(height: 28),
                                _grille(week),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                // Bouton de scan du QR code, en bas de l'écran. Masqué tant
                // que le premier chargement n'est pas terminé.
                if (!premierChargement)
                  Positioned(
                    bottom: 24,
                    left: 0,
                    right: 0,
                    child: Center(child: _boutonScan()),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _entete() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 12),
        SizedBox(
          height: 40,
          child: Stack(
            alignment: Alignment.center,
            children: [
              const Center(
                child: Text(
                  'aloha',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w700,
                    fontStyle: FontStyle.italic,
                    color: _primaryDark,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
              Positioned(
                right: 12,
                child: IconButton(
                  key: const Key('logoutButton'),
                  tooltip: 'Se déconnecter',
                  onPressed: _seDeconnecter,
                  icon: const Icon(
                    Icons.logout_rounded,
                    color: _primaryDark,
                    size: 22,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 16,
          width: double.infinity,
          child: CustomPaint(painter: _WaveLinePainter()),
        ),
      ],
    );
  }

  Widget _bandeauErreur(String message) {
    return Container(
      margin: const EdgeInsets.fromLTRB(24, 0, 24, 16),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFFFEBEE),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE57373)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline_rounded, size: 20, color: Color(0xFF8A1C1C)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(fontSize: 12.5, color: Color(0xFF8A1C1C)),
            ),
          ),
          TextButton(
            key: const Key('retryButton'),
            onPressed: _charger,
            child: const Text('Réessayer'),
          ),
        ],
      ),
    );
  }

  Widget _profil(UserSession session) {
    final rate = ((_stats?.tauxPresence ?? 0) / 100).clamp(0.0, 1.0);
    final name = session.nom.isEmpty ? '—' : session.nom;
    final details = [
      if (session.matricule.isNotEmpty) session.matricule,
      if (session.email.isNotEmpty) session.email,
    ].join(' • ');

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Élève',
                  style: TextStyle(fontSize: 13, color: Color(0xFF6B7A8C)),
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
                if (details.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    details,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ],
              ],
            ),
          ),
          SizedBox(
            width: 54,
            height: 54,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 50,
                  height: 50,
                  child: CircularProgressIndicator(
                    value: rate,
                    strokeWidth: 4.5,
                    backgroundColor: const Color(0xFFD8DEE6),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      _primaryDark,
                    ),
                  ),
                ),
                Text(
                  '${(rate * 100).round()}%',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: _primaryDark,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _selecteurJours(List<AttendanceDay> week) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(week.length, (index) {
          final isSelected = index == _selectedDayIndex;
          return GestureDetector(
            onTap: () {
              setState(() => _selectedDayIndex = index);
              _openDetailsScreen(index);
            },
            child: Container(
              width: 42,
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: isSelected ? Colors.white : Colors.transparent,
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
                    week[index].label,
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
    );
  }

  Widget _grille(List<AttendanceDay> week) {
    final heatmap = _buildHeatmap(week);
    final vide = _historique.isEmpty && !_chargement;
    return Padding(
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
            children: heatmap.map((row) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: row.map((cell) {
                    return Expanded(
                      child: AspectRatio(
                        aspectRatio: 1,
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 2.5),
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
          if (vide) ...[
            const SizedBox(height: 12),
            const Row(
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  size: 16,
                  color: Color(0xFF64748B),
                ),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Aucun pointage enregistré pour le moment.',
                    style: TextStyle(fontSize: 12.5, color: Color(0xFF64748B)),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _boutonScan() {
    return GestureDetector(
      key: const Key('scanQrButton'),
      onTap: _openQrScanner,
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
    );
  }
}

/// Squelette affiché pendant le premier chargement de l'accueil : évite
/// d'afficher un taux à 0 % ou un nom vide avant la réponse du serveur.
class _AccueilSquelette extends StatelessWidget {
  const _AccueilSquelette();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AlohaSkeleton(width: 54, height: 12),
                  SizedBox(height: 10),
                  AlohaSkeleton(width: 160, height: 20),
                  SizedBox(height: 8),
                  AlohaSkeleton(width: 130, height: 12),
                ],
              ),
              AlohaSkeleton(width: 50, height: 50, radius: 25),
            ],
          ),
          const SizedBox(height: 36),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(
              7,
              (_) => const AlohaSkeleton(width: 34, height: 28, radius: 10),
            ),
          ),
          const SizedBox(height: 36),
          const AlohaSkeleton(width: 170, height: 16),
          const SizedBox(height: 16),
          const AlohaSkeleton(width: double.infinity, height: 190, radius: 14),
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
