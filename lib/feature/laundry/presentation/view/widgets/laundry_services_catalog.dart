import 'dart:ui' show ImageFilter;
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
  bool _expandedAll = false;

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
      spacing: 14,
      children: [
        // 1. تبويبات الخدمات البيضاوية (نفس روح الداشبورد بشكل بيضاوي مميز)
        SizedBox(
          height: 118,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            padding: const EdgeInsets.symmetric(vertical: 4),
            itemCount: groups.length,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final g = groups[index];
              final color = _groupColor(g.type, t.accent);
              return _CatalogOvalTab(
                group: g,
                color: color,
                selected: index == safeIndex,
                onTap: () => setState(() => _selectedIndex = index),
              );
            },
          ),
        ),

        // 2. شريط عنوان الفئة المختارة + عداد الأصناف + زر التبديل بين العرض المضغوط والكامل
        _CatalogGroupBar(
          group: activeGroup,
          color: activeColor,
          expandedAll: _expandedAll,
          onToggleExpand: () => setState(() => _expandedAll = !_expandedAll),
        ),

        // 3. منصة زجاجية مضيئة لعرض الأصناف بتأثير زجاجي حقيقي
        _GlassCatalogStage(
          color: activeColor,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 240),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            child: _expandedAll
                ? _ExpandedCatalogGrid(
                    key: ValueKey('exp_${activeGroup.id}_$safeIndex'),
                    group: activeGroup,
                    fallbackColor: activeColor,
                  )
                : _HorizontalCatalogGrid(
                    key: ValueKey('hor_${activeGroup.id}_$safeIndex'),
                    group: activeGroup,
                    fallbackColor: activeColor,
                  ),
          ),
        ),
      ],
    );
  }
}

class _CatalogOvalTab extends StatelessWidget {
  final ServiceGroup group;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  const _CatalogOvalTab({
    required this.group,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final t = LavelleTheme.of(context);
    final icon = group.type?.icon ?? Icons.local_laundry_service_rounded;
    final ovalRadius = BorderRadius.circular(44);

    return AnimatedSlide(
      offset: selected ? const Offset(0, -0.05) : Offset.zero,
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOutBack,
      child: Material(
        color: Colors.transparent,
        borderRadius: ovalRadius,
        child: InkWell(
          borderRadius: ovalRadius,
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            width: 88,
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 10),
            decoration: BoxDecoration(
              borderRadius: ovalRadius,
              gradient: selected
                  ? LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [color, Color.lerp(color, Colors.black, 0.18)!],
                    )
                  : LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [color.withValues(alpha: 0.09), t.card],
                    ),
              border: Border.all(
                color: selected ? color : color.withValues(alpha: 0.24),
                width: selected ? 1.5 : 1,
              ),
              boxShadow: [
                if (selected)
                  BoxShadow(
                    color: color.withValues(alpha: 0.32),
                    blurRadius: 16,
                    offset: const Offset(0, 7),
                  )
                else
                  BoxShadow(
                    color: t.shadow,
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
              ],
            ),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                PositionedDirectional(
                  top: 4,
                  end: 8,
                  child: Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: selected
                          ? Colors.white.withValues(alpha: 0.30)
                          : color.withValues(alpha: 0.16),
                    ),
                  ),
                ),
                Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: selected
                            ? Colors.white
                            : color.withValues(alpha: 0.14),
                        boxShadow: [
                          if (selected)
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.10),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                        ],
                      ),
                      child: Icon(icon, size: 22, color: color),
                    ),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: MainText(
                        group.name,
                        fontSize: 11.5,
                        fontWeight: selected ? FontWeight.w800 : FontWeight.w700,
                        color: selected ? Colors.white : t.text,
                      ),
                    ),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: selected ? 18 : 6,
                      height: 3.5,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(4),
                        color: selected
                            ? Colors.white
                            : color.withValues(alpha: 0.28),
                      ),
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

class _CatalogGroupBar extends StatelessWidget {
  final ServiceGroup group;
  final Color color;
  final bool expandedAll;
  final VoidCallback onToggleExpand;

  const _CatalogGroupBar({
    required this.group,
    required this.color,
    required this.expandedAll,
    required this.onToggleExpand,
  });

  @override
  Widget build(BuildContext context) {
    final t = LavelleTheme.of(context);
    final icon = group.type?.icon ?? Icons.local_laundry_service_rounded;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.18)),
      ),
      child: Row(
        spacing: 10,
        children: [
          Icon(icon, size: 18, color: color),
          Expanded(
            child: MainText(
              group.name,
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: t.text,
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(10),
            ),
            child: MainText(
              '${group.items.length} ${context.l10n.items_label}',
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          if (group.items.length > 4)
            InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: onToggleExpand,
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: t.card,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: color.withValues(alpha: 0.24)),
                ),
                child: Icon(
                  expandedAll
                      ? Icons.view_carousel_rounded
                      : Icons.grid_view_rounded,
                  size: 16,
                  color: color,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _GlassCatalogStage extends StatelessWidget {
  final Color color;
  final Widget child;

  const _GlassCatalogStage({required this.color, required this.child});

  @override
  Widget build(BuildContext context) {
    final t = LavelleTheme.of(context);
    final stageRadius = BorderRadius.circular(28);

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: stageRadius,
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [
            color.withValues(alpha: 0.14),
            t.accent.withValues(alpha: 0.06),
            color.withValues(alpha: 0.10),
          ],
        ),
        border: Border.all(color: color.withValues(alpha: 0.18)),
      ),
      child: Stack(
        children: [
          // هالات لونية ناعمة خلف البطاقات لتفعيل انكسار الزجاج بوضوح
          PositionedDirectional(
            top: -30,
            start: -20,
            child: Container(
              width: 130,
              height: 130,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color.withValues(alpha: 0.22),
              ),
            ),
          ),
          PositionedDirectional(
            bottom: -35,
            end: 20,
            child: Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: t.accent.withValues(alpha: 0.16),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: child,
          ),
        ],
      ),
    );
  }
}

class _HorizontalCatalogGrid extends StatelessWidget {
  final ServiceGroup group;
  final Color fallbackColor;

  const _HorizontalCatalogGrid({
    super.key,
    required this.group,
    required this.fallbackColor,
  });

  @override
  Widget build(BuildContext context) {
    final items = group.items;
    final groupIcon = group.type?.icon ?? Icons.local_laundry_service_rounded;
    final singleRow = items.length <= 2;

    return SizedBox(
      height: singleRow ? 112 : 234,
      child: GridView.builder(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        itemCount: items.length,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: singleRow ? 1 : 2,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          mainAxisExtent: 154,
        ),
        itemBuilder: (context, index) => _CatalogCompactCard(
          item: items[index],
          fallbackColor: fallbackColor,
          fallbackIcon: groupIcon,
        ),
      ),
    );
  }
}

class _ExpandedCatalogGrid extends StatelessWidget {
  final ServiceGroup group;
  final Color fallbackColor;

  const _ExpandedCatalogGrid({
    super.key,
    required this.group,
    required this.fallbackColor,
  });

  @override
  Widget build(BuildContext context) {
    final items = group.items;
    final groupIcon = group.type?.icon ?? Icons.local_laundry_service_rounded;

    return Column(
      spacing: 10,
      children: [
        for (var i = 0; i < items.length; i += 2)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 10,
              children: [
                Expanded(
                  child: _CatalogCompactCard(
                    item: items[i],
                    fallbackColor: fallbackColor,
                    fallbackIcon: groupIcon,
                  ),
                ),
                Expanded(
                  child: i + 1 < items.length
                      ? _CatalogCompactCard(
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

class _CatalogCompactCard extends StatelessWidget {
  final PriceItem item;
  final Color fallbackColor;
  final IconData fallbackIcon;

  const _CatalogCompactCard({
    required this.item,
    required this.fallbackColor,
    required this.fallbackIcon,
  });

  @override
  Widget build(BuildContext context) {
    final t = LavelleTheme.of(context);
    final l10n = context.l10n;
    final itemColor = item.color ?? fallbackColor;
    final finishIcon = item.defaultFinish == GarmentFinish.hanging
        ? Icons.checkroom_rounded
        : item.defaultFinish == GarmentFinish.folded
            ? Icons.layers_rounded
            : fallbackIcon;

    final glassRadius = BorderRadius.circular(26);

    return Container(
      decoration: BoxDecoration(
        borderRadius: glassRadius,
        boxShadow: [
          BoxShadow(
            color: itemColor.withValues(alpha: 0.14),
            blurRadius: 14,
            spreadRadius: -4,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: glassRadius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              borderRadius: glassRadius,
              // سطح زجاجي شفاف حقيقي يعكس الهالة اللونية خلفه
              gradient: LinearGradient(
                begin: AlignmentDirectional.topStart,
                end: AlignmentDirectional.bottomEnd,
                colors: [
                  Colors.white.withValues(alpha: 0.72),
                  t.card.withValues(alpha: 0.48),
                ],
              ),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.85),
                width: 1.4,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // الصف العلوي: ميدالية الصنف الدائرية + كبسولة السعر الزجاجية
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.75),
                        border: Border.all(
                          color: itemColor.withValues(alpha: 0.30),
                          width: 1.3,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: itemColor.withValues(alpha: 0.16),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: _ProductVisual(
                        imageUrl: item.imageUrl,
                        color: itemColor,
                        fallbackIcon: finishIcon,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: itemColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.70),
                        ),
                      ),
                      child: MainText(
                        '${_fmtPrice(item.price)} ${l10n.currency_egp}',
                        fontSize: 11.5,
                        fontWeight: FontWeight.w900,
                        color: itemColor,
                      ),
                    ),
                  ],
                ),

                // الصف السفلي: اسم الصنف + الوحدة والإنهاء
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    MainText(
                      item.name,
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: t.text,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Row(
                      spacing: 4,
                      children: [
                        Expanded(
                          child: MainText(
                            pricingUnitLabel(context, item.unit),
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                            color: t.subText,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (item.defaultFinish != null)
                          Icon(
                            finishIcon,
                            size: 13,
                            color: itemColor.withValues(alpha: 0.8),
                          ),
                      ],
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
    Widget fallback() => Icon(fallbackIcon, size: 22, color: color);

    if (imageUrl == null || imageUrl!.trim().isEmpty) {
      return fallback();
    }

    return ClipOval(
      child: Image.network(
        imageUrl!,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => fallback(),
      ),
    );
  }
}
