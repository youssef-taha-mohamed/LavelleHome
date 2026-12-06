import '../../../../shared/widgets/shared_widgets.dart';

class ProfilePreferencesBento extends StatelessWidget {
  final VoidCallback onLanguageTheme;
  final VoidCallback onInviteFriends;
  final VoidCallback onSupport;
  final VoidCallback? onLogout;

  const ProfilePreferencesBento({
    super.key,
    required this.onLanguageTheme,
    required this.onInviteFriends,
    required this.onSupport,
    this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    final t = LavelleTheme.of(context);
    final l10n = context.l10n;
    final langCode = Localizations.localeOf(context).languageCode.toUpperCase();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        LavelleSectionHeader(title: l10n.profile_preferences_section),
        LavelleCard(
          padding: EdgeInsets.zero,
          radius: 22,
          child: Column(
            children: [
              _SettingsRow(
                icon: Icons.translate_rounded,
                title: l10n.profile_language_theme,
                trailingBadge: langCode,
                onTap: onLanguageTheme,
              ),
              Divider(
                height: 1,
                indent: 68,
                endIndent: 16,
                color: t.border.withValues(alpha: 0.65),
              ),
              _SettingsRow(
                icon: Icons.card_giftcard_rounded,
                title: l10n.profile_invite_friends,
                onTap: onInviteFriends,
              ),
              Divider(
                height: 1,
                indent: 68,
                endIndent: 16,
                color: t.border.withValues(alpha: 0.65),
              ),
              _SettingsRow(
                icon: Icons.support_agent_rounded,
                title: l10n.profile_support,
                trailingBadge: '24/7',
                onTap: onSupport,
              ),
            ],
          ),
        ),
        if (onLogout != null) ...[
          const SizedBox(height: 6),
          _LogoutButton(onTap: onLogout!),
        ],
      ],
    );
  }
}

class _SettingsRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? trailingBadge;
  final VoidCallback onTap;

  const _SettingsRow({
    required this.icon,
    required this.title,
    this.trailingBadge,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final t = LavelleTheme.of(context);

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        child: Row(
          spacing: 12,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: t.accent.withValues(alpha: 0.09),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 20, color: t.accent),
            ),
            Expanded(
              child: MainText(
                title,
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
                color: t.text,
              ),
            ),
            if (trailingBadge != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: t.accent.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: MainText(
                  trailingBadge!,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: t.accent,
                ),
              ),
            Icon(
              Icons.chevron_right_rounded,
              size: 22,
              color: t.subText.withValues(alpha: 0.6),
            ),
          ],
        ),
      ),
    );
  }
}

class _LogoutButton extends StatelessWidget {
  final VoidCallback onTap;

  const _LogoutButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final err = Theme.of(context).colorScheme.error;
    final radius = BorderRadius.circular(18);

    return Material(
      color: Colors.transparent,
      borderRadius: radius,
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            borderRadius: radius,
            color: err.withValues(alpha: 0.06),
            border: Border.all(color: err.withValues(alpha: 0.22)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 8,
            children: [
              Icon(Icons.logout_rounded, size: 18, color: err),
              MainText(
                context.l10n.logout,
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
                color: err,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
