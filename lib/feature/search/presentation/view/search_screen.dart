import '../../../../shared/widgets/shared_widgets.dart';
import '../../../location/presentation/cubit/location_cubit.dart';
import '../../domain/search_repository.dart';
import '../cubit/search_cubit.dart';
import 'widgets/search_body.dart';
import 'widgets/search_header.dart';

/// شاشة البحث. تُفتح من الرئيسية:
///   Navigator.push(context, MaterialPageRoute(builder: (_) => const LaundrySearchScreen()));
class LaundrySearchScreen extends StatelessWidget {
  static const String routeName = '/laundry-search';

  const LaundrySearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (ctx) => SearchCubit(
        const MockSearchRepository(),
        const MockRecentSearchesStore(),
        currentLocation: () => ctx.read<LocationCubit>().state.selected,
      )..init(),
      child: const _SearchView(),
    );
  }
}

class _SearchView extends StatefulWidget {
  const _SearchView();

  @override
  State<_SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends State<_SearchView> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focus = FocusNode();

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _setText(String text) {
    _controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  void _clear() {
    _controller.clear();
    context.read<SearchCubit>().clear();
    _focus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.of(context).padding.top;
    final cubit = context.read<SearchCubit>();

    return Scaffold(
      body: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: LavelleHeroBackground(
              height: topInset + 120,
              showBubbles: false,
            ),
          ),
          Column(
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(8, topInset + 12, 8, 0),
                child: SearchHeader(
                  controller: _controller,
                  focusNode: _focus,
                  onChanged: cubit.onQueryChanged,
                  onSubmitted: cubit.submit,
                  onClear: _clear,
                ),
              ),
              const SizedBox(height: 22),
              Expanded(
                child: BlocBuilder<SearchCubit, SearchState>(
                  builder: (context, state) => SearchBody(
                    state: state,
                    onPickRecent: (q) {
                      _setText(q);
                      cubit.submit(q);
                      _focus.unfocus();
                    },
                    onClearSearch: _clear,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
