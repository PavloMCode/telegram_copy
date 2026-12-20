import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:telegram_frontend/main.dart';
import 'package:telegram_frontend/features/auth/data/auth_api.dart';
import 'package:telegram_frontend/app/navigation/main_section.dart';
import 'package:telegram_frontend/features/chat/screens/chat_screen.dart';
import 'package:telegram_frontend/features/contacts/screens/contact_account_screen.dart';
import 'package:telegram_frontend/features/contacts/screens/contacts_screen.dart';
import 'package:telegram_frontend/features/chat/screens/home_screen.dart';
import 'package:telegram_frontend/features/settings/screens/settings_screen.dart';
import 'package:telegram_frontend/features/settings/screens/settings_screen_account.dart';
import 'package:telegram_frontend/features/settings/screens/settings_screen_notifications.dart';
import 'package:telegram_frontend/features/settings/screens/settings_screen_notifications_exceptions.dart';
import 'package:telegram_frontend/app/shell/app_drawer.dart';

Future<void> openDrawer(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Open navigation menu'));
  await tester.pumpAndSettle();
}

Future<void> selectSection(WidgetTester tester, String title) async {
  await openDrawer(tester);
  await tester.tap(find.widgetWithText(NavigationDrawerDestination, title));
  await tester.pumpAndSettle();
}

void expectMainSection(WidgetTester tester, Type screen) {
  expect(find.byType(screen), findsOneWidget);
  expect(find.byTooltip('Open navigation menu'), findsOneWidget);
  expect(find.byType(BackButton), findsNothing);
  expect(Navigator.of(tester.element(find.byType(screen))).canPop(), isFalse);
}

Future<void> expectDetail(WidgetTester tester, Type screen) async {
  expect(find.byType(screen), findsOneWidget);
  expect(find.byType(BackButton), findsOneWidget);
  expect(find.byTooltip('Open navigation menu'), findsNothing);
  expect(tester.widget<Scaffold>(find.byType(Scaffold)).drawer, isNull);
  await tester.dragFrom(const Offset(1, 300), const Offset(260, 0));
  await tester.pumpAndSettle();
  expect(find.byType(AppDrawer), findsNothing);
  expect(tester.takeException(), isNull);
}

void main() {
  testWidgets('Main sections share a drawer without adding routes', (
    tester,
  ) async {
    await tester.pumpWidget(
      const TelegramApp(initialProfile: AuthProfile('Admin', '+380991234567')),
    );
    await tester.pumpAndSettle();
    expectMainSection(tester, HomeScreen);
    for (final (title, section, screen) in [
      ('Contacts', MainSection.contacts, ContactsScreen),
      ('Settings', MainSection.settings, SettingsScreen),
      ('Chats', MainSection.chats, HomeScreen),
      ('Settings', MainSection.settings, SettingsScreen),
      ('Contacts', MainSection.contacts, ContactsScreen),
    ]) {
      await selectSection(tester, title);
      expectMainSection(tester, screen);
      await openDrawer(tester);
      expect(find.text('Admin'), findsOneWidget);
      expect(find.text('+380991234567'), findsOneWidget);
      expect(find.text('Log out'), findsNothing);
      expect(
        tester.widget<AppDrawer>(find.byType(AppDrawer)).selectedSection,
        section,
      );
      expect(
        tester
            .widget<NavigationDrawer>(find.byType(NavigationDrawer))
            .selectedIndex,
        switch (section) {
          MainSection.chats => 0,
          MainSection.contacts => 1,
          MainSection.settings => 3,
        },
      );
      await tester.tap(find.widgetWithText(NavigationDrawerDestination, title));
      await tester.pumpAndSettle();
      expectMainSection(tester, screen);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('Saved Messages keeps Back and returns to its source section', (
    tester,
  ) async {
    await tester.pumpWidget(
      const TelegramApp(initialProfile: AuthProfile('Admin', '+380991234567')),
    );
    await tester.pumpAndSettle();
    for (final (title, screen) in [
      ('Chats', HomeScreen),
      ('Contacts', ContactsScreen),
      ('Settings', SettingsScreen),
    ]) {
      await selectSection(tester, title);
      await selectSection(tester, 'Saved Messages');
      expect(
        tester.widget<ChatScreen>(find.byType(ChatScreen)).chatId,
        'saved',
      );
      await expectDetail(tester, ChatScreen);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expectMainSection(tester, screen);
    }
  });

  testWidgets('Chats and contact profiles use Back without a drawer', (
    tester,
  ) async {
    await tester.pumpWidget(
      const TelegramApp(initialProfile: AuthProfile('Admin', '+380991234567')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Anna'));
    await tester.pumpAndSettle();
    await expectDetail(tester, ChatScreen);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expectMainSection(tester, HomeScreen);
    await selectSection(tester, 'Contacts');
    await tester.tap(find.widgetWithText(ListTile, 'Anna').first);
    await tester.pumpAndSettle();
    await expectDetail(tester, ContactAccountScreen);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expectMainSection(tester, ContactsScreen);
  });

  testWidgets('Nested settings return through their own screens', (
    tester,
  ) async {
    await tester.pumpWidget(
      const TelegramApp(initialProfile: AuthProfile('Admin', '+380991234567')),
    );
    await tester.pumpAndSettle();
    await selectSection(tester, 'Settings');
    await tester.tap(find.widgetWithText(ListTile, 'Account'));
    await tester.pumpAndSettle();
    await expectDetail(tester, SettingsScreenAccount);
    final nameField = find.byWidgetPredicate(
      (widget) => widget is TextFormField && widget.initialValue == 'Admin',
    );
    final phoneField = find.byWidgetPredicate(
      (widget) =>
          widget is TextFormField && widget.initialValue == '+380991234567',
    );
    expect(nameField, findsOneWidget);
    await tester.scrollUntilVisible(
      phoneField,
      150,
      scrollable: find
          .descendant(
            of: find.byType(ListView),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(phoneField, findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expectMainSection(tester, SettingsScreen);
    await tester.tap(find.widgetWithText(ListTile, 'Notifications'));
    await tester.pumpAndSettle();
    await expectDetail(tester, SettingsScreenNotifications);
    await tester.tap(find.widgetWithText(ListTile, 'Notification exceptions'));
    await tester.pumpAndSettle();
    await expectDetail(tester, SettingsScreenNotificationsExceptions);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await expectDetail(tester, SettingsScreenNotifications);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expectMainSection(tester, SettingsScreen);
  });

  testWidgets(
    'Search keeps query on focus loss and has separate clear and back actions',
    (tester) async {
      await tester.pumpWidget(
        const TelegramApp(
          initialProfile: AuthProfile('Admin', '+380991234567'),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Search'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Anna');
      await tester.pumpAndSettle();
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      expect(
        tester.widget<SearchBar>(find.byType(SearchBar)).controller!.text,
        'Anna',
      );
      expect(find.text('Study Group'), findsNothing);
      await tester.tap(find.byTooltip('Clear search'));
      await tester.pumpAndSettle();
      expect(find.byType(SearchBar), findsOneWidget);
      expect(find.text('Study Group'), findsOneWidget);
      await tester.tap(find.byTooltip('Close search'));
      await tester.pumpAndSettle();
      await selectSection(tester, 'Contacts');
      await tester.tap(find.byTooltip('Search'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Anna');
      await tester.tap(find.byTooltip('Contact actions'));
      await tester.pumpAndSettle();
      expect(find.text('Add contact'), findsOneWidget);
      expect(
        tester.widget<SearchBar>(find.byType(SearchBar)).controller!.text,
        'Anna',
      );
      expect(tester.takeException(), isNull);
    },
  );
}
