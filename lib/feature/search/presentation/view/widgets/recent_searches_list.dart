import '../../../../../shared/widgets/shared_widgets.dart';

class RecentSearchesList extends StatelessWidget {
  final List<String> items;
  final ValueChanged<String> onPick;
  final ValueChanged<String> onRemove;
  final VoidCallback onClearAll;

  const RecentSearchesList({
    super.key,
    required this.items,
    required this.onPick,
    required this.onRemove,
    required this.onClearAll,
  });

  @override
  Widget build(BuildContext context) {
    final t = LavelleTheme.of(context);
    final l10n = context.l10n;

    return ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
      children: [
        LavelleSectionHeader(
          title: l10n.recent_searches,
          actionLabel: l10n.clear_all,
          onAction: onClearAll,
        ),
        const SizedBox(height: 8),
        for (final q in items)
          InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => onPick(q),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              child: Row(
                children: [
                  Icon(Icons.history_rounded, size: 20, color: t.subText),
                  const SizedBox(width: 12),
                  Expanded(
                    child: MainText(
                      q,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                      color: t.text,
                    ),
                  ),
                  IconButton(
                    onPressed: () => onRemove(q),
                    icon: Icon(Icons.close_rounded, size: 18, color: t.subText),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
