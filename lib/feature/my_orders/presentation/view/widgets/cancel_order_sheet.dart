import '../../../../../shared/widgets/shared_widgets.dart';
import '../../../../botttom_nav_bar/provider/nav_bar.dart';
import '../../../../laundry/domain/repository/laundry_repository.dart';
import '../../../data/module/order_summary.dart';
import '../../../domain/repository/order_actions_repository.dart';

/// التدفق الكامل للإلغاء: نافذة تأكيد ← تحميل ← نجاح/فشل.
/// عند النجاح يعود التطبيق لتبويب "طلباتي" (وهو يحدّث نفسه عند الظهور).
/// الاستدعاء من أي شاشة: cancelOrderFlow(context, order);
Future<void> cancelOrderFlow(
  BuildContext context,
  OrderSummary order, {
  OrderActionsRepository repository = const MockOrderActionsRepository(),
}) async {
  final navigator = Navigator.of(context);
  final nav = context.read<NavigationProvider>();

  final cancelled = await showLavelleSheet<bool>(
    context,
    title: context.l10n.cancel_order,
    builder: (_) => _CancelSheetBody(order: order, repository: repository),
  );

  if (cancelled == true) {
    navigator.popUntil((route) => route.isFirst);
    nav.changeIndex(NavTab.orders);
  }
}

enum _Phase { confirm, loading, success, failed }

class _CancelSheetBody extends StatefulWidget {
  final OrderSummary order;
  final OrderActionsRepository repository;

  const _CancelSheetBody({required this.order, required this.repository});

  @override
  State<_CancelSheetBody> createState() => _CancelSheetBodyState();
}

class _CancelSheetBodyState extends State<_CancelSheetBody> {
  _Phase _phase = _Phase.confirm;
  String? _error; // نص الفشل (من الـ backend إن وُجد)

  Future<void> _cancel() async {
    final l10n = context.l10n;
    final rejectedText = l10n.cancel_not_allowed;
    final genericText = l10n.cancel_failed;
    final offlineText = l10n.no_connection_title;

    setState(() => _phase = _Phase.loading);
    try {
      await widget.repository.cancelOrder(widget.order.id);
      if (mounted) setState(() => _phase = _Phase.success);
    } on CancellationNotAllowedException catch (e) {
      _fail(e.message ?? rejectedText);
    } on NoConnectionException {
      _fail(offlineText);
    } catch (_) {
      _fail(genericText);
    }
  }

  void _fail(String message) {
    if (!mounted) return;
    setState(() {
      _phase = _Phase.failed;
      _error = message;
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = LavelleTheme.of(context);
    final l10n = context.l10n;

    // أثناء الإرسال لا نسمح بالإغلاق بزر الرجوع
    return PopScope(
      canPop: _phase != _Phase.loading,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 10, 22, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            switch (_phase) {
              _Phase.confirm => _confirmBody(context, t),
              _Phase.loading => _centered(
                const SizedBox(
                  width: 34,
                  height: 34,
                  child: CircularProgressIndicator(strokeWidth: 3),
                ),
                l10n.cancelling_order,
                t,
              ),
              _Phase.success => _centered(
                const Icon(
                  Icons.check_circle_rounded,
                  size: 56,
                  color: MyColors.success,
                ),
                l10n.order_cancelled_success,
                t,
                bold: true,
              ),
              _Phase.failed => _centered(
                Icon(
                  Icons.error_outline_rounded,
                  size: 56,
                  color: Theme.of(context).colorScheme.error,
                ),
                _error ?? l10n.cancel_failed,
                t,
              ),
            },
            const SizedBox(height: 22),
            ..._actions(context),
          ],
        ),
      ),
    );
  }

  Widget _confirmBody(BuildContext context, LavelleTheme t) {
    final l10n = context.l10n;
    final error = Theme.of(context).colorScheme.error;

    return Column(
      spacing: 14,
      children: [
        Icon(Icons.warning_amber_rounded, size: 46, color: error),
        MainText(
          '${l10n.cancel_order} #${widget.order.reference}؟',
          fontSize: 16,
          fontWeight: FontWeight.w800,
          color: t.text,
          textAlign: TextAlign.center,
        ),
        MainText(
          l10n.cancel_order_message,
          fontSize: 13.5,
          color: t.subText,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _centered(
    Widget icon,
    String text,
    LavelleTheme t, {
    bool bold = false,
  }) {
    return Column(
      spacing: 14,
      children: [
        icon,
        MainText(
          text,
          fontSize: bold ? 16 : 14,
          fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
          color: bold ? t.text : t.subText,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  List<Widget> _actions(BuildContext context) {
    final l10n = context.l10n;

    switch (_phase) {
      case _Phase.confirm:
        return [
          // زر خطر بتصميم Material القياسي
          SizedBox(
            height: 52,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.error,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(LavelleRadius.md),
                ),
              ),
              onPressed: _cancel,
              child: MainText(
                l10n.confirm_cancel,
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 10),
          LavelleButton(
            title: l10n.keep_order,
            variant: LavelleButtonVariant.secondary,
            height: 50,
            onTap: () => Navigator.pop(context, false),
          ),
        ];
      case _Phase.loading:
        return const [];
      case _Phase.success:
        return [
          LavelleButton(
            title: l10n.ok,
            onTap: () => Navigator.pop(context, true),
          ),
        ];
      case _Phase.failed:
        return [
          LavelleButton(title: l10n.try_again, onTap: _cancel),
          const SizedBox(height: 10),
          LavelleButton(
            title: l10n.close,
            variant: LavelleButtonVariant.secondary,
            height: 50,
            onTap: () => Navigator.pop(context, false),
          ),
        ];
    }
  }
}
