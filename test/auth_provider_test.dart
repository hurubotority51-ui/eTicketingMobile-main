import 'package:flutter_test/flutter_test.dart';
import 'package:eTicketing/presentation/providers/auth_provider.dart';
import 'package:eTicketing/data/models/user_model.dart';
import 'package:eTicketing/services/supabase_service.dart';
import 'package:uuid/uuid.dart';

class FakeSupabaseService extends SupabaseService {
  final List<UserModel> users;
  FakeSupabaseService(this.users);

  @override
  Future<List<UserModel>> getAllUsers() async => users;

  @override
  Future<void> createUser(UserModel user) async {
    users.add(user);
  }

  @override
  Future<UserModel?> login(String email, String password) async {
    for (final user in users) {
      if (user.email == email && user.password == password) {
        return user;
      }
    }
    return null;
  }
}

void main() {
  test('generated user id is a valid UUID', () {
    final provider = AuthProvider();
    final id = provider.generateUserId();

    expect(Uuid.isValidUUID(id), isTrue);
  });

  test('register stores email in lowercase and trims whitespace', () async {
    final users = <UserModel>[];
    final provider = AuthProvider(service: FakeSupabaseService(users));

    final result = await provider.register('Alice', '  Alice@Example.com  ', '123456');

    expect(result, isTrue);
    expect(provider.currentUser?.email, 'alice@example.com');
    expect(users.single.email, 'alice@example.com');
  });

  test('login normalizes email before matching', () async {
    final user = UserModel(
      id: '1',
      name: 'Alice',
      email: 'alice@example.com',
      password: '123456',
      role: UserRole.user,
      createdAt: DateTime.now(),
    );
    final provider = AuthProvider(service: FakeSupabaseService([user]));

    final result = await provider.login(' ALICE@EXAMPLE.COM ', '123456');

    expect(result, isTrue);
    expect(provider.currentUser?.id, '1');
  });
}
