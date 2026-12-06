part of 'profile_cubit.dart';

class ProfileState {
  final LavelleViewStatus status; // loading | success | error | noConnection
  final UserProfile? profile;

  const ProfileState({this.status = LavelleViewStatus.loading, this.profile});
}
