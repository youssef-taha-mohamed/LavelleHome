import '../../../../../shared/widgets/shared_widgets.dart';
import '../../../../location/presentation/cubit/location_cubit.dart';
import '../../../../location/presentation/widgets/location_sheet.dart';
import '../../../../map/presentation/view/laundry_map_screen.dart';
import '../../../data/module/laundry_model.dart';
import '../../cubits/laundry/home_cubit.dart';
import '../laundry_details_screen.dart';
import 'banner_widget.dart';
import 'lundry_card.dart';

class HomeBody extends StatelessWidget {
  final HomeState state;
  final LocationState location;

  const HomeBody({super.key, required this.state, required this.location});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<HomeCubit>();

    // لحين تحميل العناوين المحفوظة لا نعرض طلب الموقع
    if (location.isLoading) return const _HomeSkeleton();

    switch (state.status) {
      case LavelleViewStatus.loading:
        return const _HomeSkeleton();

      case LavelleViewStatus.error:
        return LavelleErrorView(onRetry: cubit.load);

      case LavelleViewStatus.noConnection:
        return LavelleErrorView(onRetry: cubit.load, isNoConnection: true);

      case LavelleViewStatus.empty:
      case LavelleViewStatus.success:
        if (location.selected == null) {
          return LavelleStateView(
            icon: Icons.location_searching_rounded,
            title: context.l10n.location_prompt_title,
            message: context.l10n.location_prompt_message,
            actionLabel: context.l10n.select_location,
            onAction: () => showLocationSheet(context),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 22,
          children: [
            if (state.banners.isNotEmpty)
              BannerCarousel(banners: state.banners),
            _ServiceCategories(
              selected: state.selectedService,
              onSelect: cubit.selectService,
            ),
            _NearbySection(state: state),
          ],
        );
    }
  }
}

class _HomeSkeleton extends StatelessWidget {
  const _HomeSkeleton();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Column(
        spacing: 22,
        children: [
          const LavelleSkeleton(width: double.infinity, height: 142, radius: 24),
          Row(
            spacing: 10,
            children: [
              for (var i = 0; i < 4; i++)
                const Expanded(child: LavelleSkeleton(height: 108, radius: 32)),
            ],
          ),
          for (var row = 0; row < 2; row++)
            const Row(
              spacing: 12,
              children: [
                Expanded(child: LavelleSkeleton(height: 210, radius: 20)),
                Expanded(child: LavelleSkeleton(height: 210, radius: 20)),
              ],
            ),
        ],
      ),
    );
  }
}

class _ServiceCategories extends StatelessWidget {
  final LaundryServiceType? selected;
  final ValueChanged<LaundryServiceType?> onSelect;

  const _ServiceCategories({required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final types = LaundryServiceType.values;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: LavelleSectionHeader(
            title: l10n.home_services_title,
            actionLabel: selected != null ? l10n.clear_filter : null,
            onAction: selected != null ? () => onSelect(null) : null,
          ),
        ),
        SizedBox(
          height: 118,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            itemCount: types.length,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final type = types[index];
              return _CategoryTile(
                type: type,
                selected: selected == type,
                onTap: () => onSelect(type),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _CategoryTile extends StatelessWidget {
  final LaundryServiceType type;
  final bool selected;
  final VoidCallback onTap;

  const _CategoryTile({
    required this.type,
    required this.selected,
    required this.onTap,
  });

  Color _serviceColor(Color accent) {
    switch (type) {
      case LaundryServiceType.washing:
        return accent;
      case LaundryServiceType.ironing:
        return const Color(0xFFEA580C);
      case LaundryServiceType.dryCleaning:
        return const Color(0xFF6366F1);
      case LaundryServiceType.carpet:
        return const Color(0xFF0D9488);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = LavelleTheme.of(context);
    final baseColor = _serviceColor(t.accent);
    const archRadius = BorderRadius.vertical(
      top: Radius.circular(48),
      bottom: Radius.circular(22),
    );

    return AnimatedSlide(
      offset: selected ? const Offset(0, -0.05) : Offset.zero,
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutBack,
      child: Material(
        color: Colors.transparent,
        borderRadius: archRadius,
        child: InkWell(
          borderRadius: archRadius,
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 240),
            curve: Curves.easeOutCubic,
            width: 96,
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 10),
            decoration: BoxDecoration(
              borderRadius: archRadius,
              gradient: selected
                  ? LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        baseColor,
                        Color.lerp(baseColor, Colors.black, 0.18)!,
                      ],
                    )
                  : LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        baseColor.withValues(alpha: 0.09),
                        t.card,
                      ],
                    ),
              border: Border.all(
                color: selected
                    ? baseColor
                    : baseColor.withValues(alpha: 0.22),
                width: selected ? 1.5 : 1,
              ),
              boxShadow: [
                if (selected)
                  BoxShadow(
                    color: baseColor.withValues(alpha: 0.34),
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
                // فقاعات زخرفية ناعمة في الخلفية
                PositionedDirectional(
                  top: 2,
                  end: 4,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: selected
                          ? Colors.white.withValues(alpha: 0.28)
                          : baseColor.withValues(alpha: 0.16),
                    ),
                  ),
                ),
                PositionedDirectional(
                  top: 14,
                  start: 2,
                  child: Container(
                    width: 5,
                    height: 5,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: selected
                          ? Colors.white.withValues(alpha: 0.22)
                          : baseColor.withValues(alpha: 0.14),
                    ),
                  ),
                ),
                Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // ميدالية دائرية عائمة للأيقونة
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 240),
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: selected
                            ? Colors.white
                            : baseColor.withValues(alpha: 0.14),
                        boxShadow: [
                          if (selected)
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.12),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                        ],
                      ),
                      child: Icon(
                        type.icon,
                        size: 24,
                        color: baseColor,
                      ),
                    ),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: MainText(
                        laundryServiceLabel(context, type),
                        fontSize: 12,
                        fontWeight: selected ? FontWeight.w800 : FontWeight.w700,
                        color: selected ? Colors.white : t.text,
                      ),
                    ),
                    // مؤشر تفعيل أنيق بالأسفل
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      width: selected ? 20 : 6,
                      height: 3.5,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(4),
                        color: selected
                            ? Colors.white
                            : baseColor.withValues(alpha: 0.28),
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

// ═════════════════════════════════════════════════════════════
// المغاسل القريبة
// ═════════════════════════════════════════════════════════════

class _NearbySection extends StatelessWidget {
  final HomeState state;

  const _NearbySection({required this.state});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<HomeCubit>();
    final list = state.visibleLaundries;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          LavelleSectionHeader(
            title: l10n.nearby_laundries,
            actionLabel: l10n.map_view,
            onAction: () => openLaundryMap(context),
          ),
          if (list.isEmpty)
            state.selectedService != null
                ? LavelleStateView(
                    icon: Icons.search_off_rounded,
                    title: l10n.no_laundries_for_service,
                    actionLabel: l10n.clear_filter,
                    onAction: () => cubit.selectService(null),
                  )
                : LavelleStateView(
                    icon: Icons.storefront_outlined,
                    title: l10n.no_laundries_nearby,
                    message: l10n.no_laundries_nearby_message,
                    actionLabel: l10n.change_location,
                    onAction: () => showLocationSheet(context),
                  )
          else
            Column(
              spacing: 12,
              children: [
                for (var i = 0; i < list.length; i += 2)
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 12,
                      children: [
                        Expanded(
                          child: LaundryCard.grid(
                            laundry: list[i],
                            onTap: () => openLaundryDetails(
                              context,
                              id: list[i].id,
                              preview: list[i],
                            ),
                          ),
                        ),
                        Expanded(
                          child: i + 1 < list.length
                              ? LaundryCard.grid(
                                  laundry: list[i + 1],
                                  onTap: () => openLaundryDetails(
                                    context,
                                    id: list[i + 1].id,
                                    preview: list[i + 1],
                                  ),
                                )
                              : const SizedBox.shrink(),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
