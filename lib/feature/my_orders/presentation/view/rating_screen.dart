import '../../../../shared/widgets/shared_widgets.dart';
import '../../../botttom_nav_bar/provider/nav_bar.dart';
import '../../../laundry/domain/repository/laundry_repository.dart';
import '../../data/module/order_summary.dart';
import '../../domain/repository/rating_repository.dart';

/// يفتح شاشة التقييم لطلب مكتمل. يمكن تجاوزها بزر الرجوع أو "ليس الآن".
Future<void> openRatingScreen(
  BuildContext context, {
  required OrderSummary order,
  RatingRepository repository = const MockRatingRepository(),
}) {
  return Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => RatingScreen(order: order, repository: repository),
    ),
  );
}

class RatingScreen extends StatefulWidget {
  final OrderSummary order;
  final RatingRepository repository;

  const RatingScreen({
    super.key,
    required this.order,
    this.repository = const MockRatingRepository(),
  });

  @override
  State<RatingScreen> createState() => _RatingScreenState();
}

class _RatingScreenState extends State<RatingScreen> {
  final TextEditingController _comment = TextEditingController();
  int _stars = 0;
  bool _submitting = false;
  bool _done = false;
  String? _error;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = context.l10n;
    final failedText = l10n.rating_failed;
    final offlineText = l10n.no_connection_title;
    final comment = _comment.text.trim();

    FocusScope.of(context).unfocus();
    setState(() {
      _submitting = true;
      _error = null;
    });

    try {
      await widget.repository.submitRating(
        orderId: widget.order.id,
        stars: _stars,
        comment: comment.isEmpty ? null : comment,
      );
      if (mounted) {
        setState(() {
          _submitting = false;
          _done = true;
        });
      }
    } on NoConnectionException {
      _fail(offlineText);
    } catch (_) {
      _fail(failedText);
    }
  }

  void _fail(String message) {
    if (!mounted) return;
    setState(() {
      _submitting = false;
      _error = message;
    });
  }

  /// نهاية المسار: العودة لتبويب "طلباتي" (وهو يحدّث نفسه)
  void _backToOrders() {
    final nav = context.read<NavigationProvider>();
    Navigator.of(context).popUntil((route) => route.isFirst);
    nav.changeIndex(NavTab.orders);
  }

  String _label(int stars) {
    final l10n = context.l10n;
    switch (stars) {
      case 1:
        return l10n.rating_label_1;
      case 2:
        return l10n.rating_label_2;
      case 3:
        return l10n.rating_label_3;
      case 4:
        return l10n.rating_label_4;
      case 5:
        return l10n.rating_label_5;
      default:
        return l10n.rating_select_stars;
    }
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.of(context).padding.top;
    final l10n = context.l10n;
    final t = LavelleTheme.of(context);

    // بعد الإرسال: الرجوع يعني إنهاء المسار والعودة لطلباتي
    return PopScope(
      canPop: !_done && !_submitting,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _done) _backToOrders();
      },
      child: Scaffold(
        bottomNavigationBar: _done
            ? null
            : _SubmitBar(
                isDimmed: _stars == 0,
                isLoading: _submitting,
                onSubmit: () {
                  if (_stars == 0) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(l10n.rating_select_stars)),
                    );
                    return;
                  }
                  _submit();
                },
              ),
        body: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: SingleChildScrollView(
            child: Stack(
              children: [
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: LavelleHeroBackground(
                    height: topInset + (_done ? 120 : 175),
                    showBubbles: false,
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(16, topInset + 8, 16, 28),
                  child: _done
                      ? _ThanksView(onBack: _backToOrders)
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: const _BackButton(),
                            ),
                            const SizedBox(height: 14),
                            MainText(
                              l10n.rate_laundry,
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                            const SizedBox(height: 6),
                            MainText(
                              '${widget.order.laundryName} · #${widget.order.reference}',
                              fontSize: 13.5,
                              color: Colors.white.withValues(alpha: 0.9),
                            ),
                            const SizedBox(height: 26),
                            LavelleCard(
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                spacing: 14,
                                children: [
                                  MainText(
                                    l10n.rating_question,
                                    fontSize: 16.5,
                                    fontWeight: FontWeight.w800,
                                    color: t.text,
                                    textAlign: TextAlign.center,
                                  ),
                                  _Stars(
                                    value: _stars,
                                    onChanged: (v) =>
                                        setState(() => _stars = v),
                                  ),
                                  AnimatedSwitcher(
                                    duration: const Duration(milliseconds: 200),
                                    child: MainText(
                                      _label(_stars),
                                      key: ValueKey<int>(_stars),
                                      fontSize: 14,
                                      fontWeight: _stars == 0
                                          ? FontWeight.w500
                                          : FontWeight.w800,
                                      color: _stars == 0 ? t.subText : t.accent,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 18),
                            MainText(
                              l10n.rating_comment_label,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: t.text,
                            ),
                            const SizedBox(height: 8),
                            _CommentField(controller: _comment),
                            if (_error != null) ...[
                              const SizedBox(height: 12),
                              Row(
                                spacing: 8,
                                children: [
                                  const Icon(
                                    Icons.error_outline_rounded,
                                    size: 18,
                                    color: MyColors.error,
                                  ),
                                  Expanded(
                                    child: MainText(
                                      _error!,
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                      color: MyColors.error,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton();

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () => Navigator.of(context).maybePop(),
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
        ),
        child: const Icon(
          Icons.arrow_back_ios_new_rounded,
          color: Colors.white,
          size: 18,
        ),
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════
// النجوم + التعليق
// ═════════════════════════════════════════════════════════════

class _Stars extends StatelessWidget {
  final int value;
  final ValueChanged<int> onChanged;

  const _Stars({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final t = LavelleTheme.of(context);

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 1; i <= 5; i++)
          InkResponse(
            radius: 28,
            onTap: () => onChanged(i),
            child: AnimatedScale(
              scale: i <= value ? 1.0 : 0.88,
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOutBack,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Icon(
                  i <= value ? Icons.star_rounded : Icons.star_outline_rounded,
                  size: 46,
                  color: i <= value
                      ? MyColors.goldAccent
                      : t.subText.withValues(alpha: 0.4),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _CommentField extends StatelessWidget {
  final TextEditingController controller;

  const _CommentField({required this.controller});

  @override
  Widget build(BuildContext context) {
    final t = LavelleTheme.of(context);
    final radius = BorderRadius.circular(LavelleRadius.md);

    OutlineInputBorder border(Color color) => OutlineInputBorder(
      borderRadius: radius,
      borderSide: BorderSide(color: color),
    );

    return TextField(
      controller: controller,
      maxLines: 4,
      maxLength: 300,
      textInputAction: TextInputAction.newline,
      keyboardType: TextInputType.multiline,
      style: TextStyle(fontSize: 14, color: t.text),
      decoration: InputDecoration(
        hintText: context.l10n.rating_comment_hint,
        hintStyle: TextStyle(fontSize: 13.5, color: t.subText),
        filled: true,
        fillColor: t.card,
        contentPadding: const EdgeInsets.all(16),
        border: border(t.border),
        enabledBorder: border(t.border),
        focusedBorder: border(t.accent),
      ),
    );
  }
}

class _SubmitBar extends StatelessWidget {
  final bool isDimmed;
  final bool isLoading;
  final VoidCallback onSubmit;

  const _SubmitBar({
    required this.isDimmed,
    required this.isLoading,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    final t = LavelleTheme.of(context);
    final l10n = context.l10n;

    return Container(
      decoration: BoxDecoration(
        color: t.card,
        border: Border(top: BorderSide(color: t.border)),
        boxShadow: [
          BoxShadow(
            color: t.shadow,
            blurRadius: 24,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              LavelleButton(
                title: l10n.submit_rating,
                icon: Icons.send_rounded,
                isDimmed: isDimmed,
                isLoading: isLoading,
                onTap: onSubmit,
              ),
              TextButton(
                onPressed: isLoading
                    ? null
                    : () => Navigator.of(context).maybePop(),
                child: MainText(
                  l10n.not_now,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: t.subText,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════
// شكراً لتقييمك
// ═════════════════════════════════════════════════════════════

class _ThanksView extends StatelessWidget {
  final VoidCallback onBack;

  const _ThanksView({required this.onBack});

  @override
  Widget build(BuildContext context) {
    final t = LavelleTheme.of(context);
    final l10n = context.l10n;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 56),
        LavelleCard(
          padding: const EdgeInsets.fromLTRB(22, 28, 22, 22),
          child: Column(
            spacing: 14,
            children: [
              Container(
                width: 84,
                height: 84,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: MyColors.goldAccent.withValues(alpha: 0.16),
                ),
                child: const Icon(
                  Icons.star_rounded,
                  size: 54,
                  color: MyColors.goldAccent,
                ),
              ),
              MainText(
                l10n.rating_thanks_title,
                fontSize: 21,
                fontWeight: FontWeight.w800,
                color: t.text,
                textAlign: TextAlign.center,
              ),
              MainText(
                l10n.rating_thanks_message,
                fontSize: 13.5,
                color: t.subText,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              LavelleButton(title: l10n.back_to_orders, onTap: onBack),
            ],
          ),
        ),
      ],
    );
  }
}
