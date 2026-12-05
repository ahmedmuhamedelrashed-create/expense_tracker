import 'package:intl/intl.dart' hide TextDirection;
import 'package:material_ui/material_ui.dart';

import '../utils/context_ext.dart';
import '../utils/month.dart';

/// Previous / next month arrows. Chevron icons do not mirror on their own,
/// so the direction is picked from the ambient text direction.
class MonthSwitcher extends StatelessWidget {
  const MonthSwitcher({
    required this.month,
    required this.onChanged,
    super.key,
  });

  final DateTime month;
  final ValueChanged<DateTime> onChanged;

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          icon: Icon(rtl ? Icons.chevron_right : Icons.chevron_left),
          onPressed: () => onChanged(addMonths(month, -1)),
        ),
        Text(
          DateFormat.yMMMM(context.languageCode).format(month),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        IconButton(
          icon: Icon(rtl ? Icons.chevron_left : Icons.chevron_right),
          onPressed: () => onChanged(addMonths(month, 1)),
        ),
      ],
    );
  }
}
