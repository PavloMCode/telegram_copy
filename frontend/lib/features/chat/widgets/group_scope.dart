import 'package:flutter/material.dart';
import '../data/local_group_store.dart';
import '../../accounts/profile_scope.dart';
import '../../contacts/widgets/contact_scope.dart';
import '../../accounts/account_data_scope.dart';
import '../../auth/auth_session_scope.dart';

class GroupScope extends InheritedWidget {
  const GroupScope({super.key, required this.store, required super.child});
  final LocalGroupStore store;
  static LocalGroupStore? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<GroupScope>()?.store;
  static Widget wrap(BuildContext context, Widget child) {
    final store = maybeOf(context);
    final content = ProfileScope(
      profile: ProfileScope.of(context),
      child: child,
    );
    return AuthSessionScope.wrap(
      context,
      AccountDataScope.wrap(
        context,
        ContactScope.wrap(
          context,
          store == null ? content : GroupScope(store: store, child: content),
        ),
      ),
    );
  }

  @override
  bool updateShouldNotify(GroupScope oldWidget) => oldWidget.store != store;
}
