import '../../../../shared/widgets/shared_widgets.dart';

class ProfileQuickBento extends StatelessWidget {
  final VoidCallback onEditProfile;
  final VoidCallback onSavedAddresses;
  final VoidCallback onChangePassword;
  final VoidCallback onRewardsTap;

  const ProfileQuickBento({
    super.key,
    required this.onEditProfile,
    required this.onSavedAddresses,
    required this.onChangePassword,
    required this.onRewardsTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        _RewardsBanner(onTap: onRewardsTap),
        LavelleSectionHeader(title: l10n.profile_account_section),
        // تخطيط Bento غير متماثل: بطاقة طويلة يمين/يسار + بطاقتان مكدستان
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 10,
            children: [
              Expanded(
                flex: 5,
                child: _TallAddressTile(
                  title: l10n.profile_saved_addresses,
                  onTap: onSavedAddresses,
                ),
              ),
              Expanded(
                flex: 6,
                child: Column(
                  spacing: 10,
                  children: [
                    Expanded(
                      child: _CompactAccountTile(
                        icon: Icons.person_outline_rounded,
                        title: l10n.profile_personal_info,
                        onTap: onEditProfile,
                      ),
                    ),
                    Expanded(
                      child: _CompactAccountTile(
                        icon: Icons.lock_reset_rounded,
                        title: l10n.profile_change_password,
                        onTap: onChangePassword,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _RewardsBanner extends StatelessWidget {
  final VoidCallback onTap;

  const _RewardsBanner({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final radius = BorderRadius.circular(22);

    return Container(
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: LavelleGradients.primary,
        boxShadow: [
          BoxShadow(
            color: MyColors.primaryColor.withValues(alpha: 0.25),
            blurRadius: 18,
            spreadRadius: -4,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Stack(
            children: [
              PositionedDirectional(
                top: -28,
                end: -22,
                child: Container(
                  width: 110,
                  height: 110,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.08),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 10,
                  children: [
                    Row(
                      spacing: 10,
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: MyColors.goldAccent.withValues(alpha: 0.22),
                            border: Border.all(
                              color: MyColors.goldAccent.withValues(alpha: 0.55),
                            ),
                          ),
                          child: const Icon(
                            Icons.stars_rounded,
                            size: 19,
                            color: MyColors.goldAccent,
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 2,
                            children: [
                              MainText(
                                l10n.profile_rewards_title,
                                fontSize: 14.5,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                              MainText(
                                l10n.profile_rewards_subtitle,
                                fontSize: 11.5,
                                color: Colors.white.withValues(alpha: 0.85),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: MainText(
                            '340 ${l10n.profile_points_label}',
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      height: 6,
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.20),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: FractionallySizedBox(
                          widthFactor: 0.85,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: MyColors.goldAccent,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TallAddressTile extends StatelessWidget {
  final String title;
  final VoidCallback onTap;

  const _TallAddressTile({required this.title, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final t = LavelleTheme.of(context);

    return LavelleCard(
      padding: EdgeInsets.zero,
      radius: 22,
      onTap: onTap,
      child: Stack(
        children: [
          PositionedDirectional(
            bottom: -16,
            end: -14,
            child: Icon(
              Icons.location_on_rounded,
              size: 76,
              color: t.accent.withValues(alpha: 0.06),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              spacing: 16,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        gradient: LavelleGradients.primary,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.location_on_outlined,
                        size: 21,
                        color: Colors.white,
                      ),
                    ),
                    Icon(
                      Icons.arrow_outward_rounded,
                      size: 16,
                      color: t.subText.withValues(alpha: 0.7),
                    ),
                  ],
                ),
                MainText(
                  title,
                  fontSize: 14.5,
                  fontWeight: FontWeight.w800,
                  color: t.text,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CompactAccountTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const _CompactAccountTile({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final t = LavelleTheme.of(context);

    return LavelleCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      radius: 18,
      onTap: onTap,
      child: Row(
        spacing: 10,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: t.accent.withValues(alpha: 0.09),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, size: 18, color: t.accent),
          ),
          Expanded(
            child: MainText(
              title,
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: t.text,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
