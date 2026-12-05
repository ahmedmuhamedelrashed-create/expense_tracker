/// Months are represented as `DateTime(year, month)` (day 1, midnight).
/// Keeping one canonical shape makes equality and map keys trivial.
DateTime monthOf(DateTime d) => DateTime(d.year, d.month);

DateTime addMonths(DateTime month, int delta) =>
    DateTime(month.year, month.month + delta);

bool isSameMonth(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month;

int daysInMonth(DateTime month) => DateTime(month.year, month.month + 1, 0).day;
