import 'shared_widgets.dart';

enum LavelleButtonVariant { primary, secondary, gold }

class LavelleButton extends StatelessWidget {
  final String title;
  final VoidCallback? onTap;
  final IconData? icon; // أيقونة في نهاية الزر (مثل السهم)
  final bool isLoading;
  final bool isDimmed; // شكل باهت فقط، الضغط يظل يعمل
  final LavelleButtonVariant variant;
  final double height;
  final bool expand;

  const LavelleButton({
    super.key,
    required this.title,
    required this.onTap,
    this.icon,
    this.isLoading = false,
    this.isDimmed = false,
    this.variant = LavelleButtonVariant.primary,
    this.height = 54,
    this.expand = true,
  });

  @override
  Widget build(BuildContext context) {
    final t = LavelleTheme.of(context);
    final radius = BorderRadius.circular(LavelleRadius.md);
    final active = !isDimmed || isLoading;

    late final Color fg;
    BoxDecoration decoration;

    switch (variant) {
      case LavelleButtonVariant.primary:
        fg = Colors.white;
        decoration = BoxDecoration(
          borderRadius: radius,
          gradient: active
              ? LavelleGradients.primary
              : LinearGradient(
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                  colors: [
                    MyColors.primaryColor.withValues(alpha: 0.4),
                    MyColors.primaryContainer.withValues(alpha: 0.4),
                  ],
                ),
          boxShadow: active && !isLoading
              ? [
                  BoxShadow(
                    color: MyColors.primaryColor.withValues(alpha: 0.38),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ]
              : [],
        );
        break;
      case LavelleButtonVariant.secondary:
        fg = t.accent;
        decoration = BoxDecoration(
          borderRadius: radius,
          color: t.accent.withValues(alpha: 0.06),
          border: Border.all(color: t.accent.withValues(alpha: 0.35)),
        );
        break;
      case LavelleButtonVariant.gold:
        fg = t.isDark ? MyColors.goldAccent : MyColors.warning700;
        decoration = BoxDecoration(
          borderRadius: radius,
          color: MyColors.goldAccent.withValues(alpha: 0.1),
          border: Border.all(
            color: MyColors.goldAccent.withValues(alpha: 0.65),
          ),
        );
        break;
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      height: height,
      width: expand ? double.infinity : null,
      decoration: decoration,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: radius,
          onTap: isLoading ? null : onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Center(
              widthFactor: expand ? null : 1,
              child: isLoading
                  ? SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.4,
                        valueColor: AlwaysStoppedAnimation<Color>(fg),
                      ),
                    )
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: MainText(
                              title,
                              fontSize: 15.5,
                              fontWeight: FontWeight.w800,
                              color: fg,
                              letterSpacing: 0.3,
                              maxLines: 1,
                            ),
                          ),
                        ),
                        if (icon != null) ...[
                          const SizedBox(width: 8),
                          Icon(icon, color: fg, size: 19),
                        ],
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
