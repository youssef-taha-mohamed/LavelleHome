import '../../../../shared/widgets/shared_widgets.dart';

class ProfileGuestCard extends StatelessWidget {
  final VoidCallback onLogin;
  final VoidCallback onRegister;

  const ProfileGuestCard({
    super.key,
    required this.onLogin,
    required this.onRegister,
  });

  @override
  Widget build(BuildContext context) {
    final t = LavelleTheme.of(context);
    final l10n = context.l10n;

    return LavelleCard(
      padding: const EdgeInsets.all(20),
      radius: 24,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          Row(
            spacing: 14,
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  gradient: LavelleGradients.primary,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.person_outline_rounded,
                  color: Colors.white,
                  size: 28,
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 4,
                  children: [
                    MainText(
                      l10n.guest_profile_title,
                      fontSize: 17.5,
                      fontWeight: FontWeight.w800,
                      color: t.text,
                    ),
                    MainText(
                      l10n.guest_profile_message,
                      fontSize: 12.5,
                      color: t.subText,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          LavelleButton(
            title: l10n.login,
            icon: Icons.arrow_forward_rounded,
            onTap: onLogin,
          ),
          LavelleButton(
            title: l10n.create_new_account,
            variant: LavelleButtonVariant.secondary,
            height: 50,
            onTap: onRegister,
          ),
        ],
      ),
    );
  }
}
