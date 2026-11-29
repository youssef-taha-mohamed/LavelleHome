import 'package:url_launcher/url_launcher.dart';
import '../../../../../shared/widgets/shared_widgets.dart';
import '../../../data/module/my_order_details.dart';

/// بيانات مندوب التوصيل (الاسم + اتصال). تُعرض فقط حين يكون المندوب معيّناً.
class DriverCard extends StatelessWidget {
  final DriverInfo driver;

  const DriverCard({super.key, required this.driver});

  Future<void> _call(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final failText = context.l10n.cannot_make_call;
    final ok = await launchUrl(Uri(scheme: 'tel', path: driver.phone));
    if (!ok) messenger.showSnackBar(SnackBar(content: Text(failText)));
  }

  @override
  Widget build(BuildContext context) {
    final t = LavelleTheme.of(context);
    final l10n = context.l10n;

    return LavelleCard(
      child: Row(
        spacing: 12,
        children: [
          const LavelleIconBadge(icon: Icons.local_shipping_outlined, size: 44),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                MainText(l10n.delivery_worker, fontSize: 12, color: t.subText),
                MainText(
                  driver.name,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: t.text,
                ),
              ],
            ),
          ),
          Material(
            color: MyColors.success.withValues(alpha: 0.12),
            shape: const CircleBorder(),
            child: IconButton(
              tooltip: l10n.call_driver,
              onPressed: () => _call(context),
              icon: const Icon(Icons.call_rounded, color: MyColors.success),
            ),
          ),
        ],
      ),
    );
  }
}
