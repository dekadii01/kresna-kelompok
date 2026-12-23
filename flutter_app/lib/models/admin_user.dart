import 'user.dart';

/// API privat A8; aktor harus berasal sesi admin yang sama dengan caller.
abstract interface class AdminUserRepository {
  Future<List<UserSummary>> listForAdmin(int actorId);
  Future<UserSummary> summaryForAdmin(int actorId, int userId);
  Future<void> setActive(
    int actorId,
    int userId,
    bool active, {
    bool? expectedActive,
  });
  Future<void> deleteUser(int actorId, int userId);
}

class AdminUserFailure implements Exception {
  const AdminUserFailure(this.message);
  final String message;
}
