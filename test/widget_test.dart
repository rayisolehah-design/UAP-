import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:aplikasi_edukasi_tk/main.dart';

Future<void> _enterLearningApp(WidgetTester tester) async {
  await tester.ensureVisible(find.byKey(const ValueKey('welcome-start')));
  await tester.tap(find.byKey(const ValueKey('welcome-start')));
  await tester.pumpAndSettle();
}

Future<void> _launchLearningApp(WidgetTester tester) async {
  await tester.pumpWidget(const MyApp());
  await tester.pumpAndSettle();
  await _enterLearningApp(tester);
}

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
}

void main() {
  testWidgets(
    'shows the welcome screen first and carries its language choice',
    (WidgetTester tester) async {
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();

      expect(find.text('Belajar Seru,\nDunia Ceria!'), findsOneWidget);
      expect(find.byKey(const ValueKey('menu-letters')), findsNothing);
      expect(
        find.bySemanticsLabel('Anak kecil ceria sedang belajar'),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel('Teman kecil ceria belajar bersama'),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel('Anak perempuan ceria sedang belajar'),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel('Teman perempuan ceria memakai pita'),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const ValueKey('welcome-language-EN')));
      await tester.pumpAndSettle();
      expect(find.text('Start Learning'), findsOneWidget);
      await _enterLearningApp(tester);

      expect(find.text('Choose a Learning Menu'), findsOneWidget);
    },
  );

  testWidgets('keeps header and dialogs usable on a short landscape screen', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(320, 240);
    tester.view.devicePixelRatio = 1;
    tester.binding.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(
      tester.binding.platformDispatcher.clearTextScaleFactorTestValue,
    );

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byKey(const ValueKey('welcome-start')), findsOneWidget);
    await _enterLearningApp(tester);
    expect(tester.takeException(), isNull);

    await tester.ensureVisible(find.byKey(const ValueKey('menu-numbers')));
    await tester.tap(find.byKey(const ValueKey('menu-numbers')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('0').last);
    await tester.tap(find.text('0').last);
    await tester.pumpAndSettle();
    expect(find.text('ANGKA'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.ensureVisible(find.text('Berikutnya').last);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.text('ANGKA'));
    await tester.tap(find.byTooltip('Tutup'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const ValueKey('back-to-home')));
    await tester.tap(find.byKey(const ValueKey('back-to-home')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('menu-letters')));
    await tester.tap(find.byKey(const ValueKey('menu-letters')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('category-plants')));
    await tester.tap(find.byKey(const ValueKey('category-plants')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Aa'));
    await tester.tap(find.text('Aa'));
    await tester.pumpAndSettle();
    expect(find.text('HURUF A'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.ensureVisible(find.byKey(const ValueKey('example-Alpukat')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows alphabet lessons and opens a letter', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await _launchLearningApp(tester);

    expect(find.text('Pilih Menu Belajar'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('menu-letters')));
    await tester.pumpAndSettle();
    expect(find.text('Pilih Kategori Kata'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('category-plants')));
    await tester.pumpAndSettle();

    expect(find.text('Aa'), findsOneWidget);
    expect(
      tester.widget<Text>(find.text('Aa')).style?.color,
      const Color(0xFF39445C),
    );
    await tester.tap(find.text('Aa'));
    await tester.pumpAndSettle();

    expect(find.text('HURUF A'), findsOneWidget);
    expect(find.text('Alpukat'), findsNWidgets(3));
    expect(find.text('Dengar huruf'), findsOneWidget);
    expect(find.text('Tumbuhan'), findsOneWidget);
    expect(find.byKey(const ValueKey('example-Alpukat')), findsOneWidget);
    expect(find.byKey(const ValueKey('example-Angsa')), findsNothing);
    expect(find.byKey(const ValueKey('example-Angklung')), findsNothing);
    expect(find.byKey(const ValueKey('plant-photo-a_0')), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('plant-photo-a_0')),
        matching: find.byType(Image),
      ),
      findsNothing,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('plant-photo-a_0')),
        matching: find.byType(CustomPaint),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('plant-photo-a_0')),
        matching: find.byType(AnimatedSwitcher),
      ),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('category-image-plants-a-0')),
      findsNWidgets(2),
    );
    expect(find.byKey(const ValueKey('plant-photo-a_0')), findsOneWidget);
    expect(find.byKey(const ValueKey('plant-photo-a_1')), findsNothing);
    expect(find.byKey(const ValueKey('plant-photo-a_2')), findsNothing);
  });

  testWidgets('navigates to numbers and opens a counting card', (
    WidgetTester tester,
  ) async {
    await _launchLearningApp(tester);
    await tester.tap(find.byKey(const ValueKey('menu-numbers')));
    await tester.pumpAndSettle();

    expect(find.text('Belajar Angka'), findsOneWidget);
    expect(find.text('sepuluh'), findsOneWidget);
    expect(
      tester.widget<Text>(find.text('0').last).style?.color,
      const Color(0xFF39445C),
    );
    await tester.tap(find.text('0').last);
    await tester.pumpAndSettle();

    expect(find.text('ANGKA'), findsOneWidget);
    expect(find.text('Belum ada benda'), findsOneWidget);
    expect(find.text('Hitung bersama'), findsNothing);
    expect(find.text('Dengar angka'), findsOneWidget);
    expect(find.text('Sebelumnya'), findsOneWidget);
    expect(find.text('Berikutnya'), findsOneWidget);

    await tester.tap(find.text('Berikutnya'));
    await tester.pumpAndSettle();
    expect(find.text('Hitung bersama'), findsOneWidget);
  });

  testWidgets('starts a game with answer choices', (WidgetTester tester) async {
    await _launchLearningApp(tester);
    await tester.tap(find.byKey(const ValueKey('menu-games')));
    await tester.pumpAndSettle();
    await _tapVisible(tester, find.text('Gambar dan Kata'));
    await tester.pumpAndSettle();

    expect(find.text('Apa nama gambar ini?'), findsOneWidget);
    expect(find.byKey(const ValueKey('answer-Alpukat')), findsOneWidget);
    expect(find.byKey(const ValueKey('answer-Bola')), findsOneWidget);
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('game-question-visual')))
          .data,
      '🥑',
    );

    await _tapVisible(tester, find.byKey(const ValueKey('answer-Bola')));
    await tester.pump();
    expect(find.text('Coba lagi'), findsOneWidget);
  });

  testWidgets('picture question image matches its English answer', (
    WidgetTester tester,
  ) async {
    await _launchLearningApp(tester);
    await tester.tap(find.byKey(const ValueKey('language-EN')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('menu-games')));
    await tester.pumpAndSettle();
    await _tapVisible(tester, find.byKey(const ValueKey('game-card-picture')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('answer-Avocado')), findsOneWidget);
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('game-question-visual')))
          .data,
      '🥑',
    );
  });

  testWidgets('every game card starts its corresponding game', (
    WidgetTester tester,
  ) async {
    const games = [
      ('picture', 'Gambar dan Kata', 'Alpukat'),
      ('letter', 'Tebak Huruf', 'A'),
      ('object', 'Tebak Benda', 'Bola'),
      ('animal', 'Tebak Hewan', 'Gajah'),
      ('plant', 'Tebak Tumbuhan', 'Melati'),
      ('caseMatch', 'Huruf Besar dan Kecil', 'b'),
      ('counting', 'Angka dan Jumlah', '1'),
      ('numberWord', 'Angka dan Tulisan', 'nol'),
      ('listen', 'Dengar dan Tebak', 'Apel'),
      ('vowel', 'Vokal dan Kata', 'Apel'),
    ];

    await _launchLearningApp(tester);
    await tester.tap(find.byKey(const ValueKey('menu-games')));
    await tester.pumpAndSettle();

    for (final (gameKey, title, correctAnswer) in games) {
      final card = find.byKey(ValueKey('game-card-$gameKey'));
      await tester.ensureVisible(card);
      await tester.pumpAndSettle();
      await tester.tap(card);
      await tester.pumpAndSettle();

      expect(find.text(title), findsOneWidget);
      expect(find.byKey(const ValueKey('back-to-games')), findsOneWidget);
      await _tapVisible(tester, find.byKey(ValueKey('answer-$correctAnswer')));
      await tester.pump();
      expect(find.text('Benar!!!'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('back-to-games')));
      await tester.pumpAndSettle();
    }
  });

  testWidgets('letter quiz visuals and answers follow each target letter', (
    WidgetTester tester,
  ) async {
    await _launchLearningApp(tester);
    await tester.tap(find.byKey(const ValueKey('menu-games')));
    await tester.pumpAndSettle();
    await _tapVisible(tester, find.byKey(const ValueKey('game-card-letter')));
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('game-question-visual')))
          .data,
      'A',
    );
    expect(find.byKey(const ValueKey('answer-A')), findsOneWidget);
    await _tapVisible(tester, find.byKey(const ValueKey('answer-A')));
    await tester.pump();
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('game-question-visual')))
          .data,
      'B',
    );
    expect(find.byKey(const ValueKey('answer-B')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('back-to-games')));
    await tester.pumpAndSettle();
    final caseMatchCard = find.byKey(const ValueKey('game-card-caseMatch'));
    await tester.ensureVisible(caseMatchCard);
    await tester.pumpAndSettle();
    await tester.tap(caseMatchCard);
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('game-question-visual')))
          .data,
      'B',
    );
    expect(find.byKey(const ValueKey('answer-b')), findsOneWidget);
    expect(find.byKey(const ValueKey('answer-a')), findsOneWidget);
    expect(find.byKey(const ValueKey('answer-x')), findsOneWidget);
    await _tapVisible(tester, find.byKey(const ValueKey('answer-b')));
    await tester.pump();
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('game-question-visual')))
          .data,
      'M',
    );
    expect(find.byKey(const ValueKey('answer-m')), findsOneWidget);
  });

  testWidgets('Kucing and Melati use their custom illustrations in menus', (
    WidgetTester tester,
  ) async {
    await _launchLearningApp(tester);
    await tester.tap(find.byKey(const ValueKey('menu-letters')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('category-animals')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('illustration-cat')), findsWidgets);

    await tester.tap(find.byKey(const ValueKey('back-to-categories')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('category-plants')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('category-image-plants-a-0')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('category-image-plants-a-0')),
        matching: find.byType(CustomPaint),
      ),
      findsOneWidget,
    );
  });

  testWidgets('animal and plant quizzes show Kucing and Melati illustrations', (
    WidgetTester tester,
  ) async {
    await _launchLearningApp(tester);
    await tester.tap(find.byKey(const ValueKey('menu-games')));
    await tester.pumpAndSettle();
    await _tapVisible(tester, find.byKey(const ValueKey('game-card-animal')));
    await tester.pumpAndSettle();

    for (final answer in [
      'Gajah',
      'Ayam',
      'Ikan',
      'Sapi',
      'Singa',
      'Zebra',
      'Panda',
      'Penyu',
    ]) {
      await _tapVisible(tester, find.byKey(ValueKey('answer-$answer')).first);
      await tester.pump();
    }

    expect(find.byKey(const ValueKey('illustration-cat')), findsOneWidget);
    expect(find.byKey(const ValueKey('answer-Kucing')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('back-to-games')));
    await tester.pumpAndSettle();
    final plantCard = find.byKey(const ValueKey('game-card-plant'));
    await tester.ensureVisible(plantCard);
    await tester.pumpAndSettle();
    await tester.tap(plantCard);
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('illustration-jasmine')), findsOneWidget);
    expect(find.byKey(const ValueKey('answer-Melati')), findsOneWidget);
    final englishButton = find.byKey(const ValueKey('language-EN'));
    await tester.ensureVisible(englishButton);
    await tester.pumpAndSettle();
    await tester.tap(englishButton);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('illustration-jasmine')), findsOneWidget);
    expect(find.byKey(const ValueKey('answer-Jasmine')), findsOneWidget);
  });

  testWidgets('checks the correct answer after shuffling game choices', (
    WidgetTester tester,
  ) async {
    await _launchLearningApp(tester);
    await tester.tap(find.byKey(const ValueKey('menu-games')));
    await tester.pumpAndSettle();
    await _tapVisible(tester, find.text('Gambar dan Kata'));
    await tester.pumpAndSettle();

    await _tapVisible(tester, find.byKey(const ValueKey('answer-Alpukat')));
    await tester.pump();

    expect(find.text('Benar!!!'), findsOneWidget);
  });

  testWidgets('wrong answers retry three times and shake the question card', (
    WidgetTester tester,
  ) async {
    await _launchLearningApp(tester);
    await tester.tap(find.byKey(const ValueKey('menu-games')));
    await tester.pumpAndSettle();
    await _tapVisible(tester, find.byKey(const ValueKey('game-card-picture')));
    await tester.pumpAndSettle();

    await _tapVisible(tester, find.byKey(const ValueKey('answer-Bola')));
    await tester.pump();
    expect(find.text('Coba lagi'), findsOneWidget);
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('game-question-visual')))
          .data,
      '🥑',
    );
    await tester.pump(const Duration(milliseconds: 50));
    expect(
      tester
          .widget<Transform>(find.byKey(const ValueKey('game-question-shake')))
          .transform
          .storage[12],
      isNot(0),
    );

    await _tapVisible(tester, find.byKey(const ValueKey('answer-Bola')));
    await tester.pump();
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('game-question-visual')))
          .data,
      '🥑',
    );
    await _tapVisible(tester, find.byKey(const ValueKey('answer-Bola')));
    await tester.pump();
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('game-question-visual')))
          .data,
      '🐟',
    );
    expect(find.byKey(const ValueKey('answer-Ikan')), findsOneWidget);

    await _tapVisible(tester, find.byKey(const ValueKey('answer-Bola')));
    await tester.pump();
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('game-question-visual')))
          .data,
      '🐟',
    );
    await _tapVisible(tester, find.byKey(const ValueKey('answer-Ikan')));
    await tester.pump();
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('game-question-visual')))
          .data,
      '🐘',
    );
    expect(find.text('Benar!!!'), findsOneWidget);
  });

  testWidgets('finishes after ten questions with correct and completion text', (
    WidgetTester tester,
  ) async {
    const answers = [
      'Alpukat',
      'Ikan',
      'Gajah',
      'Pisang',
      'Sapi',
      'Melati',
      'Kursi',
      'Zebra',
      'Wortel',
      'Pensil',
    ];

    await _launchLearningApp(tester);
    await tester.tap(find.byKey(const ValueKey('menu-games')));
    await tester.pumpAndSettle();
    await _tapVisible(tester, find.byKey(const ValueKey('game-card-picture')));
    await tester.pumpAndSettle();

    for (final answer in answers) {
      await _tapVisible(tester, find.byKey(ValueKey('answer-$answer')));
      await tester.pump();
    }

    expect(find.text('Yeay, kamu hebat!!!'), findsOneWidget);
    expect(find.text('Benar!!!'), findsNothing);
    expect(find.text('⭐ 10'), findsOneWidget);
    await _tapVisible(tester, find.byKey(const ValueKey('answer-Pensil')));
    await tester.pump();
    expect(find.text('⭐ 10'), findsOneWidget);
  });

  testWidgets('uses English feedback when English is selected', (
    WidgetTester tester,
  ) async {
    await _launchLearningApp(tester);
    await tester.tap(find.byKey(const ValueKey('language-EN')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('menu-games')));
    await tester.pumpAndSettle();
    await _tapVisible(tester, find.byKey(const ValueKey('game-card-picture')));
    await tester.pumpAndSettle();

    await _tapVisible(tester, find.byKey(const ValueKey('answer-Ball')));
    await tester.pump();
    expect(find.text('Try again'), findsOneWidget);
    await _tapVisible(tester, find.byKey(const ValueKey('answer-Avocado')));
    await tester.pump();
    expect(find.text('Correct!!!'), findsOneWidget);

    for (final answer in [
      'Fish',
      'Elephant',
      'Banana',
      'Cow',
      'Jasmine',
      'Chair',
      'Zebra',
      'Carrot',
      'Pencil',
    ]) {
      await _tapVisible(tester, find.byKey(ValueKey('answer-$answer')));
      await tester.pump();
    }

    expect(find.text("Yay, you're amazing!!!"), findsOneWidget);
    expect(find.text('Correct!!!'), findsNothing);
  });

  testWidgets('shows plant names in English when English is selected', (
    WidgetTester tester,
  ) async {
    await _launchLearningApp(tester);
    await tester.tap(find.byKey(const ValueKey('language-EN')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('menu-letters')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('category-plants')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Aa'));
    await tester.pumpAndSettle();

    expect(find.text('Apple'), findsNWidgets(3));
    expect(find.text('Avocado'), findsNothing);
    expect(find.text('Orchid'), findsNothing);
    expect(find.text('Tamarind'), findsNothing);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('plant-photo-a_0')),
        matching: find.byType(Image),
      ),
      findsNothing,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('plant-photo-a_0')),
        matching: find.byType(CustomPaint),
      ),
      findsOneWidget,
    );
  });

  testWidgets('English vowel examples begin with their selected vowel', (
    WidgetTester tester,
  ) async {
    await _launchLearningApp(tester);
    await tester.tap(find.byKey(const ValueKey('language-EN')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('menu-vowels')));
    await tester.pumpAndSettle();

    const examples = {
      'A': ['Apple', 'Ant', 'Astronaut'],
      'I': ['Ice cream', 'Iguana', 'Ink'],
      'U': ['Umbrella', 'Unicorn', 'Uniform'],
      'E': ['Elephant', 'Eagle', 'Egg'],
      'O': ['Orange', 'Octopus', 'Owl'],
    };
    for (final entry in examples.entries) {
      await tester.tap(find.text(entry.key).first);
      await tester.pumpAndSettle();
      for (final word in entry.value) {
        expect(find.text(word), findsOneWidget);
      }
      if (entry.key == 'A') expect(find.text('🧑‍🚀'), findsOneWidget);
      if (entry.key == 'I') expect(find.text('🍦'), findsOneWidget);
      if (entry.key == 'U') expect(find.text('👕'), findsOneWidget);
    }
    expect(
      find.byKey(const ValueKey('vowel-example-illustration-torch')),
      findsNothing,
    );
  });

  testWidgets('shows a torch illustration for Obor in Indonesian vowels', (
    WidgetTester tester,
  ) async {
    await _launchLearningApp(tester);
    await tester.tap(find.byKey(const ValueKey('menu-vowels')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('O').first);
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('vowel-example-illustration-torch')),
      findsOneWidget,
    );
    expect(find.text('Obor'), findsOneWidget);
    expect(find.text('🔥'), findsNothing);
  });

  testWidgets('ID vowel examples and illustrations stay in sync', (
    WidgetTester tester,
  ) async {
    await _launchLearningApp(tester);
    await tester.tap(find.byKey(const ValueKey('menu-vowels')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('E').first);
    await tester.pumpAndSettle();

    expect(find.text('Elang'), findsOneWidget);
    expect(find.text('Ember'), findsOneWidget);
    expect(find.text('Ekor'), findsNothing);
    expect(find.text('Enak'), findsNothing);
    expect(find.text('🧊'), findsOneWidget);
    expect(find.text('🦅'), findsOneWidget);
    expect(find.text('🪣'), findsOneWidget);

    await tester.tap(find.text('I').first);
    await tester.pumpAndSettle();
    expect(find.text('Ibu'), findsOneWidget);
    expect(find.text('👩‍👧'), findsOneWidget);
  });

  testWidgets('named object illustrations follow ID and EN letter words', (
    WidgetTester tester,
  ) async {
    await _launchLearningApp(tester);
    await tester.tap(find.byKey(const ValueKey('language-EN')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('menu-letters')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('category-objects')));
    await tester.pumpAndSettle();

    Future<void> expectIllustration(String letter, String word) async {
      await tester.ensureVisible(
        find.text('$letter${letter.toLowerCase()}').first,
      );
      await tester.pumpAndSettle();
      expect(
        tester.widget<CustomPaint>(
          find.byKey(ValueKey('category-image-objects-$word')),
        ),
        isNotNull,
      );
    }

    for (final (letter, word) in [
      ('O', 'Oven'),
      ('T', 'Table'),
      ('X', 'Xylophone'),
      ('Z', 'Zipper'),
    ]) {
      await expectIllustration(letter, word);
    }

    await tester.ensureVisible(find.byKey(const ValueKey('language-ID')));
    await tester.tap(find.byKey(const ValueKey('language-ID')));
    await tester.pumpAndSettle();
    for (final (letter, word) in [
      ('N', 'Nampan'),
      ('O', 'Oven'),
      ('M', 'Meja'),
      ('X', 'Xylophone (alat musik)'),
      ('Z', 'Zipper (resleting)'),
    ]) {
      await expectIllustration(letter, word);
    }
  });

  testWidgets('object examples have named illustrations in both languages', (
    WidgetTester tester,
  ) async {
    await _launchLearningApp(tester);
    await tester.tap(find.byKey(const ValueKey('menu-letters')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('category-objects')));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Aa'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<Text>(
            find.byKey(const ValueKey('category-image-objects-Api')).last,
          )
          .data,
      '🔥',
    );
    expect(find.text('✨'), findsNothing);
    await tester.tap(find.byTooltip('Tutup'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('language-EN')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Aa'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<Text>(
            find.byKey(const ValueKey('category-image-objects-Anchor')).last,
          )
          .data,
      '⚓',
    );
    expect(find.text('✨'), findsNothing);
  });

  testWidgets('letter examples match the selected language and initial', (
    WidgetTester tester,
  ) async {
    await _launchLearningApp(tester);
    await tester.tap(find.byKey(const ValueKey('language-EN')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('menu-letters')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('category-plants')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Jj'));
    await tester.pumpAndSettle();
    expect(find.text('Jasmine'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('category-image-plants-j-0')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('category-image-plants-j-0')),
        matching: find.byType(CustomPaint),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('category-image-plants-j-0')),
        matching: find.byType(Image),
      ),
      findsNothing,
    );

    await tester.ensureVisible(find.byKey(const ValueKey('language-ID')));
    await tester.tap(find.byKey(const ValueKey('language-ID')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Jj'));
    await tester.pumpAndSettle();
    expect(find.text('Jagung'), findsOneWidget);
    expect(find.text('Jasmine'), findsNothing);

    await tester.ensureVisible(
      find.byKey(const ValueKey('back-to-categories')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('back-to-categories')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('category-animals')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Cc'));
    await tester.pumpAndSettle();
    expect(find.text('Cicak'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const ValueKey('language-EN')));
    await tester.tap(find.byKey(const ValueKey('language-EN')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Cc'));
    await tester.pumpAndSettle();
    expect(find.text('Cat'), findsOneWidget);
    expect(find.byKey(const ValueKey('illustration-cat')), findsOneWidget);

    await tester.ensureVisible(
      find.byKey(const ValueKey('back-to-categories')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('back-to-categories')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('category-objects')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Ee'));
    await tester.pumpAndSettle();
    expect(find.text('Eraser'), findsOneWidget);
    expect(find.text('Ember'), findsNothing);
    await tester.ensureVisible(find.byKey(const ValueKey('language-ID')));
    await tester.tap(find.byKey(const ValueKey('language-ID')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Ee'));
    await tester.pumpAndSettle();
    expect(find.text('Ember'), findsOneWidget);
    expect(find.text('Eraser'), findsNothing);
  });

  testWidgets('switches to English and shows localized game menu', (
    WidgetTester tester,
  ) async {
    await _launchLearningApp(tester);

    await tester.tap(find.byKey(const ValueKey('language-EN')));
    await tester.pumpAndSettle();

    expect(find.text('Choose a Learning Menu'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('menu-games')));
    await tester.pumpAndSettle();

    expect(find.text('Let us Play!'), findsOneWidget);
    expect(find.text('Guess the Letter'), findsOneWidget);
    expect(find.text('Guess the Object'), findsOneWidget);
    expect(find.text('Listen and Guess'), findsOneWidget);
  });
}
