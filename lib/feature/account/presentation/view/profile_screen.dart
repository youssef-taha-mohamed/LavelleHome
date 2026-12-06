import '../../../../shared/widgets/shared_widgets.dart';
import '../../../address/presentation/view/addresses_screen.dart';
import '../../../auth/presentation/change_password/view/change_password.dart';
import '../../../auth/presentation/login/view/login.dart';
import '../../data/module/user_profile.dart';
import '../../domain/repository/profile_repository.dart';
import '../cubit/profile_cubit.dart';
import '../widgets/account_menu.dart';

/// مسار شاشة التسجيل (RegisterView.routeName)
const String _registerRoute = '/register';

void _comingSoon(BuildContext context, String step) {
  ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text('$step — next step')));
}

/// تبويب "حسابي". للضيف: دعوة لتسجيل الدخول + الإعدادات العامة فقط.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (!isGuestUser) return const _ProfileView(isGuest: true);

    return BlocProvider(
      create: (_) => ProfileCubit(const MockProfileRepository())..load(),
      child: const _ProfileView(isGuest: false),
    );
  }
}

class _ProfileView extends StatelessWidget {
  final bool isGuest;

  const _ProfileView({required this.isGuest});

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.of(context).padding.top;
    final l10n = context.l10n;

    final scrollView = CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(
          child: Stack(
            children: [
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: LavelleHeroBackground(
                  height: topInset + (isGuest ? 150 : 200),
                  showBubbles: false,
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(16, topInset + 16, 16, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 20,
                  children: [
                    if (isGuest) ...[
                      MainText(
                        l10n.nav_profile,
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                      const SizedBox(height: 14),
                      const _GuestCard(),
                    ] else
                      const _ProfileHeader(),

                    // ───── الحساب (للمسجّل فقط) ─────
                    if (!isGuest)
                      AccountMenuGroup(
                        title: l10n.profile_account_section,
                        children: [
                          AccountMenuTile(
                            icon: Icons.person_outline_rounded,
                            title: l10n.profile_personal_info,
                            // TODO(خطوة 20): افتح تعديل البيانات الشخصية
                            onTap: () =>
                                _comingSoon(context, 'Step 20 · Edit profile'),
                          ),
                          AccountMenuTile(
                            icon: Icons.location_on_outlined,
                            title: l10n.profile_saved_addresses,
                            onTap: () => openAddressesManage(context),
                          ),
                          AccountMenuTile(
                            icon: Icons.lock_reset_rounded,
                            title: l10n.profile_change_password,
                            onTap: () => Navigator.of(
                              context,
                            ).pushNamed(ChangePasswordScreen.routeName),
                          ),
                        ],
                      ),

                    // ───── التفضيلات (للجميع) ─────
                    AccountMenuGroup(
                      title: l10n.profile_preferences_section,
                      children: [
                        AccountMenuTile(
                          icon: Icons.translate_rounded,
                          title: l10n.profile_language_theme,
                          // TODO(خطوة 22): افتح اللغة والمظهر
                          onTap: () =>
                              _comingSoon(context, 'Step 22 · Language & theme'),
                        ),
                      ],
                    ),

                    // ───── المساعدة (للجميع) ─────
                    AccountMenuGroup(
                      title: l10n.profile_help_section,
                      children: [
                        AccountMenuTile(
                          icon: Icons.support_agent_rounded,
                          title: l10n.profile_support,
                          // TODO(خطوة 23): افتح الدعم والمعلومات القانونية
                          onTap: () =>
                              _comingSoon(context, 'Step 23 · Support & legal'),
                        ),
                      ],
                    ),

                    // ───── تسجيل الخروج (للمسجّل فقط) ─────
                    if (!isGuest)
                      LavelleCard(
                        padding: EdgeInsets.zero,
                        borderColor: Theme.of(
                          context,
                        ).colorScheme.error.withValues(alpha: 0.25),
                        child: AccountMenuTile(
                          icon: Icons.logout_rounded,
                          title: l10n.logout,
                          isDestructive: true,
                          // TODO(خطوة 24): نافذة تأكيد تسجيل الخروج
                          onTap: () => _comingSoon(context, 'Step 24 · Logout'),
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

    return Material(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: isGuest
          ? scrollView
          : RefreshIndicator(
              onRefresh: () =>
                  context.read<ProfileCubit>().load(silent: true),
              child: scrollView,
            ),
    );
  }
}

// ═════════════════════════════════════════════════════════════
// هيدر المستخدم المسجّل
// ═════════════════════════════════════════════════════════════

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<ProfileCubit>();

    return BlocBuilder<ProfileCubit, ProfileState>(
      builder: (context, state) {
        final profile = state.profile;
        final failed =
            state.status == LavelleViewStatus.error ||
            state.status == LavelleViewStatus.noConnection;
        final loading =
            state.status == LavelleViewStatus.loading && profile == null;

        return Row(
          spacing: 14,
          children: [
            _Avatar(name: profile?.name),
            Expanded(
              child: loading
                  ? const _HeaderSkeleton()
                  : profile != null
                  ? _HeaderInfo(profile: profile)
                  : failed
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 4,
                      children: [
                        MainText(
                          l10n.profile_load_failed,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                        InkWell(
                          onTap: cubit.load,
                          child: MainText(
                            l10n.retry,
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: Colors.white.withValues(alpha: 0.9),
                          ),
                        ),
                      ],
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        );
      },
    );
  }
}

class _Avatar extends StatelessWidget {
  final String? name;

  const _Avatar({this.name});

  @override
  Widget build(BuildContext context) {
    final initial = (name == null || name!.trim().isEmpty)
        ? null
        : name!.trim().substring(0, 1).toUpperCase();

    return Container(
      width: 68,
      height: 68,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: 0.18),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.5),
          width: 1.5,
        ),
      ),
      child: initial == null
          ? const Icon(Icons.person_rounded, color: Colors.white, size: 34)
          : MainText(
              initial,
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
    );
  }
}

class _HeaderInfo extends StatelessWidget {
  final UserProfile profile;

  const _HeaderInfo({required this.profile});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        MainText(
          profile.name,
          fontSize: 20,
          fontWeight: FontWeight.w800,
          color: Colors.white,
        ),
        if (profile.phone != null)
          MainText(
            profile.phone!,
            fontSize: 13.5,
            color: Colors.white.withValues(alpha: 0.9),
            textDirection: TextDirection.ltr,
          ),
        if (profile.email != null)
          MainText(
            profile.email!,
            fontSize: 12.5,
            color: Colors.white.withValues(alpha: 0.8),
            textDirection: TextDirection.ltr,
          ),
      ],
    );
  }
}

class _HeaderSkeleton extends StatelessWidget {
  const _HeaderSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 10,
      children: [
        LavelleSkeleton(height: 18, width: 150),
        LavelleSkeleton(height: 13, width: 110),
      ],
    );
  }
}

// ═════════════════════════════════════════════════════════════
// بطاقة الضيف
// ═════════════════════════════════════════════════════════════

class _GuestCard extends StatelessWidget {
  const _GuestCard();

  @override
  Widget build(BuildContext context) {
    final t = LavelleTheme.of(context);
    final l10n = context.l10n;

    return LavelleCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          Row(
            spacing: 14,
            children: [
              const LavelleIconBadge(
                icon: Icons.person_outline_rounded,
                size: 50,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 4,
                  children: [
                    MainText(
                      l10n.guest_profile_title,
                      fontSize: 17,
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
          LavelleButton(
            title: l10n.login,
            icon: Icons.arrow_forward_rounded,
            onTap: () => Navigator.pushNamed(context, LoginView.routeName),
          ),
          LavelleButton(
            title: l10n.create_new_account,
            variant: LavelleButtonVariant.secondary,
            height: 50,
            onTap: () => Navigator.pushNamed(context, _registerRoute),
          ),
        ],
      ),
    );
  }
}
