import '../../feature/auth/presentation/login/view/login.dart';
import 'shared_widgets.dart';

/// شاشة كاملة للضيف داخل تبويب يحتاج حساباً (مثل طلباتي)
class LavelleGuestGate extends StatelessWidget {
  final IconData icon;
  final String? message;

  const LavelleGuestGate({
    super.key,
    this.icon = Icons.lock_outline_rounded,
    this.message,
  });

  @override
  Widget build(BuildContext context) {
    return LavelleStateView(
      icon: icon,
      title: context.l10n.guest_gate_title,
      message: message ?? context.l10n.guest_gate_message,
      actionLabel: context.l10n.login,
      onAction: () => Navigator.pushNamed(context, LoginView.routeName),
    );
  }
}

class LavelleStateView extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;

  const LavelleStateView({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final t = LavelleTheme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(LavelleSpacing.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 104,
              height: 104,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: t.accent.withValues(alpha: 0.08),
                border: Border.all(color: t.accent.withValues(alpha: 0.18)),
              ),
              child: Center(
                child: Container(
                  width: 68,
                  height: 68,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LavelleGradients.primary,
                  ),
                  child: Icon(icon, color: Colors.white, size: 32),
                ),
              ),
            ),
            const SizedBox(height: LavelleSpacing.xl),
            MainText(
              title,
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: t.text,
              textAlign: TextAlign.center,
            ),
            if (message != null) ...[
              const SizedBox(height: LavelleSpacing.sm),
              MainText(
                message!,
                fontSize: 13.5,
                color: t.subText,
                textAlign: TextAlign.center,
              ),
            ],
            if (actionLabel != null) ...[
              const SizedBox(height: LavelleSpacing.xl),
              LavelleButton(
                title: actionLabel!,
                onTap: onAction,
                expand: false,
                height: 48,
                variant: LavelleButtonVariant.secondary,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
