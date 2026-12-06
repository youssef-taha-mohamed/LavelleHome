import '../../../../shared/widgets/shared_widgets.dart';
import '../../data/module/user_profile.dart';
import '../cubit/profile_cubit.dart';

class ProfileHeroCard extends StatelessWidget {
  final VoidCallback onOrdersTap;
  final VoidCallback onAddressesTap;

  const ProfileHeroCard({
    super.key,
    required this.onOrdersTap,
    required this.onAddressesTap,
  });

  @override
  Widget build(BuildContext context) {
    final t = LavelleTheme.of(context);
    final l10n = context.l10n;
    final cubit = context.read<ProfileCubit>();

    return BlocBuilder<ProfileCubit, ProfileState>(
      builder: (context, state) {
        final profile = state.profile;
        final failed =
            state.status == LavelleViewStatus.error ||
            state.status == LavelleViewStatus.noConnection;
        final loading =
            state.status == LavelleViewStatus.loading && profile == null;

        return Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.topCenter,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 36),
              child: LavelleCard(
                padding: const EdgeInsets.fromLTRB(16, 46, 16, 16),
                radius: 26,
                borderColor: t.accent.withValues(alpha: 0.14),
                child: loading
                    ? const _HeroSkeleton()
                    : profile != null
                    ? _HeroContent(
                        profile: profile,
                        onOrdersTap: onOrdersTap,
                        onAddressesTap: onAddressesTap,
                      )
                    : failed
                    ? _HeroError(
                        message: l10n.profile_load_failed,
                        retryLabel: l10n.retry,
                        onRetry: cubit.load,
                      )
                    : const SizedBox(height: 80),
              ),
            ),
            Positioned(
              top: 0,
              child: _FloatingAvatar(name: profile?.name),
            ),
          ],
        );
      },
    );
  }
}

class _FloatingAvatar extends StatelessWidget {
  final String? name;

  const _FloatingAvatar({this.name});

  @override
  Widget build(BuildContext context) {
    final t = LavelleTheme.of(context);
    final initial = (name == null || name!.trim().isEmpty)
        ? null
        : name!.trim().substring(0, 1).toUpperCase();

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: t.card,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: t.accent.withValues(alpha: 0.26),
                blurRadius: 20,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Container(
            width: 68,
            height: 68,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LavelleGradients.primary,
            ),
            child: initial == null
                ? const Icon(
                    Icons.person_rounded,
                    color: Colors.white,
                    size: 32,
                  )
                : MainText(
                    initial,
                    fontSize: 27,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
          ),
        ),
        PositionedDirectional(
          bottom: 2,
          end: 2,
          child: Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: MyColors.goldAccent,
              shape: BoxShape.circle,
              border: Border.all(color: t.card, width: 2),
            ),
            child: const Icon(
              Icons.workspace_premium_rounded,
              size: 13,
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }
}

class _HeroContent extends StatelessWidget {
  final UserProfile profile;
  final VoidCallback onOrdersTap;
  final VoidCallback onAddressesTap;

  const _HeroContent({
    required this.profile,
    required this.onOrdersTap,
    required this.onAddressesTap,
  });

  @override
  Widget build(BuildContext context) {
    final t = LavelleTheme.of(context);
    final l10n = context.l10n;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MainText(
          profile.name,
          fontSize: 20,
          fontWeight: FontWeight.w900,
          color: t.text,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 6),
        Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3.5),
            decoration: BoxDecoration(
              color: MyColors.goldAccent.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: MyColors.goldAccent.withValues(alpha: 0.32),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 4,
              children: [
                const Icon(
                  Icons.verified_rounded,
                  size: 13,
                  color: MyColors.goldAccent,
                ),
                MainText(
                  l10n.profile_member_badge,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: t.isDark ? MyColors.goldAccent : MyColors.warning700,
                ),
              ],
            ),
          ),
        ),
        if (profile.phone != null || profile.email != null) ...[
          const SizedBox(height: 10),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 12,
            runSpacing: 4,
            children: [
              if (profile.phone != null)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 4,
                  children: [
                    Icon(Icons.phone_outlined, size: 13, color: t.accent),
                    MainText(
                      profile.phone!,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: t.subText,
                      textDirection: TextDirection.ltr,
                    ),
                  ],
                ),
              if (profile.email != null)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 4,
                  children: [
                    Icon(Icons.mail_outline_rounded, size: 13, color: t.subText),
                    MainText(
                      profile.email!,
                      fontSize: 12,
                      color: t.subText,
                      textDirection: TextDirection.ltr,
                    ),
                  ],
                ),
            ],
          ),
        ],
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
          decoration: BoxDecoration(
            color: t.accent.withValues(alpha: 0.045),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: t.border.withValues(alpha: 0.65)),
          ),
          child: IntrinsicHeight(
            child: Row(
              children: [
                Expanded(
                  child: _StatItem(
                    value: '12',
                    label: l10n.nav_my_orders,
                    color: t.accent,
                    onTap: onOrdersTap,
                  ),
                ),
                VerticalDivider(
                  width: 1,
                  color: t.border.withValues(alpha: 0.8),
                ),
                Expanded(
                  child: _StatItem(
                    value: '340',
                    label: l10n.profile_points_label,
                    color: MyColors.goldAccent,
                  ),
                ),
                VerticalDivider(
                  width: 1,
                  color: t.border.withValues(alpha: 0.8),
                ),
                Expanded(
                  child: _StatItem(
                    value: '2',
                    label: l10n.profile_saved_addresses,
                    color: t.accent,
                    onTap: onAddressesTap,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _StatItem extends StatelessWidget {
  final String value;
  final String label;
  final Color color;
  final VoidCallback? onTap;

  const _StatItem({
    required this.value,
    required this.label,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final t = LavelleTheme.of(context);

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 2,
          children: [
            MainText(
              value,
              fontSize: 17,
              fontWeight: FontWeight.w900,
              color: color,
            ),
            MainText(
              label,
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              color: t.subText,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroError extends StatelessWidget {
  final String message;
  final String retryLabel;
  final VoidCallback onRetry;

  const _HeroError({
    required this.message,
    required this.retryLabel,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final t = LavelleTheme.of(context);

    return Column(
      spacing: 10,
      children: [
        MainText(
          message,
          fontSize: 14.5,
          fontWeight: FontWeight.w700,
          color: t.text,
          textAlign: TextAlign.center,
        ),
        InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onRetry,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            decoration: BoxDecoration(
              color: t.accent.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(12),
            ),
            child: MainText(
              retryLabel,
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              color: t.accent,
            ),
          ),
        ),
      ],
    );
  }
}

class _HeroSkeleton extends StatelessWidget {
  const _HeroSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Column(
      spacing: 12,
      children: [
        LavelleSkeleton(height: 20, width: 150),
        LavelleSkeleton(height: 14, width: 110),
        LavelleSkeleton(height: 54, width: double.infinity, radius: 16),
      ],
    );
  }
}
