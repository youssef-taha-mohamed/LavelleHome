import '../../../../../shared/widgets/shared_widgets.dart';
import '../../../data/laundry_details.dart';
import '../../../data/module/laundry_model.dart';
import 'laundry_details_section.dart';

String _fmtPrice(double v) =>
    v % 1 == 0 ? v.toInt().toString() : v.toStringAsFixed(1);

Color _groupColor(LaundryServiceType? type, Color accent) {
  switch (type) {
    case LaundryServiceType.washing:
      return accent;
    case LaundryServiceType.ironing:
      return const Color(0xFFEA580C);
    case LaundryServiceType.dryCleaning:
      return const Color(0xFF6366F1);
    case LaundryServiceType.carpet:
      return const Color(0xFF0D9488);
    case null:
      return accent;
  }
}

class LaundryServicesCatalog extends StatefulWidget {
  final List<ServiceGroup> groups;

  const LaundryServicesCatalog({super.key, required this.groups});

  @override
  State<LaundryServicesCatalog> createState() => _LaundryServicesCatalogState();
}

class _LaundryServicesCatalogState extends State<LaundryServicesCatalog> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final t = LavelleTheme.of(context);
    final groups = widget.groups;

    if (groups.isEmpty) {
      return LavelleCard(
        child: Row(
          spacing: 12,
          children: [
            Icon(Icons.local_laundry_service_outlined, color: t.subText),
            Expanded(
              child: MainText(
                context.l10n.services_not_listed,
                fontSize: 13.5,
                color: t.subText,
              ),
            ),
          ],
        ),
      );
    }

    final safeIndex = _selectedIndex.clamp(0, groups.length - 1);
    final activeGroup = groups[safeIndex];
    final activeColor = _groupColor(activeGroup.type, t.accent);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        // 1. شريط تبويبات مقصوصة الحواف (شكل ورقة/درع عصري غير دائري)
        SizedBox(
          height: 58,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            padding: const EdgeInsets.symmetric(vertical: 2),
            itemCount: groups.length,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final g = groups[index];
              final color = _groupColor(g.type, t.accent);
              return _CatalogLeafTab(
                group: g,
                color: color,
                selected: index == safeIndex,
                onTap: () => setState(() => _selectedIndex = index),
              );
            },
          ),
        ),

        // 2. شبكة عرض الأصناف البصرية (الاسم + الصورة + اللون + السعر)
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          child: _CatalogProductGrid(
            key: ValueKey('${activeGroup.id}_$safeIndex'),
            group: activeGroup,
            fallbackColor: activeColor,
          ),
        ),
      ],
    );
  }
}

class _CatalogLeafTab extends StatelessWidget {
  final ServiceGroup group;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  const _CatalogLeafTab({
    required this.group,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final t = LavelleTheme.of(context);
    final icon = group.type?.icon ?? Icons.local_laundry_service_rounded;
    const leafRadius = BorderRadiusDirectional.only(
      topStart: Radius.circular(22),
      bottomEnd: Radius.circular(22),
      topEnd: Radius.circular(8),
      bottomStart: Radius.circular(8),
    );

    return AnimatedSlide(
      offset: selected ? const Offset(0, -0.04) : Offset.zero,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutBack,
      child: Material(
        color: Colors.transparent,
        borderRadius: leafRadius,
        child: InkWell(
          customBorder: const RoundedRectangleBorder(borderRadius: leafRadius),
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            padding: const EdgeInsetsDirectional.fromSTEB(9, 7, 14, 7),
            decoration: BoxDecoration(
              borderRadius: leafRadius,
              gradient: selected
                  ? LinearGradient(
                      begin: AlignmentDirectional.topStart,
                      end: AlignmentDirectional.bottomEnd,
                      colors: [color, Color.lerp(color, Colors.black, 0.16)!],
                    )
                  : LinearGradient(
                      begin: AlignmentDirectional.topStart,
                      end: AlignmentDirectional.bottomEnd,
                      colors: [color.withValues(alpha: 0.08), t.card],
                    ),
              border: Border.all(
                color: selected ? color : color.withValues(alpha: 0.24),
                width: selected ? 1.5 : 1,
              ),
              boxShadow: [
                if (selected)
                  BoxShadow(
                    color: color.withValues(alpha: 0.28),
                    blurRadius: 12,
                    offset: const Offset(0, 5),
                  )
                else
                  BoxShadow(
                    color: t.shadow,
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 9,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(11),
                    color: selected
                        ? Colors.white
                        : color.withValues(alpha: 0.14),
                  ),
                  child: Icon(icon, size: 18, color: color),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    MainText(
                      group.name,
                      fontSize: 13,
                      fontWeight: selected ? FontWeight.w800 : FontWeight.w700,
                      color: selected ? Colors.white : t.text,
                    ),
                    MainText(
                      '${group.items.length} ${context.l10n.items_label}',
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: selected
                          ? Colors.white.withValues(alpha: 0.86)
                          : color,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CatalogProductGrid extends StatelessWidget {
  final ServiceGroup group;
  final Color fallbackColor;

  const _CatalogProductGrid({
    super.key,
    required this.group,
    required this.fallbackColor,
  });

  @override
  Widget build(BuildContext context) {
    final items = group.items;
    final groupIcon = group.type?.icon ?? Icons.local_laundry_service_rounded;

    return Column(
      spacing: 12,
      children: [
        for (var i = 0; i < items.length; i += 2)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                Expanded(
                  child: _CatalogProductCard(
                    item: items[i],
                    fallbackColor: fallbackColor,
                    fallbackIcon: groupIcon,
                  ),
                ),
                Expanded(
                  child: i + 1 < items.length
                      ? _CatalogProductCard(
                          item: items[i + 1],
                          fallbackColor: fallbackColor,
                          fallbackIcon: groupIcon,
                        )
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _CatalogProductCard extends StatelessWidget {
  final PriceItem item;
  final Color fallbackColor;
  final IconData fallbackIcon;

  const _CatalogProductCard({
    required this.item,
    required this.fallbackColor,
    required this.fallbackIcon,
  });

  @override
  Widget build(BuildContext context) {
    final t = LavelleTheme.of(context);
    final l10n = context.l10n;
    final itemColor = item.color ?? fallbackColor;
    final cardRadius = BorderRadius.circular(20);

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: t.card,
        borderRadius: cardRadius,
        border: Border.all(color: itemColor.withValues(alpha: 0.20)),
        boxShadow: [
          BoxShadow(
            color: t.shadow,
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. منصة عرض الصورة واللون الخاص بالصنف
          Container(
            height: 92,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  itemColor.withValues(alpha: 0.16),
                  itemColor.withValues(alpha: 0.04),
                ],
              ),
            ),
            child: Stack(
              children: [
                Center(
                  child: Container(
                    width: 62,
                    height: 62,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: itemColor.withValues(alpha: 0.12),
                    ),
                  ),
                ),
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: _ProductVisual(
                      imageUrl: item.imageUrl,
                      color: itemColor,
                      fallbackIcon: item.defaultFinish == GarmentFinish.hanging
                          ? Icons.checkroom_rounded
                          : item.defaultFinish == GarmentFinish.folded
                              ? Icons.layers_rounded
                              : fallbackIcon,
                    ),
                  ),
                ),
                if (item.defaultFinish != null)
                  PositionedDirectional(
                    top: 8,
                    start: 8,
                    child: Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: t.card.withValues(alpha: 0.92),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: itemColor.withValues(alpha: 0.22),
                        ),
                      ),
                      child: Icon(
                        item.defaultFinish == GarmentFinish.hanging
                            ? Icons.checkroom_rounded
                            : Icons.layers_rounded,
                        size: 13.5,
                        color: itemColor,
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // 2. اسم الصنف + شريط السعر الملون
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                spacing: 8,
                children: [
                  MainText(
                    item.name,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: t.text,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: itemColor.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        MainText(
                          '${_fmtPrice(item.price)} ${l10n.currency_egp}',
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                          color: itemColor,
                        ),
                        Flexible(
                          child: MainText(
                            pricingUnitLabel(context, item.unit),
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: t.subText,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProductVisual extends StatelessWidget {
  final String? imageUrl;
  final Color color;
  final IconData fallbackIcon;

  const _ProductVisual({
    required this.imageUrl,
    required this.color,
    required this.fallbackIcon,
  });

  @override
  Widget build(BuildContext context) {
    Widget fallback() => Icon(fallbackIcon, size: 32, color: color);

    if (imageUrl == null || imageUrl!.trim().isEmpty) {
      return fallback();
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Image.network(
        imageUrl!,
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) => fallback(),
      ),
    );
  }
}
