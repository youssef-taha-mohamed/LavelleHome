import '../../../../shared/widgets/shared_widgets.dart';
import '../../../laundry/domain/repository/laundry_repository.dart';
import '../../data/module/user_profile.dart';
import '../../domain/repository/profile_repository.dart';

part 'profile_state.dart';

class ProfileCubit extends Cubit<ProfileState> {
  final ProfileRepository _repository;

  ProfileCubit(this._repository) : super(const ProfileState());

  Future<void> load({bool silent = false}) async {
    if (!silent) emit(ProfileState(profile: state.profile));

    try {
      final profile = await _repository.fetchProfile();
      emit(ProfileState(status: LavelleViewStatus.success, profile: profile));
    } on NoConnectionException {
      emit(
        ProfileState(
          status: LavelleViewStatus.noConnection,
          profile: state.profile,
        ),
      );
    } catch (_) {
      emit(
        ProfileState(status: LavelleViewStatus.error, profile: state.profile),
      );
    }
  }

  /// بعد تعديل البيانات (خطوة 20)
  void setProfile(UserProfile profile) =>
      emit(ProfileState(status: LavelleViewStatus.success, profile: profile));
}
