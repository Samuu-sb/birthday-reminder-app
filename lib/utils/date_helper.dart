class DateHelper {
  static int calculateDaysLeft(DateTime birthday) {
    final now = DateTime.now();
    // Normalizamos 'now' para ignorar la hora y evitar errores de cálculo de un día
    final today = DateTime(now.year, now.month, now.day);
    final thisYearBirthday = DateTime(now.year, birthday.month, birthday.day);

    if (thisYearBirthday.isBefore(today)) {
      // Si el cumpleaños de este año ya pasó, calculamos para el próximo año.
      final nextYearBirthday = DateTime(
        now.year + 1,
        birthday.month,
        birthday.day,
      );
      return nextYearBirthday.difference(today).inDays;
    } else {
      // Si el cumpleaños de este año aún no ha llegado (o es hoy).
      return thisYearBirthday.difference(today).inDays;
    }
  }
}
