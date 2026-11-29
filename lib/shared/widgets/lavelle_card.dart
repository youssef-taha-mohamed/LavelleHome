import 'shared_widgets.dart';

class LavelleCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final double radius;
  final Color? color;
  final Color? borderColor;

  const LavelleCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(LavelleSpacing.lg),
    this.onTap,
    this.radius = LavelleRadius.sm,
    this.color,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    final t = LavelleTheme.of(context);
    final r = BorderRadius.circular(radius);

    return Container(
      decoration: BoxDecoration(
        color: color ?? t.card,
        borderRadius: r,
        border: Border.all(color: borderColor ?? t.border),
        boxShadow: [
          BoxShadow(
            color: t.shadow,
            blurRadius: 24,
            spreadRadius: -4,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: r,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}
