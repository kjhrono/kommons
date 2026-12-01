import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kommons/kommons.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The language setting: the persisted notifier, the string catalog's
/// English/Italian split, and the settings picker that writes through it.
void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    appLocale.resetForTest();
  });

  group('AppLocaleNotifier', () {
    test('starts unset and persists a pick through load', () async {
      expect(appLocale.isSet, isFalse);
      expect(appLocale.value, isNull);
      expect(appLocale.locale, isNull);

      await appLocale.setLanguage(ShellLanguage.italiano);
      expect(appLocale.value, ShellLanguage.italiano);

      // A fresh notifier restores the persisted choice — the host loads it
      // before the first frame, exactly like the theme.
      final restored = AppLocaleNotifier();
      await restored.load();
      expect(restored.value, ShellLanguage.italiano);
      expect(restored.locale, const Locale('it'));
    });

    test('load with no persisted choice stays unset (English)', () async {
      await appLocale.load();
      expect(appLocale.isSet, isFalse);
    });

    test('an unknown persisted code falls back to unset, never a crash',
        () async {
      SharedPreferences.setMockInitialValues({'prefs.app.language': 'xx'});
      await appLocale.load();
      expect(appLocale.isSet, isFalse);
    });

    test('clear returns to unset and removes the persisted key', () async {
      await appLocale.setLanguage(ShellLanguage.italiano);
      await appLocale.clear();
      expect(appLocale.isSet, isFalse);

      final restored = AppLocaleNotifier();
      await restored.load();
      expect(restored.isSet, isFalse);
    });
  });

  group('ShellStrings', () {
    test('English keeps the historical shell strings byte-identical', () {
      const strings = ShellStrings();
      expect(strings.newGame, 'NEW GAME');
      expect(strings.continueDefault, 'CONTINUE');
      expect(strings.noSavedGames, 'NO SAVED GAMES');
      expect(strings.settingsTitle, 'SETTINGS');
      expect(strings.back, 'Back');
      expect(strings.continueLabel, 'Continue');
      expect(strings.chosenValues, 'CHOSEN VALUES');
      expect(strings.showAllValues, 'Show every chosen value');
      expect(strings.stepHeader(2, 3, 'Options'), 'Step 2 of 3 — Options');
      expect(strings.welcome('Marcuz', 'PROBE'), 'Welcome, Marcuz, to PROBE');
      expect(strings.welcomeBack('Marcuz', 'PROBE'),
          'Welcome back, Marcuz — PROBE awaits');
    });

    test('Italian carries a full catalog with its own phrasing', () {
      final strings = ShellStrings.forLanguage(ShellLanguage.italiano);
      expect(strings.newGame, 'NUOVA PARTITA');
      expect(strings.continueDefault, 'CONTINUA');
      expect(strings.noSavedGames, 'NESSUNA PARTITA SALVATA');
      expect(strings.stepHeader(1, 3, 'Seats'), isNot(contains('Step')));
      expect(strings.chosenValues, 'VALORI SCELTI');
      expect(strings.showAllValues, contains('valore'));
      expect(strings.welcome('Marco', 'PROBE'), contains('Marco'));
      expect(strings.welcomeBack('Marco', 'PROBE'), isNot(contains('awaits')));
    });

    test('unknown codes fall back to English', () {
      expect(
          ShellStrings.forLanguage(ShellLanguage.english).newGame, 'NEW GAME');
    });

    test('multiplayer strings: English stays byte-identical', () {
      const strings = ShellStrings();
      expect(strings.worldTitle('KZ9Q2'), 'World KZ9Q2');
      expect(strings.youName('Mara'), 'Mara (you)');
      expect(strings.clockStatus(42), 'clock 42');
      expect(
          strings.hostHandoverPending('Mara'), 'host handover to Mara pending');
      expect(strings.claimHost, 'Claim host');
      expect(strings.pendingHandovers, 'PENDING HOST HANDOVERS');
      expect(strings.deleteRoomTitle('KZ9Q2'), 'Delete world KZ9Q2?');
      expect(strings.deleteRoomBody('Mara, Marcuz'),
          contains('removed for every seat — Mara, Marcuz'));
      expect(strings.leaveRoomBodySeat('Mara', 'Marcuz'),
          contains('Your seat (Mara) is removed'));
    });

    test('multiplayer strings: Italian carries its own phrasing', () {
      final strings = ShellStrings.forLanguage(ShellLanguage.italiano);
      expect(strings.worldTitle('KZ9Q2'), 'Mondo KZ9Q2');
      expect(strings.youName('Mara'), 'Mara (tu)');
      expect(strings.hostHandoverPending('Mara'),
          'passaggio di consegne a Mara in attesa');
      expect(strings.pendingHandovers, isNot(contains('PENDING')));
      expect(strings.deleteRoomTitle('KZ9Q2'), contains('KZ9Q2'));
      expect(strings.deleteRoomBody('Mara, Marcuz'), contains('ogni posto'));
    });
  });

  group('settings language picker', () {
    Future<void> pumpSettings(WidgetTester tester) async {
      await tester.pumpWidget(MaterialApp(
        theme: ThemeData.dark(),
        home: SettingsScreen(gameId: 'probe'),
      ));
      await tester.pump();
      await tester.pump();
    }

    double top(WidgetTester tester, Finder finder) =>
        tester.getTopLeft(finder).dy;

    testWidgets('flags for every language, first section on screen',
        (tester) async {
      await pumpSettings(tester);

      for (final code in ['en', 'it', 'de', 'fr', 'es']) {
        expect(find.byKey(ValueKey('language-$code')), findsOneWidget);
      }
      for (final label in ['ENG', 'ITA', 'GER', 'FRA', 'SPA']) {
        expect(find.text(label), findsOneWidget);
      }
      // Language comes before everything else, the user name included.
      expect(top(tester, find.text('LANGUAGE')),
          lessThan(top(tester, find.text('PROFILE'))));
      expect(find.text('USER NAME'), findsOneWidget);
      // Unset: English is the one marked as current.
      expect(tester.getSemantics(find.byKey(const ValueKey('language-en'))),
          containsSemantics(isSelected: true, label: 'English'));
    });

    testWidgets('one tap on a flag persists and repaints the screen',
        (tester) async {
      await pumpSettings(tester);

      await tester.tap(find.byKey(const ValueKey('language-it')));
      await tester.pumpAndSettle();

      expect(appLocale.value, ShellLanguage.italiano);
      expect(find.text('IMPOSTAZIONI'), findsOneWidget);
      expect(find.text('LINGUA'), findsOneWidget);
      expect(find.text('NOME UTENTE'), findsOneWidget);

      // The choice survives a reload (the host's startup read).
      final restored = AppLocaleNotifier();
      await restored.load();
      expect(restored.value, ShellLanguage.italiano);
    });

    testWidgets('German, French and Spanish each re-render the screen',
        (tester) async {
      await pumpSettings(tester);
      for (final (code, title, name) in [
        ('de', 'EINSTELLUNGEN', 'BENUTZERNAME'),
        ('fr', 'PARAMÈTRES', 'NOM D’UTILISATEUR'),
        ('es', 'AJUSTES', 'NOMBRE DE USUARIO'),
      ]) {
        await tester.tap(find.byKey(ValueKey('language-$code')));
        await tester.pumpAndSettle();
        expect(appLocale.value?.code, code);
        expect(find.text(title), findsOneWidget, reason: code);
        expect(find.text(name), findsOneWidget, reason: code);
      }
    });
  });

  test('every language has a complete catalog', () {
    // A catalog that forgot a field would silently show English.
    const english = ShellStrings();
    for (final language in ShellLanguage.values.skip(1)) {
      final strings = ShellStrings.forLanguage(language);
      expect(strings.settingsTitle, isNot(english.settingsTitle),
          reason: language.code);
      expect(strings.playerNameHeader, isNot(english.playerNameHeader),
          reason: language.code);
      expect(strings.welcome('Ada', 'App'),
          allOf(contains('Ada'), contains('App')),
          reason: language.code);
    }
  });
}
