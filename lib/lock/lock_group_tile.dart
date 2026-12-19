import 'package:material_ui/material_ui.dart';

/// One tick box of the lock-screen card: a group of kana with a sample and
/// its count. [onChanged] null locks it (the last ticked group stays on).
class LockGroupTile extends StatelessWidget {
  const LockGroupTile({
    super.key,
    required this.label,
    required this.count,
    required this.value,
    required this.onChanged,
    this.sample,
  });

  final String label;

  /// A few kana of the group, shown after the label (が ぱ).
  final String? sample;
  final int count;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final onChanged = this.onChanged;
    return InkWell(
      onTap: onChanged == null ? null : () => onChanged(!value),
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          children: [
            Checkbox(
              value: value,
              onChanged: onChanged == null ? null : (v) => onChanged(v!),
            ),
            Expanded(
              child: Text.rich(
                TextSpan(
                  text: label,
                  children: [
                    if (sample case final sample?)
                      TextSpan(
                        text: ' · $sample',
                        locale: const Locale('ja'),
                        style: TextStyle(color: colors.onSurfaceVariant),
                      ),
                  ],
                ),
                style: TextStyle(
                  color: colors.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(right: 4),
              child: Text(
                '$count',
                style: TextStyle(
                  color: colors.onSurfaceVariant,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
