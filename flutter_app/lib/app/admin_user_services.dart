import 'package:flutter/widgets.dart';

import '../models/admin_user.dart';

/// R1 memasok UserDao yang sama dengan openAuth; tidak membuka database baru.
class AdminUserScope extends InheritedWidget {
  const AdminUserScope({
    super.key,
    required this.repository,
    required super.child,
  });
  final AdminUserRepository? repository;
  static AdminUserRepository? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AdminUserScope>()?.repository;
  static AdminUserRepository read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AdminUserScope>()?.repository ??
      (throw StateError('UserDao admin belum tersedia.'));
  @override
  bool updateShouldNotify(AdminUserScope oldWidget) =>
      !identical(repository, oldWidget.repository);
}
