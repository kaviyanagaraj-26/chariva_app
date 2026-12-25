import 'package:material_ui/material_ui.dart';

class CultureChip extends StatelessWidget {
  const CultureChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final ValueChanged<bool> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: selected,
        onSelected: onSelected,
        showCheckmark: false,
        selectedColor: colors.secondaryContainer,
        labelStyle: TextStyle(
          color: selected ? colors.onSecondaryContainer : colors.onSurfaceVariant,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          fontSize: 13,
        ),
        backgroundColor: colors.surfaceContainerLow,
        side: BorderSide(
          color: selected ? colors.primary.withValues(alpha: 0.45) : colors.outlineVariant.withValues(alpha: 0.4),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      ),
    );
  }
}
