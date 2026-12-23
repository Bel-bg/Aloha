/// Jour affiché dans le sélecteur de jours de l'accueil.
class AttendanceDay {
  const AttendanceDay({
    required this.date,
    required this.number,
    required this.label,
  });

  final DateTime date;
  final String number;
  final String label;
}

/// Les 7 jours (lundi → dimanche) de la semaine qui contient [now].
List<AttendanceDay> currentWeekDays([DateTime? now]) {
  final today = now ?? DateTime.now();
  final monday = DateTime(
    today.year,
    today.month,
    today.day,
  ).subtract(Duration(days: today.weekday - 1));
  const labels = <String>['L', 'M', 'M', 'J', 'V', 'S', 'D'];
  return List<AttendanceDay>.generate(7, (index) {
    final date = monday.add(Duration(days: index));
    return AttendanceDay(
      date: date,
      number: '${date.day}',
      label: labels[index],
    );
  });
}

/// Index du jour d'aujourd'hui dans [currentWeekDays] (0 = lundi).
int todayIndex([DateTime? now]) => (now ?? DateTime.now()).weekday - 1;
