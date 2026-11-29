import '../../../../../shared/widgets/shared_widgets.dart';
import '../../../../laundry/presentation/view/laundry_details_screen.dart';
import '../../../../laundry/presentation/view/widgets/lundry_card.dart';
import '../../cubit/search_cubit.dart';
import 'recent_searches_list.dart';

class SearchBody extends StatelessWidget {
  final SearchState state;
  final ValueChanged<String> onPickRecent;
  final VoidCallback onClearSearch;

  const SearchBody({
    super.key,
    required this.state,
    required this.onPickRecent,
    required this.onClearSearch,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<SearchCubit>();

    final Widget body;
    switch (state.phase) {
      case SearchPhase.idle:
        body = state.recent.isEmpty
            ? LavelleStateView(
                icon: Icons.search_rounded,
                title: l10n.search_idle_title,
                message: l10n.search_idle_message,
              )
            : RecentSearchesList(
                items: state.recent,
                onPick: onPickRecent,
                onRemove: cubit.removeRecent,
                onClearAll: cubit.clearRecent,
              );
        break;

      case SearchPhase.loading:
        body = Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Column(
            spacing: 12,
            children: [
              for (var row = 0; row < 2; row++)
                const Row(
                  spacing: 12,
                  children: [
                    Expanded(child: LavelleSkeleton(height: 210, radius: 20)),
                    Expanded(child: LavelleSkeleton(height: 210, radius: 20)),
                  ],
                ),
            ],
          ),
        );
        break;

      case SearchPhase.results:
        final results = state.results;
        body = ListView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(8, 0, 8, 28),
          children: [
            LavelleSectionHeader(
              title: '${l10n.search_results_title} (${results.length})',
            ),
            const SizedBox(height: 14),
            Column(
              spacing: 12,
              children: [
                for (var i = 0; i < results.length; i += 2)
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 12,
                      children: [
                        Expanded(
                          child: LaundryCard.grid(
                            laundry: results[i],
                            onTap: () {
                              cubit.remember(state.query);
                              openLaundryDetails(
                                context,
                                id: results[i].id,
                                preview: results[i],
                              );
                            },
                          ),
                        ),
                        Expanded(
                          child: i + 1 < results.length
                              ? LaundryCard.grid(
                                  laundry: results[i + 1],
                                  onTap: () {
                                    cubit.remember(state.query);
                                    openLaundryDetails(
                                      context,
                                      id: results[i + 1].id,
                                      preview: results[i + 1],
                                    );
                                  },
                                )
                              : const SizedBox.shrink(),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        );
        break;

      case SearchPhase.empty:
        body = LavelleStateView(
          icon: Icons.search_off_rounded,
          title: l10n.no_search_results,
          message: l10n.no_search_results_message,
          actionLabel: l10n.clear_search,
          onAction: onClearSearch,
        );
        break;

      case SearchPhase.error:
        body = LavelleErrorView(onRetry: cubit.retry);
        break;

      case SearchPhase.noConnection:
        body = LavelleErrorView(onRetry: cubit.retry, isNoConnection: true);
        break;
    }

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 220),
      child: KeyedSubtree(key: ValueKey<SearchPhase>(state.phase), child: body),
    );
  }
}
