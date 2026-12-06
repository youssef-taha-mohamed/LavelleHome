// المسار: lib/feature/account/domain/user_profile.dart

/// بيانات العميل كما تُعرض في "حسابي". الحقول الاختيارية قد لا تتوفر.
class UserProfile {
  final String name;
  final String? phone;
  final String? email;

  const UserProfile({required this.name, this.phone, this.email});
}
