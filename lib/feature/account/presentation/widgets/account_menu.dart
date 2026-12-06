import '../../../../shared/widgets/shared_widgets.dart';

/// مجموعة بعنوان وبطاقة فيها صفوف يفصل بينها فاصل رفيع
class AccountMenuGroup extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const AccountMenuGroup({
    super.key,
    required this.title,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final t = LavelleTheme.of(context);

    final separated = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      separated.add(children[i]);
      if (i != children.length - 1) {
        separated.add(
          Divider(
            height: 1,
            thickness: 1,
            indent: 70,
            endIndent: 16,
            color: t.border.withValues(alpha: 0.7),
          ),
        );
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        LavelleSectionHeader(title: title),
        LavelleCard(
          padding: EdgeInsets.zero,
          child: Column(children: separated),
        ),
      ],
    );
  }
}

/// صف: أيقونة داخل مربع ملوّن + عنوان (+ وصف) + سهم
class AccountMenuTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  final bool isDestructive;

  const AccountMenuTile({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    required this.onTap,
    this.isDestructive = false,
  });

  @override
  Widget build(BuildContext context) {
    final t = LavelleTheme.of(context);
    final accent = isDestructive
        ? Theme.of(context).colorScheme.error
        : t.accent;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(icon, size: 21, color: accent),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  MainText(
                    title,
                    fontSize: 15,
                    fontWeight: isDestructive
                        ? FontWeight.w700
                        : FontWeight.w600,
                    color: isDestructive ? accent : t.text,
                  ),
                  if (subtitle != null)
                    MainText(subtitle!, fontSize: 12, color: t.subText),
                ],
              ),
            ),
            if (!isDestructive)
              Icon(
                Icons.chevron_right_rounded,
                size: 24,
                color: t.subText.withValues(alpha: 0.6),
              ),
          ],
        ),
      ),
    );
  }
}
