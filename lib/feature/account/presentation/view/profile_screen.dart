import '../../../../shared/widgets/shared_widgets.dart';
import '../../../address/presentation/view/addresses_screen.dart';
import '../../../auth/presentation/change_password/view/change_password.dart';
import '../../../auth/presentation/login/view/login.dart';
import '../../../botttom_nav_bar/provider/nav_bar.dart';
import '../../domain/repository/profile_repository.dart';
import '../cubit/profile_cubit.dart';
import '../widgets/profile_guest_card.dart';
import '../widgets/profile_hero_card.dart';
import '../widgets/profile_preferences_bento.dart';
import '../widgets/profile_quick_bento.dart';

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
                  height: topInset + 195,
                  showBubbles: false,
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(10, topInset + 12, 10, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 18,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Row(
                        children: [
                          Expanded(
                            child: MainText(
                              l10n.nav_profile,
                              fontSize: 25,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                            ),
                          ),
                          if (!isGuest)
                            InkWell(
                              borderRadius: BorderRadius.circular(14),
                              onTap: () => _comingSoon(
                                context,
                                'Step 20 · Edit profile',
                              ),
                              child: Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.16),
                                  borderRadius: BorderRadius.circular(13),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.28),
                                  ),
                                ),
                                child: const Icon(
                                  Icons.edit_outlined,
                                  color: Colors.white,
                                  size: 19,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (isGuest)
                      ProfileGuestCard(
                        onLogin: () =>
                            Navigator.pushNamed(context, LoginView.routeName),
                        onRegister: () =>
                            Navigator.pushNamed(context, _registerRoute),
                      )
                    else ...[
                      ProfileHeroCard(
                        onOrdersTap: () => context
                            .read<NavigationProvider>()
                            .changeIndex(NavTab.orders),
                        onAddressesTap: () => openAddressesManage(context),
                      ),
                      ProfileQuickBento(
                        // TODO(خطوة 20): افتح تعديل البيانات الشخصية
                        onEditProfile: () =>
                            _comingSoon(context, 'Step 20 · Edit profile'),
                        onSavedAddresses: () => openAddressesManage(context),
                        onChangePassword: () => Navigator.of(
                          context,
                        ).pushNamed(ChangePasswordScreen.routeName),
                        onRewardsTap: () => context
                            .read<NavigationProvider>()
                            .changeIndex(NavTab.offers),
                      ),
                    ],
                    ProfilePreferencesBento(
                      // TODO(خطوة 22): افتح اللغة والمظهر
                      onLanguageTheme: () =>
                          _comingSoon(context, 'Step 22 · Language & theme'),
                      onInviteFriends: () =>
                          _comingSoon(context, 'Invite friends'),
                      // TODO(خطوة 23): افتح الدعم والمعلومات القانونية
                      onSupport: () =>
                          _comingSoon(context, 'Step 23 · Support & legal'),
                      // TODO(خطوة 24): نافذة تأكيد تسجيل الخروج
                      onLogout: isGuest
                          ? null
                          : () => _comingSoon(context, 'Step 24 · Logout'),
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
