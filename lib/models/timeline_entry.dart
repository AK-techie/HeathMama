class TimelineEntry {
  final Map<String, String> data;
  final bool isAppointment;
  final DateTime? date;

  TimelineEntry.record(this.data)
    : isAppointment = false,
      date = _recordDate(data['date'] ?? '');

  TimelineEntry.appointment(this.data)
    : isAppointment = true,
      date = DateTime.tryParse(data['date'] ?? '')?.toLocal();

  static DateTime? _recordDate(String value) {
    final parts = value.split('/');
    if (parts.length != 3) return DateTime.tryParse(value)?.toLocal();

    final day = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    final year = int.tryParse(parts[2]);
    if (day == null || month == null || year == null) return null;

    final date = DateTime(year, month, day);
    if (date.day != day || date.month != month || date.year != year) {
      return null;
    }
    return date;
  }

  static int newestFirst(TimelineEntry a, TimelineEntry b) {
    final first = a.date;
    final second = b.date;
    if (first == null && second != null) return 1;
    if (first != null && second == null) return -1;
    if (first != null && second != null && first != second) {
      return second.compareTo(first);
    }
    return (a.data['id'] ?? '').compareTo(b.data['id'] ?? '');
  }
}
