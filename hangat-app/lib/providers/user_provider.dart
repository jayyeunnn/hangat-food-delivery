import 'package:flutter_riverpod/flutter_riverpod.dart';

class UserProfile {
  const UserProfile({required this.name, required this.phone});
  final String name;
  final String phone;

  UserProfile copyWith({String? name, String? phone}) =>
      UserProfile(name: name ?? this.name, phone: phone ?? this.phone);
}

class UserNotifier extends StateNotifier<UserProfile> {
  UserNotifier() : super(const UserProfile(name: 'Andi Pratama', phone: '+62 812-0000-0001'));

  void update({String? name, String? phone}) {
    state = state.copyWith(name: name, phone: phone);
  }
}

final userProvider = StateNotifierProvider<UserNotifier, UserProfile>((ref) => UserNotifier());
