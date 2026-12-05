import '../../../../../shared/widgets/shared_widgets.dart';
import '../../../../botttom_nav_bar/provider/nav_bar.dart';
import '../../../../laundry/data/laundry_details.dart';
import '../../../../laundry/presentation/view/laundry_details_screen.dart';
import '../../../../subscriptions/presentation/view/plan_details_screen.dart';
import '../../../../subscriptions/presentation/view/subscription_plans_screen.dart';
import '../../../domain/entities/offer.dart';

/// اشتراك ← عرض الخطة، عرض مرتبط بمغسلة ← عرض المغسلة، عرض عام ← تصفح المغاسل
String offerActionLabel(BuildContext context, Offer offer) {
  final l10n = context.l10n;
  if (offer.kind == OfferKind.subscription) return l10n.view_plan;
  if (offer.laundryId != null) return l10n.view_laundry;
  return l10n.browse_laundries;
}

void runOfferAction(BuildContext context, Offer offer) {
  if (offer.kind == OfferKind.subscription) {
    // خطة محددة ← تفاصيلها، وإلا قائمة خطط المغسلة
    if (offer.planId != null) {
      openPlanDetails(context, planId: offer.planId!);
    } else {
      openSubscriptionPlans(context, laundryId: offer.laundryId);
    }
  } else if (offer.laundryId != null) {
    openLaundryDetails(context, id: offer.laundryId!);
  } else {
    // نرجع للشاشة الرئيسية للتطبيق ثم نفتح تبويب الاستكشاف
    final nav = context.read<NavigationProvider>();
    Navigator.of(context).popUntil((route) => route.isFirst);
    nav.changeIndex(NavTab.home);
  }
}
