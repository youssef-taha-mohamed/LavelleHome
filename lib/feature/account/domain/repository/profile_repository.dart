import '../../../laundry/domain/repository/laundry_repository.dart';
import '../../data/module/user_profile.dart';

abstract class ProfileRepository {
  /// يتطلب حساباً مسجلاً (الضيف لا يصل لهذه البيانات)
  Future<UserProfile> fetchProfile();

  /// يُستخدم في تعديل البيانات (خطوة 20)
  Future<UserProfile> updateProfile(UserProfile profile);
}

/// عند الربط الحقيقي يمكن تحويل المستخدم الحالي في AuthenticationProvider
/// إلى UserProfile داخل التنفيذ الحقيقي (الاسم والهاتف والإيميل).
enum ProfileScenario { normal, error, noConnection }

class MockProfileRepository implements ProfileRepository {
  final ProfileScenario scenario;

  const MockProfileRepository({this.scenario = ProfileScenario.normal});

  static UserProfile _current = UserProfile(
    name: 'أحمد محمد',
    phone: '01000000000',
    email: 'ahmed@example.com',
    // userName: "youssef",
    // image:
    //     "https://i.natgeofe.com/n/7947735e-4a6c-4356-83d1-484ee8477757/265647_square.jpg",
    // birthday: DateTime(2004, 1, 1),
    // gender: Gender.male,
    // countryId: 1,
    // notes: "",
    // phoneNumberCode: "01000000000",
    // address: "Cairo",
  );

  @override
  Future<UserProfile> fetchProfile() async {
    await Future.delayed(const Duration(milliseconds: 600));

    switch (scenario) {
      case ProfileScenario.error:
        throw Exception('mock server error');
      case ProfileScenario.noConnection:
        throw const NoConnectionException();
      case ProfileScenario.normal:
        return _current;
    }
  }

  @override
  Future<UserProfile> updateProfile(UserProfile profile) async {
    await Future.delayed(const Duration(milliseconds: 600));
    _current = profile;
    return profile;
  }
}
