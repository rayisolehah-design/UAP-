import 'dart:async';
import 'dart:math';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

void main() {
  runApp(const MyApp());
}

const _background = Color(0xFFFFF7E9);
const _panel = Color(0xFFFFFEFA);
const _muted = Color(0xFF756D60);
const _textPrimary = Color(0xFF39445C);
const _primary = Color(0xFF43A879);
const _line = Color(0xFFF0DFC7);
const _palette = [
  Color(0xFFFF857A),
  Color(0xFFFFAD52),
  Color(0xFF74C96B),
  Color(0xFF4DBFA8),
  Color(0xFF9575E5),
];

double _responsiveTextScale(BuildContext context) =>
    max(1.0, MediaQuery.textScalerOf(context).scale(20) / 20);

double _scaledAspectRatio(BuildContext context, double aspectRatio) =>
    aspectRatio / _responsiveTextScale(context);

double _dialogMaxHeight(BuildContext context) {
  final mediaQuery = MediaQuery.of(context);
  return max(0.0, mediaQuery.size.height - mediaQuery.viewInsets.vertical - 24);
}

Widget _responsiveDialogActions(
  BuildContext context,
  Widget first,
  Widget second,
) {
  return LayoutBuilder(
    builder: (context, constraints) {
      final compact =
          constraints.maxWidth < 440 || _responsiveTextScale(context) > 1.25;
      if (compact) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [first, const SizedBox(height: 8), second],
        );
      }
      return Row(
        children: [
          Expanded(child: first),
          const SizedBox(width: 8),
          Expanded(child: second),
        ],
      );
    },
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Teman Belajar',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: _background,
        colorScheme: ColorScheme.fromSeed(
          seedColor: _primary,
          brightness: Brightness.light,
        ),
        textTheme: const TextTheme(
          headlineSmall: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w900,
            color: _textPrimary,
            height: 1.15,
          ),
          titleLarge: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: _textPrimary,
          ),
          bodyLarge: TextStyle(fontSize: 16, color: _textPrimary, height: 1.35),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: _palette[1],
            foregroundColor: _textPrimary,
            padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 18),
            elevation: 2,
            shadowColor: const Color(0x334A6B4E),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: _palette[1],
            foregroundColor: _textPrimary,
            elevation: 2,
            shadowColor: const Color(0x335D784B),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: _textPrimary,
            backgroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            side: const BorderSide(color: _line, width: 1.5),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
          ),
        ),
        iconTheme: const IconThemeData(color: _textPrimary),
      ),
      home: const _WelcomeScreen(),
    );
  }
}

enum _Section { home, letters, vowels, numbers, games }

enum _AppLanguage { indonesia, english }

extension on _AppLanguage {
  String get code => this == _AppLanguage.indonesia ? 'id-ID' : 'en-US';
  String get shortLabel => this == _AppLanguage.indonesia ? 'ID' : 'EN';
}

class _WelcomeScreen extends StatefulWidget {
  const _WelcomeScreen();

  @override
  State<_WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<_WelcomeScreen> {
  _AppLanguage _language = _AppLanguage.indonesia;

  String _text(String indonesian, String english) =>
      _language == _AppLanguage.indonesia ? indonesian : english;

  void _startLearning() {
    Navigator.of(context).pushReplacement<void, void>(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 420),
        pageBuilder: (context, animation, secondaryAnimation) =>
            _LearningHome(initialLanguage: _language),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.025),
                end: Offset.zero,
              ).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const Positioned.fill(
            child: CustomPaint(painter: _WelcomeGardenPainter()),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final wide = constraints.maxWidth >= 760;
                final illustration = _WelcomeIllustration(
                  height: min(380.0, max(220.0, constraints.maxWidth * 0.66)),
                  isEnglish: _language == _AppLanguage.english,
                );
                return SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: min(32.0, constraints.maxWidth * 0.06),
                    vertical: 20,
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: max(0.0, constraints.maxHeight - 40),
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1160),
                        child: wide
                            ? Row(
                                children: [
                                  Expanded(
                                    flex: 5,
                                    child: _welcomeCopy(
                                      context,
                                      centered: false,
                                    ),
                                  ),
                                  const SizedBox(width: 28),
                                  Expanded(flex: 6, child: illustration),
                                ],
                              )
                            : Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  _welcomeCopy(context, centered: true),
                                  const SizedBox(height: 12),
                                  illustration,
                                ],
                              ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _welcomeCopy(BuildContext context, {required bool centered}) {
    final textAlign = centered ? TextAlign.center : TextAlign.start;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: centered
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.72),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withValues(alpha: 0.8)),
          ),
          child: Text(
            _text('TAMAN BELAJAR CERIA', 'HAPPY LEARNING GARDEN'),
            textAlign: textAlign,
            style: const TextStyle(
              color: Color(0xFF338D8D),
              fontSize: 12,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.1,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          _text(
            'Belajar Seru,\nDunia Ceria!',
            'Learn and Play\nin a Bright World!',
          ),
          textAlign: textAlign,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            color: const Color(0xFF174E72),
            fontSize: 42,
            height: 1.08,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 12),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Text(
            _text(
              'Ayo jelajahi huruf, angka, hewan, tumbuhan, dan benda sambil bermain!',
              'Explore letters, numbers, animals, plants, and objects while you play!',
            ),
            textAlign: textAlign,
            style: const TextStyle(
              color: Color(0xFF3D6674),
              fontSize: 17,
              height: 1.5,
            ),
          ),
        ),
        const SizedBox(height: 24),
        Wrap(
          alignment: centered ? WrapAlignment.center : WrapAlignment.start,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            Text(
              _text('Bahasa', 'Language'),
              style: const TextStyle(
                color: Color(0xFF315D6E),
                fontWeight: FontWeight.w800,
              ),
            ),
            for (final language in _AppLanguage.values)
              OutlinedButton(
                key: ValueKey('welcome-language-${language.shortLabel}'),
                onPressed: () => setState(() => _language = language),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(54, 44),
                  foregroundColor: const Color(0xFF174E72),
                  backgroundColor: _language == language
                      ? Colors.white
                      : Colors.white.withValues(alpha: 0.48),
                  side: BorderSide(
                    color: _language == language
                        ? const Color(0xFF2EAAE2)
                        : Colors.white.withValues(alpha: 0.9),
                    width: _language == language ? 2 : 1,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                child: Text(
                  language.shortLabel,
                  style: const TextStyle(fontWeight: FontWeight.w900),
                ),
              ),
          ],
        ),
        const SizedBox(height: 18),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              key: const ValueKey('welcome-start'),
              onPressed: _startLearning,
              icon: const Icon(Icons.play_arrow_rounded, size: 30),
              label: Text(
                _text('Mulai Belajar', 'Start Learning'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF26A9E0),
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(62),
                elevation: 5,
                shadowColor: const Color(0x5533849D),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _WelcomeIllustration extends StatelessWidget {
  const _WelcomeIllustration({required this.height, required this.isEnglish});

  final double height;
  final bool isEnglish;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final compact = width < 380;
        final childScale = compact ? 0.78 : 1.0;
        return SizedBox(
          height: height,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: width * 0.10,
                right: width * 0.06,
                top: height * 0.07,
                bottom: height * 0.04,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.28),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.82),
                      width: 2,
                    ),
                    borderRadius: BorderRadius.circular(38),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x24427A72),
                        blurRadius: 22,
                        offset: Offset(0, 12),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                left: width * 0.03,
                bottom: height * 0.015,
                child: _WelcomeChild(
                  size: height * 0.78 * childScale,
                  isEnglish: isEnglish,
                ),
              ),
              Positioned(
                left: width * (compact ? 0.29 : 0.30),
                bottom: height * 0.025,
                child: _WelcomeChild(
                  size: height * 0.52 * childScale,
                  isEnglish: isEnglish,
                  isSecond: true,
                ),
              ),
              Positioned(
                left: width * (compact ? 0.44 : 0.50),
                bottom: height * 0.025,
                child: _WelcomeChild(
                  size: height * 0.50 * childScale,
                  isEnglish: isEnglish,
                  isGirl: true,
                ),
              ),
              Positioned(
                left: width * (compact ? 0.60 : 0.68),
                bottom: height * 0.025,
                child: _WelcomeChild(
                  size: height * 0.43 * childScale,
                  isEnglish: isEnglish,
                  isSecond: true,
                  isGirl: true,
                ),
              ),
              Positioned(
                right: width * 0.02,
                bottom: height * 0.06,
                child: _WelcomeMascot(
                  emoji: '🐻',
                  label: isEnglish ? 'A friendly bear' : 'Beruang ramah',
                  size: height * 0.24,
                ),
              ),
              Positioned(
                right: width * 0.09,
                top: height * 0.12,
                child: _WelcomeMascot(
                  emoji: '🐰',
                  label: isEnglish ? 'A happy rabbit' : 'Kelinci ceria',
                  size: height * 0.27,
                ),
              ),
              Positioned(
                left: width * 0.47,
                top: height * 0.10,
                child: _WelcomeMascot(
                  emoji: '🦋',
                  label: isEnglish ? 'A butterfly' : 'Kupu-kupu',
                  size: height * 0.18,
                ),
              ),
              Positioned(
                left: width * 0.48,
                top: height * 0.30,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 13,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.9),
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x1F3C6971),
                        blurRadius: 8,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Text(
                    isEnglish ? 'Let us play!' : 'Ayo belajar!',
                    style: const TextStyle(
                      color: Color(0xFF338D8D),
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
              Positioned(
                right: width * 0.37,
                bottom: height * 0.08,
                child: const Icon(
                  Icons.auto_awesome_rounded,
                  color: Color(0xFFFFC857),
                  size: 28,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _WelcomeMascot extends StatelessWidget {
  const _WelcomeMascot({
    required this.emoji,
    required this.label,
    required this.size,
  });

  final String emoji;
  final String label;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      image: true,
      child: SizedBox(
        width: size,
        height: size,
        child: FittedBox(
          fit: BoxFit.contain,
          child: Text(emoji, style: TextStyle(fontSize: size * 0.8)),
        ),
      ),
    );
  }
}

class _WelcomeChild extends StatelessWidget {
  const _WelcomeChild({
    required this.size,
    required this.isEnglish,
    this.isSecond = false,
    this.isGirl = false,
  });

  final double size;
  final bool isEnglish;
  final bool isSecond;
  final bool isGirl;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: isEnglish
          ? isGirl
                ? isSecond
                      ? 'A cheerful girl with a bow'
                      : 'A happy girl learning'
                : isSecond
                ? 'A second happy child learning'
                : 'A happy child learning'
          : isGirl
          ? isSecond
                ? 'Teman perempuan ceria memakai pita'
                : 'Anak perempuan ceria sedang belajar'
          : isSecond
          ? 'Teman kecil ceria belajar bersama'
          : 'Anak kecil ceria sedang belajar',
      image: true,
      child: SizedBox(
        width: size * 0.56,
        height: size,
        child: CustomPaint(
          painter: _WelcomeChildPainter(isSecond: isSecond, isGirl: isGirl),
        ),
      ),
    );
  }
}

class _WelcomeChildPainter extends CustomPainter {
  const _WelcomeChildPainter({this.isSecond = false, this.isGirl = false});

  final bool isSecond;
  final bool isGirl;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100, size.height / 180);

    final skin = Paint()
      ..color = isSecond ? const Color(0xFFB97855) : const Color(0xFFF2B98C);
    final hair = Paint()
      ..color = isGirl
          ? (isSecond ? const Color(0xFF3D2B3D) : const Color(0xFF604331))
          : isSecond
          ? const Color(0xFF2F3548)
          : const Color(0xFF604331);
    final dark = Paint()..color = const Color(0xFF3B3B48);
    final shirt = Paint()
      ..color = isGirl
          ? (isSecond ? const Color(0xFFF18FB5) : const Color(0xFFFFA6C8))
          : isSecond
          ? const Color(0xFF78D6B5)
          : const Color(0xFFFFC857);
    final overalls = Paint()
      ..color = isGirl
          ? (isSecond ? const Color(0xFF7662B5) : const Color(0xFF9A76D2))
          : isSecond
          ? const Color(0xFF8873CC)
          : const Color(0xFF36A9C9);
    final pants = Paint()
      ..color = isSecond ? const Color(0xFF4A9A75) : const Color(0xFF4E77A8);
    final shoes = Paint()
      ..color = isSecond ? const Color(0xFF55434F) : const Color(0xFF654B47);

    canvas.drawOval(
      const Rect.fromLTWH(13, 165, 74, 12),
      Paint()..color = const Color(0x332D774A),
    );
    canvas.drawLine(
      const Offset(38, 130),
      const Offset(34, 160),
      Paint()
        ..color = pants.color
        ..strokeWidth = 13
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawLine(
      const Offset(62, 130),
      const Offset(66, 160),
      Paint()
        ..color = pants.color
        ..strokeWidth = 13
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(17, 155, 27, 14),
        const Radius.circular(7),
      ),
      shoes,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(57, 155, 27, 14),
        const Radius.circular(7),
      ),
      shoes,
    );

    final arm = Paint()
      ..color = skin.color
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(27, 91), const Offset(10, 119), arm);
    canvas.drawLine(const Offset(73, 91), const Offset(90, 116), arm);
    canvas.drawPath(
      Path()
        ..moveTo(30, 78)
        ..quadraticBezierTo(50, 70, 70, 78)
        ..lineTo(82, 133)
        ..quadraticBezierTo(50, 143, 18, 133)
        ..close(),
      shirt,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(31, 98, 38, 38),
        const Radius.circular(11),
      ),
      overalls,
    );
    canvas.drawLine(
      const Offset(37, 100),
      const Offset(42, 84),
      Paint()
        ..color = overalls.color
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawLine(
      const Offset(63, 100),
      const Offset(58, 84),
      Paint()
        ..color = overalls.color
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(const Offset(39, 101), 2.4, shirt);
    canvas.drawCircle(const Offset(61, 101), 2.4, shirt);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(42, 66, 16, 20),
        const Radius.circular(6),
      ),
      skin,
    );

    canvas.drawCircle(const Offset(28, 48), 8, skin);
    canvas.drawCircle(const Offset(72, 48), 8, skin);
    if (isGirl) {
      canvas.drawCircle(const Offset(23, 38), 11, hair);
      canvas.drawCircle(const Offset(77, 38), 11, hair);
    }
    canvas.drawOval(const Rect.fromLTWH(25, 22, 50, 57), skin);
    final hairstyle = Path()
      ..moveTo(25, 50)
      ..quadraticBezierTo(19, 34, 28, 23)
      ..quadraticBezierTo(37, 9, 54, 17)
      ..quadraticBezierTo(75, 15, 77, 35)
      ..lineTo(72, 47)
      ..quadraticBezierTo(65, 38, 60, 33)
      ..quadraticBezierTo(50, 44, 32, 38)
      ..close();
    canvas.drawPath(hairstyle, hair);
    if (isGirl) {
      final bow = Paint()
        ..color = isSecond ? const Color(0xFFFFD166) : const Color(0xFFFF6B9E);
      canvas.drawCircle(const Offset(69, 24), 4, bow);
      canvas.drawCircle(const Offset(77, 24), 4, bow);
      canvas.drawCircle(
        const Offset(73, 24),
        2.2,
        Paint()..color = const Color(0xFFFFFFFF),
      );
    }
    canvas.drawCircle(const Offset(40, 50), 2.4, dark);
    canvas.drawCircle(const Offset(60, 50), 2.4, dark);
    canvas.drawCircle(
      const Offset(33, 59),
      4,
      Paint()..color = const Color(0x66F07879),
    );
    canvas.drawCircle(
      const Offset(67, 59),
      4,
      Paint()..color = const Color(0x66F07879),
    );
    canvas.drawArc(
      const Rect.fromLTWH(42, 55, 16, 12),
      0.15,
      pi - 0.3,
      false,
      Paint()
        ..color = const Color(0xFF854C40)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(const Offset(50, 57), 2, Paint()..color = skin.color);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _WelcomeChildPainter oldDelegate) =>
      isSecond != oldDelegate.isSecond || isGirl != oldDelegate.isGirl;
}

class _WelcomeGardenPainter extends CustomPainter {
  const _WelcomeGardenPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final sky = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF9FE8F0), Color(0xFFD8F6E8)],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, sky);

    final cloud = Paint()..color = Colors.white.withValues(alpha: 0.64);
    _drawCloud(canvas, Offset(size.width * 0.12, size.height * 0.16), 1, cloud);
    _drawCloud(
      canvas,
      Offset(size.width * 0.76, size.height * 0.24),
      0.78,
      cloud,
    );
    _drawCloud(
      canvas,
      Offset(size.width * 0.49, size.height * 0.08),
      0.52,
      cloud,
    );

    final distantHill = Paint()..color = const Color(0xFF9ADFA8);
    final distantPath = Path()
      ..moveTo(0, size.height * 0.70)
      ..cubicTo(
        size.width * 0.22,
        size.height * 0.56,
        size.width * 0.42,
        size.height * 0.78,
        size.width * 0.62,
        size.height * 0.66,
      )
      ..cubicTo(
        size.width * 0.80,
        size.height * 0.56,
        size.width * 0.91,
        size.height * 0.63,
        size.width,
        size.height * 0.58,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(distantPath, distantHill);

    final grass = Paint()..color = const Color(0xFF83D66A);
    final grassPath = Path()
      ..moveTo(0, size.height * 0.78)
      ..cubicTo(
        size.width * 0.27,
        size.height * 0.69,
        size.width * 0.48,
        size.height * 0.84,
        size.width * 0.70,
        size.height * 0.75,
      )
      ..cubicTo(
        size.width * 0.84,
        size.height * 0.70,
        size.width * 0.93,
        size.height * 0.74,
        size.width,
        size.height * 0.68,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(grassPath, grass);

    _drawTree(canvas, Offset(size.width * 0.07, size.height * 0.70), 0.74);
    _drawTree(canvas, Offset(size.width * 0.91, size.height * 0.72), 0.62);
    _drawBush(canvas, Offset(size.width * 0.28, size.height * 0.86), 0.8);
    _drawBush(canvas, Offset(size.width * 0.78, size.height * 0.88), 0.65);
    _drawFlower(canvas, Offset(size.width * 0.18, size.height * 0.91), 0.8);
    _drawFlower(canvas, Offset(size.width * 0.68, size.height * 0.94), 0.65);
    canvas.drawCircle(
      Offset(size.width * 0.50, size.height * 0.88),
      3,
      Paint()..color = const Color(0xFFFFF1A8),
    );
  }

  void _drawCloud(Canvas canvas, Offset center, double scale, Paint paint) {
    canvas.drawOval(
      Rect.fromCenter(center: center, width: 96 * scale, height: 27 * scale),
      paint,
    );
    canvas.drawCircle(
      center.translate(-23 * scale, -7 * scale),
      17 * scale,
      paint,
    );
    canvas.drawCircle(
      center.translate(1 * scale, -15 * scale),
      23 * scale,
      paint,
    );
    canvas.drawCircle(
      center.translate(25 * scale, -5 * scale),
      16 * scale,
      paint,
    );
  }

  void _drawTree(Canvas canvas, Offset ground, double scale) {
    final trunk = Paint()..color = const Color(0xFFC88865);
    final crown = Paint()..color = const Color(0xFF69C684);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          ground.dx - 5 * scale,
          ground.dy - 82 * scale,
          10 * scale,
          84 * scale,
        ),
        Radius.circular(5 * scale),
      ),
      trunk,
    );
    canvas.drawCircle(ground.translate(0, -89 * scale), 31 * scale, crown);
    canvas.drawCircle(
      ground.translate(-20 * scale, -75 * scale),
      22 * scale,
      Paint()..color = const Color(0xFF79D58A),
    );
    canvas.drawCircle(
      ground.translate(19 * scale, -75 * scale),
      23 * scale,
      Paint()..color = const Color(0xFF59BC79),
    );
  }

  void _drawBush(Canvas canvas, Offset ground, double scale) {
    final paint = Paint()..color = const Color(0xFF52B879);
    canvas.drawCircle(ground.translate(-16 * scale, 0), 12 * scale, paint);
    canvas.drawCircle(ground.translate(0, -6 * scale), 17 * scale, paint);
    canvas.drawCircle(ground.translate(17 * scale, 0), 12 * scale, paint);
  }

  void _drawFlower(Canvas canvas, Offset center, double scale) {
    final petal = Paint()..color = const Color(0xFFFFF4C8);
    for (var index = 0; index < 5; index++) {
      final angle = index * pi * 2 / 5;
      canvas.drawCircle(
        center.translate(cos(angle) * 5 * scale, sin(angle) * 5 * scale),
        3 * scale,
        petal,
      );
    }
    canvas.drawCircle(
      center,
      2.2 * scale,
      Paint()..color = const Color(0xFFFFB64D),
    );
  }

  @override
  bool shouldRepaint(covariant _WelcomeGardenPainter oldDelegate) => false;
}

enum _Category { plants, animals, objects }

extension on _Category {
  String get title => switch (this) {
    _Category.plants => 'Tumbuhan',
    _Category.animals => 'Hewan',
    _Category.objects => 'Benda',
  };

  String titleFor(_AppLanguage language) => language == _AppLanguage.indonesia
      ? title
      : switch (this) {
          _Category.plants => 'Plants',
          _Category.animals => 'Animals',
          _Category.objects => 'Objects',
        };

  String get emoji => switch (this) {
    _Category.plants => '🌱',
    _Category.animals => '🐻',
    _Category.objects => '🎒',
  };

  Color get color => switch (this) {
    _Category.plants => _palette[3],
    _Category.animals => _palette[1],
    _Category.objects => const Color(0xFFFF4DA6),
  };

  IconData get icon => switch (this) {
    _Category.plants => Icons.eco_rounded,
    _Category.animals => Icons.pets_rounded,
    _Category.objects => Icons.toys_rounded,
  };
}

String _englishWord(String word) {
  const translations = <String, String>{
    'Tumbuhan': 'Plants',
    'Hewan': 'Animals',
    'Benda': 'Objects',
    'Huruf': 'Letters',
    'Vokal': 'Vowels',
    'Angka': 'Numbers',
    'Main': 'Games',
    'Apel': 'Apple',
    'Awan': 'Cloud',
    'Itik': 'Duck',
    'Ibu': 'Mother',
    'Ular': 'Snake',
    'Udang': 'Shrimp',
    'Es': 'Ice',
    'Ekor': 'Tail',
    'Enak': 'Delicious',
    'Obat': 'Medicine',
    'Ombak': 'Wave',
    'Obor': 'Torch',
    'Pir': 'Pear',
    'Jeruk Nipis': 'Lime',
    'Persik': 'Peach',
    'Ceri': 'Cherry',
    'Stroberi': 'Strawberry',
    'Bluberi': 'Blueberry',
    'Delima': 'Pomegranate',
    'Buah Ara (tin)': 'Fig',
    'Ikan': 'Fish',
    'Bola': 'Ball',
    'Gajah': 'Elephant',
    'Pisang': 'Banana',
    'Sapi': 'Cow',
    'Melati': 'Jasmine',
    'Kursi': 'Chair',
    'Zebra': 'Zebra',
    'Pensil': 'Pencil',
    'Rumah': 'House',
    'Topi': 'Hat',
    'Buku': 'Book',
    'Alpukat': 'Avocado',
    'Anggrek': 'Orchid',
    'Asam Jawa': 'Tamarind',
    'Bayam': 'Spinach',
    'Bambu': 'Bamboo',
    'Bunga Matahari': 'Sunflower',
    'Cokelat (pohon kakao)': 'Cacao tree',
    'Cabai': 'Chili pepper',
    'Cengkeh': 'Clove',
    'Durian': 'Durian',
    'Dandelion': 'Dandelion',
    'Daun Bawang': 'Spring onion',
    'Edelweis': 'Edelweiss',
    'Eboni': 'Ebony',
    'Enau': 'Sugar palm',
    'Flamboyan': 'Flame tree',
    'Ficus (beringin)': 'Banyan tree',
    'Frambos': 'Raspberry',
    'Gandum': 'Wheat',
    'Gaharu': 'Agarwood',
    'Gelugur (asam gelugur)': 'Garcinia',
    'Harendong': 'Melastoma',
    'Haworthia': 'Haworthia',
    'Hops': 'Hops',
    'Ilalang': 'Cogon grass',
    'Iles-iles': 'Konjac',
    'Indigo': 'Indigo plant',
    'Jagung': 'Corn',
    'Jeruk': 'Orange',
    'Jambu': 'Guava',
    'Kelapa': 'Coconut',
    'Kaktus': 'Cactus',
    'Kentang': 'Potato',
    'Lobak': 'Radish',
    'Lumut': 'Moss',
    'Lavender': 'Lavender',
    'Mangga': 'Mango',
    'Melinjo': 'Gnetum',
    'Nangka': 'Jackfruit',
    'Nanas': 'Pineapple',
    'Nilam': 'Patchouli',
    'Opium': 'Opium poppy',
    'Oncom (dari kedelai)': 'Soybean ferment',
    'Orchid (anggrek)': 'Orchid',
    'Padi': 'Rice plant',
    'Pepaya': 'Papaya',
    'Quince (buah mirip pir)': 'Quince',
    'Rambutan': 'Rambutan',
    'Rimbang': 'Turkey berry',
    'Rosa (mawar)': 'Rose',
    'Srikaya': 'Sugar apple',
    'Sawi': 'Mustard greens',
    'Selada': 'Lettuce',
    'Tomat': 'Tomato',
    'Terong': 'Eggplant',
    'Tebu': 'Sugarcane',
    'Ubi': 'Sweet potato',
    'Ulin': 'Borneo ironwood',
    'Urang-aring': 'False daisy',
    'Vanili': 'Vanilla',
    'Vicia': 'Vetch',
    'Vinca': 'Periwinkle',
    'Waru': 'Sea hibiscus',
    'Wijaya Kusuma': 'Queen of the night cactus',
    'Wortel': 'Carrot',
    'Xanthium': 'Xanthium',
    'Yarrow': 'Yarrow',
    'Yacón': 'Yacon',
    'Yac?n': 'Yacon',
    'Ylang-ylang': 'Ylang-ylang',
    'Zaitun': 'Olive',
    'Zinnia': 'Zinnia',
    'Zamio': 'ZZ plant',
    'Anjing': 'Dog',
    'Ayam': 'Chicken',
    'Angsa': 'Goose',
    'Bebek': 'Duck',
    'Burung': 'Bird',
    'Buaya': 'Crocodile',
    'Cicak': 'Lizard',
    'Cacing': 'Worm',
    'Cumi-cumi': 'Squid',
    'Domba': 'Sheep',
    'Dolphin (lumba-lumba)': 'Dolphin',
    'Dinosaurus': 'Dinosaur',
    'Elang': 'Eagle',
    'Ekor Kuning (ikan)': 'Yellowtail',
    'Enchidna': 'Echidna',
    'Flamingo': 'Flamingo',
    'Fennec (rubah)': 'Fennec fox',
    'Fosil': 'Fossil',
    'Gurita': 'Octopus',
    'Gelatik': 'Java finch',
    'Hiu': 'Shark',
    'Hamster': 'Hamster',
    'Iguana': 'Iguana',
    'Impala': 'Impala',
    'Jerapah': 'Giraffe',
    'Jaguar': 'Jaguar',
    'Jelatang (ubur-ubur kotak)': 'Box jellyfish',
    'Kuda': 'Horse',
    'Kambing': 'Goat',
    'Kucing': 'Cat',
    'Harimau': 'Tiger',
    'Kelinci': 'Rabbit',
    'Lebah': 'Bee',
    'Singa (Lion)': 'Lion',
    'Laba-laba': 'Spider',
    'Singa': 'Lion',
    'Monyet': 'Monkey',
    'Macan': 'Tiger',
    'Merpati': 'Pigeon',
    'Nuri': 'Parrot',
    'Nyamuk': 'Mosquito',
    'Narwhal (paus bertanduk)': 'Narwhal',
    'Orangutan': 'Orangutan',
    'Onta': 'Camel',
    'Oter (berang-berang)': 'Otter',
    'Panda': 'Panda',
    'Penguin': 'Penguin',
    'Penyu': 'Turtle',
    'Quail (burung puyuh)': 'Quail',
    'Quokka': 'Quokka',
    'Rusa': 'Deer',
    'Rajawali': 'Eagle',
    'Rubah': 'Fox',
    'Serigala': 'Wolf',
    'Tikus': 'Mouse',
    'Tupai': 'Squirrel',
    'Trulek': 'Lapwing',
    'Unta': 'Camel',
    'Vulture (burung bangkai)': 'Vulture',
    'Viper': 'Viper',
    'Vicuña': 'Vicuña',
    'Vicu?a': 'Vicuña',
    'Walabi': 'Wallaby',
    'Whale (paus)': 'Whale',
    'Wombat': 'Wombat',
    'Xerus (tupai tanah Afrika)': 'African ground squirrel',
    'Yak': 'Yak',
    'Yellowjacket (tawon kuning)': 'Yellow jacket',
    'Yuyu': 'Freshwater crab',
    'Zokor': 'Zokor',
    'Zebu': 'Zebu',
    'Api': 'Fire',
    'Angklung': 'Angklung',
    'Asbak': 'Ashtray',
    'Cermin': 'Mirror',
    'Cangkir': 'Cup',
    'Celana': 'Trousers',
    'Dompet': 'Wallet',
    'Dasi': 'Tie',
    'Dispenser': 'Dispenser',
    'Ember': 'Bucket',
    'Earphone': 'Earphones',
    'Etalase': 'Display cabinet',
    'Foto': 'Photo',
    'Flashdisk': 'Flash drive',
    'Forklift': 'Forklift',
    'Gunting': 'Scissors',
    'Garpu': 'Fork',
    'Gelas': 'Glass',
    'Helm': 'Helmet',
    'Handuk': 'Towel',
    'Hanger': 'Hanger',
    'Ikat pinggang': 'Belt',
    'Inkubator': 'Incubator',
    'Injektor': 'Syringe',
    'Jarum': 'Needle',
    'Jendela': 'Window',
    'Jaket': 'Jacket',
    'Baju': 'Shirt',
    'Cairan pembersih': 'Cleaning liquid',
    'Lemari': 'Wardrobe',
    'Laci': 'Drawer',
    'Meja': 'Table',
    'Mobil': 'Car',
    'Masker': 'Mask',
    'Nampan': 'Tray',
    'Neon': 'Neon sign',
    'Nota': 'Receipt',
    'Oven': 'Oven',
    'Obeng': 'Screwdriver',
    'Origami': 'Origami',
    'Pintu': 'Door',
    'Panci': 'Pot',
    'Quick (cairan pembersih)': 'Cleaning liquid',
    'Qori (alat)': 'Qori tool',
    'Radio': 'Radio',
    'Rautan': 'Sharpener',
    'Rantai': 'Chain',
    'Sendok': 'Spoon',
    'Sepatu': 'Shoes',
    'Sarung': 'Sarong',
    'Televisi': 'Television',
    'Tas': 'Bag',
    'Uang': 'Money',
    'Umbrella (payung)': 'Umbrella',
    'Urinoir': 'Urinal',
    'Vas': 'Vase',
    'Ventilator': 'Fan',
    'Videotron': 'LED screen',
    'Wajan': 'Pan',
    'Wardrobe (lemari)': 'Wardrobe',
    'Water heater': 'Water heater',
    'Xylophone (alat musik)': 'Xylophone',
    'Yoyo': 'Yoyo',
    'Yacht (kapal pesiar)': 'Yacht',
    'Zipper (resleting)': 'Zipper',
    'Zenith (alat ukur)': 'Theodolite',
    'Zirah': 'Armor',
    'Payung': 'Umbrella',
    'Xilofon': 'Xylophone',
    'Rice': 'Rice plant',
  };
  return translations[word] ?? word;
}

String _localizedWord(String word, _AppLanguage language) =>
    language == _AppLanguage.indonesia ? word : _englishWord(word);

String _plantAudioKey(String word) => word
    .toLowerCase()
    .replaceAll(RegExp(r'\s*\([^)]*\)'), '')
    .replaceAll('á', 'a')
    .replaceAll('é', 'e')
    .replaceAll('í', 'i')
    .replaceAll('ó', 'o')
    .replaceAll('ú', 'u')
    .replaceAll('ñ', 'n')
    .replaceAll(RegExp(r'[^a-z0-9]'), '');

const _plantAudioFiles = <String, String>{
  'alpukat': 'Alpukat.mp3',
  'anggrek': 'Anggrek.mp3',
  'asamjawa': 'Asam Jawa.mp3',
  'bambu': 'Bambu.mp3',
  'bayam': 'Bayam.mp3',
  'bungamatahari': 'Bunga Matahari.mp3',
  'cabai': 'Cabai.mp3',
  'cengkeh': 'Cengkeh.mp3',
  'cokelat': 'Cokelat.mp3',
  'dandelion': 'Dandelion.mp3',
  'daunbawang': 'Daun Bawang.mp3',
  'durian': 'Durian.mp3',
  'eboni': 'Eboni.mp3',
  'edelweis': 'Edelweis.mp3',
  'enau': 'Enau.mp3',
  'ficus': 'Ficus.mp3',
  'flamboyan': 'Flamboyan.mp3',
  'frambos': 'Frambos.mp3',
  'gaharu': 'Gaharu.mp3',
  'gandum': 'Gandum.mp3',
  'gelugur': 'Gelugur.mp3',
  'harendong': 'Harendong.mp3',
  'haworthia': 'Haworthia.mp3',
  'hops': 'Hops.mp3',
  'ilalang': 'Ilalang.mp3',
  'ilesiles': 'Iles-iles.mp3',
  'indigo': 'Indigo.mp3',
  'jagung': 'Jagung.mp3',
  'jambu': 'Jambu.mp3',
  'jeruk': 'Jeruk.mp3',
  'kaktus': 'Kaktus.mp3',
  'kelapa': 'Kelapa.mp3',
  'kentang': 'Kentang.mp3',
  'lavender': 'Lavender.mp3',
  'lobak': 'Lobak.mp3',
  'lumut': 'Lumut.mp3',
  'mangga': 'Mangga.mp3',
  'melati': 'Melati.mp3',
  'melinjo': 'Melinjo.mp3',
  'nanas': 'Nanas.mp3',
  'nangka': 'Nangka.mp3',
  'nilam': 'Nilam.mp3',
  'oncom': 'Oncom.mp3',
  'opium': 'Opium.mp3',
  'orchid': 'Orchid.mp3',
  'padi': 'Padi.mp3',
  'pepaya': 'Pepaya.mp3',
  'pisang': 'Pisang.mp3',
  'quince': 'Quince.mp3',
  'rambutan': 'Rambutan.mp3',
  'rimbang': 'Rimbang.mp3',
  'rosa': 'Rosa.mp3',
  'sawi': 'Sawi.mp3',
  'selada': 'Selada.mp3',
  'srikaya': 'Srikaya.mp3',
  'tebu': 'Tebu.mp3',
  'terong': 'Terong.mp3',
  'tomat': 'Tomat.mp3',
  'ubi': 'Ubi.mp3',
  'ulin': 'Ulin.mp3',
  'urangaring': 'Urang-aring.mp3',
  'vanili': 'Vanili.mp3',
  'vicia': 'Vicia.mp3',
  'vinca': 'Vinca.mp3',
  'waru': 'Waru.mp3',
  'wijayakusuma': 'Wijaya Kusuma.mp3',
  'wortel': 'Wortel.mp3',
  'xanthium': 'Xanthium.mp3',
  'yacn': 'Yacn.mp3',
  'yarrow': 'Yarrow.mp3',
  'ylangylang': 'Ylang-ylang.mp3',
  'zaitun': 'Zaitun.mp3',
  'zamio': 'Zamio.mp3',
  'zinnia': 'Zinnia.mp3',
};

const _plantAudioAliases = <String, String>{
  'agarwood': 'gaharu',
  'avocado': 'alpukat',
  'bamboo': 'bambu',
  'banyantree': 'ficus',
  'borneoironwood': 'ulin',
  'cacaotree': 'cokelat',
  'carrot': 'wortel',
  'cactus': 'kaktus',
  'cogongrass': 'ilalang',
  'coconut': 'kelapa',
  'cocklebur': 'xanthium',
  'corn': 'jagung',
  'edelweiss': 'edelweis',
  'eggplant': 'terong',
  'falsedaisy': 'urangaring',
  'flametree': 'flamboyan',
  'garcinia': 'gelugur',
  'gnetum': 'melinjo',
  'guava': 'jambu',
  'indigoplant': 'indigo',
  'jackfruit': 'nangka',
  'jasmine': 'melati',
  'konjac': 'ilesiles',
  'mango': 'mangga',
  'melastoma': 'harendong',
  'moss': 'lumut',
  'mustardgreens': 'sawi',
  'olive': 'zaitun',
  'orange': 'jeruk',
  'opiumpoppy': 'opium',
  'papaya': 'pepaya',
  'patchouli': 'nilam',
  'pineapple': 'nanas',
  'potato': 'kentang',
  'queenofthenightcactus': 'wijayakusuma',
  'radish': 'lobak',
  'raspberry': 'frambos',
  'riceplant': 'padi',
  'rose': 'rosa',
  'seahibiscus': 'waru',
  'sugarapple': 'srikaya',
  'sugarcane': 'tebu',
  'sugarpalm': 'enau',
  'sunflower': 'bungamatahari',
  'sweetpotato': 'ubi',
  'tamarind': 'asamjawa',
  'tomato': 'tomat',
  'turkeyberry': 'rimbang',
  'ube': 'ubi',
  'vanilla': 'vanili',
  'vetch': 'vicia',
  'wheat': 'gandum',
  'yacon': 'yacn',
  'zzplant': 'zamio',
};

String? _plantAudioAsset(String word) {
  final key = _plantAudioKey(word);
  final canonicalKey = _plantAudioAliases[key] ?? key;
  final fileName = _plantAudioFiles[canonicalKey];
  return fileName == null ? null : 'audio/audio/tumbuhan/$fileName';
}

const _animalAudioFiles = <String, String>{
  'anjing': 'anjing.mp3',
  'bebek': 'bebek.mp3',
  'cicak': 'cicak.mp3',
  'domba': 'domba.mp3',
  'elang': 'elang.mp3',
  'flamingo': 'flamingo.mp3',
  'gajah': 'gajah.mp3',
  'harimau': 'harimau.mp3',
  'ikan': 'ikan.mp3',
  'jerapah': 'jerapah.mp3',
  'kucing': 'kucing.mp3',
  'labalaba': 'laba laba.mp3',
  'monyet': 'monyet.mp3',
  'nuri': 'nuri.mp3',
  'orangutan': 'orang utan.mp3',
  'panda': 'panda.mp3',
  'quail': 'quail.mp3',
  'rusa': 'rusa.mp3',
  'sapi': 'sapi.mp3',
  'tikus': 'tikus.mp3',
  'ular': 'ular.mp3',
  'vulture': 'vulture.mp3',
  'walabi': 'walabi.mp3',
  'xerus': 'xerus.mp3',
  'yak': 'yak.mp3',
  'zebra': 'zebra.mp3',
  'cat': 'kucing.mp3',
  'dog': 'anjing.mp3',
  'elephant': 'gajah.mp3',
  'monkey': 'monyet.mp3',
  'snake': 'ular.mp3',
  'tiger': 'harimau.mp3',
  'wallaby': 'walabi.mp3',
};

String? _animalAudioAsset(String word) {
  final fileName = _animalAudioFiles[_plantAudioKey(word)];
  return fileName == null ? null : 'audio/audio/hewan/$fileName';
}

const _bendaAudioFiles = <String, String>{
  'api': 'Api.mp3',
  'foto': 'Foto.mp3',
  'gunting': 'Gunting.mp3',
  'helm': 'Helm.mp3',
  'ikatpinggang': 'Ikat pinggang.mp3',
  'jarum': 'Jarum.mp3',
  'kursi': 'Kursi.mp3',
  'lampu': 'Lampu.mp3',
  'meja': 'Meja.mp3',
  'nampan': 'Nampan.mp3',
  'oven': 'Oven.mp3',
  'pensil': 'Pensil.mp3',
  'quick': 'Quick.mp3',
  'radio': 'Radio.mp3',
  'sendok': 'Sendok.mp3',
  'televisi': 'Televisi.mp3',
  'uang': 'Uang.mp3',
  'vas': 'Vas.mp3',
  'wajan': 'Wajan.mp3',
  'xylophone': 'Xylophone.mp3',
  'yoyo': 'Yoyo.mp3',
  'zipper': 'Zipper.mp3',
  'buku': 'buku.mp3',
  'cermin': 'cermin.mp3',
  'dompet': 'dompet.mp3',
  'ember': 'ember.mp3',
  'photo': 'Foto.mp3',
  'scissors': 'Gunting.mp3',
  'helmet': 'Helm.mp3',
  'belt': 'Ikat pinggang.mp3',
  'needle': 'Jarum.mp3',
  'chair': 'Kursi.mp3',
  'lamp': 'Lampu.mp3',
  'table': 'Meja.mp3',
  'tray': 'Nampan.mp3',
  'pencil': 'Pensil.mp3',
  'book': 'buku.mp3',
  'mirror': 'cermin.mp3',
  'wallet': 'dompet.mp3',
  'bucket': 'ember.mp3',
  'spoon': 'Sendok.mp3',
  'television': 'Televisi.mp3',
  'money': 'Uang.mp3',
  'vase': 'Vas.mp3',
  'pan': 'Wajan.mp3',
};

String? _bendaAudioAsset(String word) {
  final fileName = _bendaAudioFiles[_plantAudioKey(word)];
  return fileName == null ? null : 'audio/audio/benda/$fileName';
}

String? _wordAudioAsset(String word, _Category category) => switch (category) {
  _Category.plants => _plantAudioAsset(word),
  _Category.animals => _animalAudioAsset(word),
  _Category.objects => _bendaAudioAsset(word),
};

String? _listenGameAudioAsset(String word) =>
    _plantAudioAsset(word) ?? _animalAudioAsset(word) ?? _bendaAudioAsset(word);

String? _vowelExampleAudioAsset(String word) =>
    _vowelExampleAudioAssets[word] ??
    _bendaAudioAsset(word) ??
    _spellingAudioAssetForWord(word);

String _canonicalIllustrationName(String word) {
  final key = word.trim().toLowerCase();
  const aliases = <String, String>{
    'apple': 'apple',
    'apel': 'apple',
    'cacao tree': 'cacao tree',
    'cokelat (pohon kakao)': 'cacao tree',
    'sugar palm': 'sugar palm',
    'enau': 'sugar palm',
    'banyan tree': 'banyan tree',
    'ficus (beringin)': 'banyan tree',
    'borneo ironwood': 'ironwood',
    'ulin': 'ironwood',
    'ebony': 'ebony',
    'eboni': 'ebony',
    'agarwood': 'agarwood',
    'gaharu': 'agarwood',
    'clove': 'clove',
    'cengkeh': 'clove',
    'garcinia': 'garcinia',
    'gelugur (asam gelugur)': 'garcinia',
    'melastoma': 'melastoma',
    'harendong': 'melastoma',
    'cogon grass': 'cogon grass',
    'ilalang': 'cogon grass',
    'konjac': 'konjac',
    'iles-iles': 'konjac',
    'indigo': 'indigo',
    'sea hibiscus': 'sea hibiscus',
    'waru': 'sea hibiscus',
    'queen of the night cactus': 'queen of the night cactus',
    'wijaya kusuma': 'queen of the night cactus',
    'false daisy': 'false daisy',
    'urang-aring': 'false daisy',
    'opium poppy': 'opium poppy',
    'opium': 'opium poppy',
    'soybean ferment': 'soybean ferment',
    'oncom (dari kedelai)': 'soybean ferment',
    'sugar apple': 'sugar apple',
    'srikaya': 'sugar apple',
    'potato': 'potato',
    'kentang': 'potato',
    'radish': 'radish',
    'lobak': 'radish',
    'patchouli': 'patchouli',
    'nilam': 'patchouli',
    'sweet potato': 'sweet potato',
    'ubi': 'sweet potato',
    'ube': 'ube',
    'vetch': 'vetch',
    'vicia': 'vetch',
    'zz plant': 'zz plant',
    'zamio': 'zz plant',
    'rice plant': 'rice plant',
    'padi': 'rice plant',
    'sugarcane': 'sugarcane',
    'tebu': 'sugarcane',
    'wheat': 'wheat',
    'gandum': 'wheat',
    'spring onion': 'spring onion',
    'daun bawang': 'spring onion',
    'guava': 'guava',
    'jambu': 'guava',
    'turkey berry': 'turkey berry',
    'rimbang': 'turkey berry',
    'chili pepper': 'chili pepper',
    'cabai': 'chili pepper',
    'spinach': 'spinach',
    'bayam': 'spinach',
    'mustard greens': 'mustard greens',
    'sawi': 'mustard greens',
    'lettuce': 'lettuce',
    'selada': 'lettuce',
    'terong': 'eggplant',
    'vanili': 'vanilla',
    'rosa (mawar)': 'rose',
    'orchid (anggrek)': 'orchid',
    'periwinkle': 'periwinkle',
    'vinca': 'periwinkle',
    'olive': 'olive',
    'zaitun': 'olive',
    'quince (buah mirip pir)': 'quince',
    'pear': 'pear',
    'pir': 'pear',
    'lemon': 'lemon',
    'lime': 'lime',
    'jeruk nipis': 'lime',
    'limau': 'lime',
    'peach': 'peach',
    'persik': 'peach',
    'plum': 'plum',
    'cherry': 'cherry',
    'ceri': 'cherry',
    'strawberry': 'strawberry',
    'stroberi': 'strawberry',
    'raspberry': 'raspberry',
    'rasberi': 'raspberry',
    'frambos': 'raspberry',
    'blueberry': 'blueberry',
    'bluberi': 'blueberry',
    'pomegranate': 'pomegranate',
    'delima': 'pomegranate',
    'fig': 'fig',
    'buah ara': 'fig',
    'buah ara (tin)': 'fig',
    'tin': 'fig',
    'melon': 'melon',
    'torch': 'torch',
    'obor': 'torch',
    'avocado': 'avocado',
    'alpukat': 'avocado',
    'bamboo': 'bamboo',
    'bambu': 'bamboo',
    'cactus': 'cactus',
    'kaktus': 'cactus',
    'durian': 'durian',
    'edelweiss': 'edelweiss',
    'edelweis': 'edelweiss',
    'flame tree': 'flame tree',
    'flamboyan': 'flame tree',
    'grape': 'grape',
    'anggrek': 'orchid',
    'orchid': 'orchid',
    'hibiscus': 'hibiscus',
    'rose': 'rose',
    'mawar': 'rose',
    'sunflower': 'sunflower',
    'bunga matahari': 'sunflower',
    'jasmine': 'jasmine',
    'melati': 'jasmine',
    'lavender': 'lavender',
    'mango': 'mango',
    'mangga': 'mango',
    'pineapple': 'pineapple',
    'nanas': 'pineapple',
    'tomato': 'tomato',
    'tomat': 'tomato',
    'watermelon': 'watermelon',
    'semangka': 'watermelon',
    'kiwi': 'kiwi',
    'nectarine': 'nectarine',
    'quince': 'quince',
    'carrot': 'carrot',
    'wortel': 'carrot',
    'corn': 'corn',
    'jagung': 'corn',
    'banana': 'banana',
    'pisang': 'banana',
    'coconut': 'coconut',
    'kelapa': 'coconut',
    'papaya': 'papaya',
    'pepaya': 'papaya',
    'eggplant': 'eggplant',
    'gnetum': 'gnetum',
    'melinjo': 'gnetum',
    'jackfruit': 'jackfruit',
    'nangka': 'jackfruit',
  };
  return aliases[key] ?? key;
}

_Category _categoryForWord(String word) {
  final key = _canonicalIllustrationName(word);
  if ({
    'apple',
    'orange',
    'pear',
    'lemon',
    'lime',
    'peach',
    'plum',
    'cherry',
    'strawberry',
    'raspberry',
    'blueberry',
    'pomegranate',
    'fig',
    'melon',
    'avocado',
    'bamboo',
    'cactus',
    'durian',
    'edelweiss',
    'flame tree',
    'grape',
    'orchid',
    'hibiscus',
    'rose',
    'sunflower',
    'jasmine',
    'lavender',
    'mango',
    'pineapple',
    'tomato',
    'watermelon',
    'kiwi',
    'nectarine',
    'olive',
    'quince',
    'carrot',
    'corn',
    'banana',
    'spinach',
    'coconut',
    'papaya',
    'eggplant',
    'sugarcane',
    'sweet potato',
    'rice plant',
    'mustard greens',
    'lettuce',
    'gnetum',
    'jackfruit',
    'xanthium',
    'yarrow',
    'zinnia',
    'indigo',
    'vanilla',
    'ube',
  }.contains(key)) {
    return _Category.plants;
  }
  if ({
    'cat',
    'dog',
    'chicken',
    'duck',
    'bird',
    'fish',
    'cow',
    'goat',
    'horse',
    'elephant',
    'tiger',
    'lion',
    'zebra',
    'monkey',
    'giraffe',
    'panda',
    'penguin',
    'turtle',
    'crocodile',
    'snake',
    'sheep',
    'bee',
    'eagle',
    'deer',
    'squirrel',
    'rabbit',
    'anjing',
    'ayam',
    'bebek',
    'burung',
    'ikan',
    'sapi',
    'kambing',
    'kuda',
    'gajah',
    'harimau',
    'singa',
    'monyet',
    'jerapah',
    'penyu',
    'buaya',
    'ular',
    'domba',
    'lebah',
    'elang',
    'rusa',
    'tupai',
    'kelinci',
    'kucing',
  }.contains(key)) {
    return _Category.animals;
  }
  return _Category.objects;
}

String _emojiForWord(String word) {
  final key = word.trim().toLowerCase();
  const values = <String, String>{
    'apple': '🍎',
    'apel': '🍎',
    'ant': '🐜',
    'astronaut': '🧑‍🚀',
    'igloo': '🧊',
    'iguana': '🦎',
    'ink': '🖋️',
    'umbrella': '☂️',
    'unicorn': '🦄',
    'urn': '🏺',
    'uniform': '👕',
    'elephant': '🐘',
    'eagle': '🦅',
    'egg': '🥚',
    'orange': '🍊',
    'octopus': '🐙',
    'owl': '🦉',
    'cloud': '☁️',
    'awan': '☁️',
    'chicken': '🐔',
    'ayam': '🐔',
    'fish': '🐟',
    'ikan': '🐟',
    'duck': '🦆',
    'itik': '🦆',
    'mother': '👩‍👧',
    'ibu': '👩‍👧',
    'snake': '🐍',
    'ular': '🐍',
    'shrimp': '🦐',
    'udang': '🦐',
    'sweet potato': '🍠',
    'ubi': '🍠',
    'ice cream': '🍦',
    'ice': '🧊',
    'es': '🧊',
    'tail': '🐈',
    'ekor': '🐈',
    'delicious': '😋',
    'enak': '😋',
    'medicine': '💊',
    'obat': '💊',
    'wave': '🌊',
    'ombak': '🌊',
    'torch': '🔥',
    'obor': '🔥',
    'bamboo': '🎋',
    'bambu': '🎋',
    'cactus': '🌵',
    'kaktus': '🌵',
    'durian': '🍈',
    'edelweiss': '🌼',
    'edelweis': '🌼',
    'flame tree': '🌺',
    'flamboyan': '🌺',
    'grape': '🍇',
    'hibiscus': '🌺',
    'rose': '🌹',
    'rosa': '🌹',
    'mawar': '🌹',
    'sunflower': '🌻',
    'bunga matahari': '🌻',
    'jasmine': '🤍',
    'melati': '🤍',
    'lavender': '🪻',
    'mango': '🥭',
    'mangga': '🥭',
    'pineapple': '🍍',
    'nanas': '🍍',
    'tomato': '🍅',
    'tomat': '🍅',
    'watermelon': '🍉',
    'semangka': '🍉',
    'kiwi': '🥝',
    'nectarine': '🍑',
    'olive': '🫒',
    'zaitun': '🫒',
    'quince': '🍐',
    'carrot': '🥕',
    'wortel': '🥕',
    'corn': '🌽',
    'jagung': '🌽',
    'banana': '🍌',
    'pisang': '🍌',
    'spinach': '🥬',
    'bayam': '🥬',
    'coconut': '🥥',
    'kelapa': '🥥',
    'papaya': '🧡',
    'pepaya': '🧡',
    'eggplant': '🍆',
    'terong': '🍆',
    'sugarcane': '🎋',
    'tebu': '🎋',
    'rice plant': '🌾',
    'padi': '🌾',
    'mustard greens': '🥬',
    'sawi': '🥬',
    'lettuce': '🥬',
    'selada': '🥬',
    'gnetum': '🌿',
    'melinjo': '🌿',
    'jackfruit': '🍈',
    'nangka': '🍈',
    'house': '🏠',
    'rumah': '🏠',
    'bear': '🐻',
    'cat': '🐈',
    'dog': '🐕',
    'fox': '🦊',
    'goat': '🐐',
    'horse': '🐴',
    'jaguar': '🐆',
    'kangaroo': '🦘',
    'lion': '🦁',
    'monkey': '🐒',
    'narwhal': '🐋',
    'penguin': '🐧',
    'quail': '🐦',
    'rabbit': '🐇',
    'tiger': '🐅',
    'urial': '🐏',
    'vulture': '🦅',
    'whale': '🐳',
    'xerus': '🐿️',
    'yak': '🐂',
    'zebra': '🦓',
    'angsa': '🦢',
    'bebek': '🦆',
    'burung': '🐦',
    'buaya': '🐊',
    'cicak': '🦎',
    'cacing': '🪱',
    'cumi-cumi': '🦑',
    'domba': '🐑',
    'dolphin': '🐬',
    'dinosaurus': '🦕',
    'elang': '🦅',
    'flamingo': '🦩',
    'fennec': '🦊',
    'fosil': '🦴',
    'gajah': '🐘',
    'gurita': '🐙',
    'gelatik': '🐦',
    'hiu': '🦈',
    'hamster': '🐹',
    'impala': '🦌',
    'jerapah': '🦒',
    'jellyfish': '🪼',
    'kucing': '🐈',
    'kuda': '🐴',
    'kambing': '🐐',
    'laba-laba': '🕷️',
    'lebah': '🐝',
    'macan': '🐅',
    'merpati': '🕊️',
    'nuri': '🦜',
    'nyamuk': '🦟',
    'orangutan': '🦧',
    'camel': '🐪',
    'onta': '🐪',
    'unta': '🐪',
    'otter': '🦦',
    'oter': '🦦',
    'panda': '🐼',
    'penyu': '🐢',
    'quokka': '🦘',
    'rusa': '🦌',
    'rajawali': '🦅',
    'rubah': '🦊',
    'serigala': '🐺',
    'tikus': '🐭',
    'tupai': '🐿️',
    'trulek': '🐦',
    'viper': '🐍',
    'vicuña': '🦙',
    'walabi': '🦘',
    'wombat': '🐻',
    'yellowjacket': '🐝',
    'yuyu': '🦀',
    'zokor': '🐀',
    'zebu': '🐂',
    'anjing': '🐕',
    'sapi': '🐄',
    'singa': '🦁',
    'harimau': '🐅',
    'monyet': '🐒',
    'echidna': '🦔',
    'enchidna': '🦔',
    'ekor kuning': '🐟',
    'yellowtail': '🐟',
    'box jellyfish': '🪼',
    'jelatang': '🪼',
    'african ground squirrel': '🐿️',
    'goose': '🦢',
    'bird': '🐦',
    'crocodile': '🐊',
    'lizard': '🦎',
    'worm': '🪱',
    'squid': '🦑',
    'sheep': '🐑',
    'dinosaur': '🦕',
    'fossil': '🦴',
    'java finch': '🐦',
    'shark': '🦈',
    'giraffe': '🦒',
    'spider': '🕷️',
    'bee': '🐝',
    'pigeon': '🕊️',
    'parrot': '🦜',
    'mosquito': '🦟',
    'turtle': '🐢',
    'deer': '🦌',
    'cow': '🐄',
    'wolf': '🐺',
    'mouse': '🐭',
    'squirrel': '🐿️',
    'lapwing': '🐦',
    'wallaby': '🦘',
    'yellow jacket': '🐝',
    'freshwater crab': '🦀',
    'fire': '🔥',
    'ball': '⚽',
    'shirt': '👕',
    'mirror': '🪞',
    'wallet': '👛',
    'tie': '👔',
    'bucket': '🪣',
    'display cabinet': '🗄️',
    'receipt': '🧾',
    'neon sign': '💡',
    'neon': '💡',
    'yoyo': '🪀',
    'avocado': '🥑',
    'alpukat': '🥑',
    'cacao tree': '🌳',
    'cokelat': '🌳',
    'chili pepper': '🌶️',
    'cabai': '🌶️',
    'clove': '🌰',
    'cengkeh': '🌰',
    'spring onion': '🧅',
    'daun bawang': '🧅',
    'ebony': '🌳',
    'eboni': '🌳',
    'sugar palm': '🌴',
    'enau': '🌴',
    'banyan tree': '🌳',
    'ficus': '🌳',
    'raspberry': '🍇',
    'frambos': '🍇',
    'agarwood': '🌳',
    'gaharu': '🌳',
    'garcinia': '🍈',
    'gelugur': '🍈',
    'melastoma': '🌸',
    'harendong': '🌸',
    'haworthia': '🌵',
    'cogon grass': '🌾',
    'ilalang': '🌾',
    'konjac': '🌱',
    'iles-iles': '🌱',
    'jeruk': '🍊',
    'guava': '🍐',
    'jambu': '🍐',
    'potato': '🥔',
    'kentang': '🥔',
    'radish': '🥕',
    'lobak': '🥕',
    'moss': '🌿',
    'lumut': '🌿',
    'patchouli': '🌿',
    'nilam': '🌿',
    'opium poppy': '🌺',
    'opium': '🌺',
    'soybean ferment': '🫘',
    'oncom': '🫘',
    'turkey berry': '🫐',
    'rimbang': '🫐',
    'sugar apple': '🍈',
    'srikaya': '🍈',
    'borneo ironwood': '🌳',
    'ulin': '🌳',
    'false daisy': '🌼',
    'urang-aring': '🌼',
    'vetch': '🌱',
    'vicia': '🌱',
    'periwinkle': '🌸',
    'vinca': '🌸',
    'sea hibiscus': '🌺',
    'waru': '🌺',
    'queen of the night cactus': '🌵',
    'wijaya kusuma': '🌵',
    'cocklebur': '🌿',
    'xanthium': '🌿',
    'yacon': '🍠',
    'yacón': '🍠',
    'yacon root': '🍠',
    'zz plant': '🌿',
    'zamio': '🌿',
    'anchor': '⚓',
    'book': '📖',
    'cup': '☕',
    'door': '🚪',
    'eraser': '🧽',
    'fork': '🍴',
    'glass': '🥛',
    'hat': '🎩',
    'jacket': '🧥',
    'jaket': '🧥',
    'key': '🔑',
    'lamp': '💡',
    'mug': '☕',
    'notebook': '📓',
    'oven': '♨️',
    'pencil': '✏️',
    'quilt': '🛏️',
    'radio': '📻',
    'spoon': '🥄',
    'table': '🪵',
    'vase': '🏺',
    'vas': '🏺',
    'watch': '⌚',
    'xylophone': '🎶',
    'yo-yo': '🪀',
    'zipper': '🤐',
    'api': '🔥',
    'angklung': '🎼',
    'asbak': '🚬',
    'ashtray': '🚬',
    'bola': '⚽',
    'buku': '📖',
    'baju': '👕',
    'cermin': '🪞',
    'cangkir': '☕',
    'gelas': '🥛',
    'celana': '👖',
    'trousers': '👖',
    'dompet': '👛',
    'dasi': '👔',
    'dispenser': '🚰',
    'ember': '🪣',
    'earphones': '🎧',
    'earphone': '🎧',
    'etalase': '🗄️',
    'photo': '🖼️',
    'foto': '🖼️',
    'flash drive': '💾',
    'flashdisk': '💾',
    'forklift': '🏗️',
    'scissors': '✂️',
    'gunting': '✂️',
    'garpu': '🍴',
    'helmet': '⛑️',
    'helm': '⛑️',
    'towel': '🧺',
    'handuk': '🧺',
    'hanger': '🪝',
    'belt': '👖',
    'ikat pinggang': '👖',
    'incubator': '🧪',
    'inkubator': '🧪',
    'syringe': '💉',
    'injektor': '💉',
    'needle': '🪡',
    'jarum': '🪡',
    'window': '🪟',
    'jendela': '🪟',
    'chair': '🪑',
    'kursi': '🪑',
    'bed': '🛏️',
    'kasur': '🛏️',
    'wardrobe': '🗄️',
    'lemari': '🗄️',
    'drawer': '🗄️',
    'laci': '🗄️',
    'car': '🚗',
    'mobil': '🚗',
    'mask': '😷',
    'masker': '😷',
    'tray': '🍽️',
    'nampan': '🍽️',
    'nota': '🧾',
    'screwdriver': '🪛',
    'obeng': '🪛',
    'origami': '🦢',
    'pot': '🍲',
    'cleaning liquid': '🧴',
    'cairan pembersih': '🧴',
    'qori tool': '🛠️',
    'quick': '🧴',
    'qori': '🛠️',
    'sharpener': '✏️',
    'rautan': '✏️',
    'chain': '⛓️',
    'rantai': '⛓️',
    'sendok': '🥄',
    'shoes': '👟',
    'sepatu': '👟',
    'sarong': '🧣',
    'sarung': '🧣',
    'television': '📺',
    'televisi': '📺',
    'bag': '🎒',
    'tas': '🎒',
    'money': '💵',
    'uang': '💵',
    'urinal': '🚽',
    'urinoir': '🚽',
    'fan': '🪭',
    'ventilator': '🪭',
    'led screen': '📺',
    'videotron': '📺',
    'pan': '🍳',
    'wajan': '🍳',
    'water heater': '🚿',
    'yacht': '🛥️',
    'kapal pesiar': '🛥️',
    'theodolite': '🔭',
    'zenith': '🔭',
    'zirah': '🛡️',
    'armor': '🛡️',
    'anggrek': '🌸',
    'orchid': '🌸',
    'asam jawa': '🌳',
    'tamarind': '🌳',
    'indigo': '🌿',
    'wheat': '🌾',
    'gandum': '🌾',
    'rice': '🌾',
    'dandelion': '🌼',
    'hops': '🌿',
    'rambutan': '🍒',
    'vanilla': '🌿',
    'vanili': '🌿',
    'yarrow': '🌼',
    'ylang-ylang': '🌼',
    'zinnia': '🌼',
    'kunci': '🔑',
    'meja': '🪵',
    'pensil': '✏️',
    'pintu': '🚪',
    'panci': '🍲',
    'lampu': '💡',
    'topi': '🎩',
    'tas ': '🎒',
    'telvisi': '📺',
    'melon': '🍈',
  };
  for (final entry in values.entries) {
    if (key == entry.key ||
        key.startsWith('${entry.key} ') ||
        key.startsWith('${entry.key}(')) {
      if (entry.value.isNotEmpty) return entry.value;
    }
  }
  return switch (_categoryForWord(key)) {
    _Category.plants => '🌿',
    _Category.animals => '🐾',
    _Category.objects => '📦',
  };
}

class _LetterLesson {
  const _LetterLesson(
    this.letter,
    this.word,
    this.emoji, [
    this.plants = const [],
    this.animals = const [],
    this.objects = const [],
  ]);

  final String letter;
  final String word;
  final String emoji;
  final List<String> plants;
  final List<String> animals;
  final List<String> objects;
}

List<String> _wordsFor(_LetterLesson lesson, _Category category) =>
    switch (category) {
      _Category.plants => lesson.plants,
      _Category.animals => lesson.animals,
      _Category.objects => lesson.objects,
    };

const _englishLetterWords = <_Category, List<String>>{
  _Category.plants: [
    'Apple',
    'Bamboo',
    'Cactus',
    'Durian',
    'Edelweiss',
    'Flame tree',
    'Grape',
    'Hibiscus',
    'Indigo',
    'Jasmine',
    'Kiwi',
    'Lavender',
    'Mango',
    'Nectarine',
    'Olive',
    'Pineapple',
    'Quince',
    'Rose',
    'Sunflower',
    'Tomato',
    'Ube',
    'Vanilla',
    'Watermelon',
    'Xanthium',
    'Yarrow',
    'Zinnia',
  ],
  _Category.animals: [
    'Ant',
    'Bear',
    'Cat',
    'Dog',
    'Elephant',
    'Fox',
    'Goat',
    'Horse',
    'Iguana',
    'Jaguar',
    'Kangaroo',
    'Lion',
    'Monkey',
    'Narwhal',
    'Owl',
    'Penguin',
    'Quail',
    'Rabbit',
    'Snake',
    'Tiger',
    'Urial',
    'Vulture',
    'Whale',
    'Xerus',
    'Yak',
    'Zebra',
  ],
  _Category.objects: [
    'Anchor',
    'Book',
    'Cup',
    'Door',
    'Eraser',
    'Fork',
    'Glass',
    'Hat',
    'Ink',
    'Jacket',
    'Key',
    'Lamp',
    'Mug',
    'Notebook',
    'Oven',
    'Pencil',
    'Quilt',
    'Radio',
    'Spoon',
    'Table',
    'Umbrella',
    'Vase',
    'Watch',
    'Xylophone',
    'Yo-yo',
    'Zipper',
  ],
};

String _wordForLetter(
  _LetterLesson lesson,
  _Category category,
  _AppLanguage language,
) {
  if (language == _AppLanguage.english) {
    final index = lesson.letter.codeUnitAt(0) - 'A'.codeUnitAt(0);
    return _englishLetterWords[category]![index];
  }
  return _wordsFor(lesson, category).first;
}

const _letters = [
  _LetterLesson(
    'A',
    'Alpukat',
    '🥑',
    ['Alpukat', 'Anggrek', 'Asam Jawa'],
    ['Anjing', 'Ayam', 'Angsa'],
    ['Api', 'Angklung', 'Asbak'],
  ),
  _LetterLesson(
    'B',
    'Bola',
    '⚽',
    ['Bayam', 'Bambu', 'Bunga Matahari'],
    ['Bebek', 'Burung', 'Buaya'],
    ['Buku', 'Bola', 'Baju'],
  ),
  _LetterLesson(
    'C',
    'Cabai',
    '🌶️',
    ['Cokelat (pohon kakao)', 'Cabai', 'Cengkeh'],
    ['Cicak', 'Cacing', 'Cumi-cumi'],
    ['Cermin', 'Cangkir', 'Celana'],
  ),
  _LetterLesson(
    'D',
    'Domba',
    '🐑',
    ['Durian', 'Dandelion', 'Daun Bawang'],
    ['Domba', 'Dolphin (lumba-lumba)', 'Dinosaurus'],
    ['Dompet', 'Dasi', 'Dispenser'],
  ),
  _LetterLesson(
    'E',
    'Elang',
    '🦅',
    ['Edelweis', 'Eboni', 'Enau'],
    ['Elang', 'Ekor Kuning (ikan)', 'Enchidna'],
    ['Ember', 'Earphone', 'Etalase'],
  ),
  _LetterLesson(
    'F',
    'Foto',
    '📷',
    ['Flamboyan', 'Ficus (beringin)', 'Frambos'],
    ['Flamingo', 'Fennec (rubah)', 'Fosil'],
    ['Foto', 'Flashdisk', 'Forklift'],
  ),
  _LetterLesson(
    'G',
    'Gajah',
    '🐘',
    ['Gandum', 'Gaharu', 'Gelugur (asam gelugur)'],
    ['Gajah', 'Gurita', 'Gelatik'],
    ['Gunting', 'Garpu', 'Gelas'],
  ),
  _LetterLesson(
    'H',
    'Harimau',
    '🐅',
    ['Harendong', 'Haworthia', 'Hops'],
    ['Harimau', 'Hiu', 'Hamster'],
    ['Helm', 'Handuk', 'Hanger'],
  ),
  _LetterLesson(
    'I',
    'Ikan',
    '🐟',
    ['Ilalang', 'Iles-iles', 'Indigo'],
    ['Ikan', 'Iguana', 'Impala'],
    ['Ikat pinggang', 'Inkubator', 'Injektor'],
  ),
  _LetterLesson(
    'J',
    'Jagung',
    '🌽',
    ['Jagung', 'Jeruk', 'Jambu'],
    ['Jerapah', 'Jaguar', 'Jelatang (ubur-ubur kotak)'],
    ['Jarum', 'Jendela', 'Jaket'],
  ),
  _LetterLesson(
    'K',
    'Kucing',
    '🐱',
    ['Kelapa', 'Kaktus', 'Kentang'],
    ['Kucing', 'Kuda', 'Kambing'],
    ['Kursi', 'Kunci', 'Kasur'],
  ),
  _LetterLesson(
    'L',
    'Lebah',
    '🐝',
    ['Lobak', 'Lumut', 'Lavender'],
    ['Laba-laba', 'Lebah', 'Singa (Lion)'],
    ['Lampu', 'Lemari', 'Laci'],
  ),
  _LetterLesson(
    'M',
    'Mobil',
    '🚗',
    ['Melati', 'Mangga', 'Melinjo'],
    ['Monyet', 'Macan', 'Merpati'],
    ['Meja', 'Mobil', 'Masker'],
  ),
  _LetterLesson(
    'N',
    'Nanas',
    '🍍',
    ['Nangka', 'Nanas', 'Nilam'],
    ['Nuri', 'Nyamuk', 'Narwhal (paus bertanduk)'],
    ['Nampan', 'Neon', 'Nota'],
  ),
  _LetterLesson(
    'O',
    'Oven',
    '🍽️',
    ['Opium', 'Oncom (dari kedelai)', 'Orchid (anggrek)'],
    ['Orangutan', 'Onta', 'Oter (berang-berang)'],
    ['Oven', 'Obeng', 'Origami'],
  ),
  _LetterLesson(
    'P',
    'Pisang',
    '🍌',
    ['Padi', 'Pisang', 'Pepaya'],
    ['Panda', 'Penguin', 'Penyu'],
    ['Pensil', 'Pintu', 'Panci'],
  ),
  _LetterLesson(
    'Q',
    'Quince',
    '🍐',
    ['Quince (buah mirip pir)'],
    ['Quail (burung puyuh)', 'Quokka'],
    ['Quick (cairan pembersih)', 'Qori (alat)'],
  ),
  _LetterLesson(
    'R',
    'Radio',
    '📻',
    ['Rambutan', 'Rimbang', 'Rosa (mawar)'],
    ['Rusa', 'Rajawali', 'Rubah'],
    ['Radio', 'Rautan', 'Rantai'],
  ),
  _LetterLesson(
    'S',
    'Sapi',
    '🐄',
    ['Srikaya', 'Sawi', 'Selada'],
    ['Sapi', 'Serigala', 'Singa'],
    ['Sendok', 'Sepatu', 'Sarung'],
  ),
  _LetterLesson(
    'T',
    'Topi',
    '🎩',
    ['Tomat', 'Terong', 'Tebu'],
    ['Tikus', 'Tupai', 'Trulek'],
    ['Televisi', 'Topi', 'Tas'],
  ),
  _LetterLesson(
    'U',
    'Ular',
    '🐍',
    ['Ubi', 'Ulin', 'Urang-aring'],
    ['Ular', 'Udang', 'Unta'],
    ['Uang', 'Umbrella (payung)', 'Urinoir'],
  ),
  _LetterLesson(
    'V',
    'Vas',
    '🏺',
    ['Vanili', 'Vicia', 'Vinca'],
    ['Vulture (burung bangkai)', 'Viper', 'Vicuña'],
    ['Vas', 'Ventilator', 'Videotron'],
  ),
  _LetterLesson(
    'W',
    'Wortel',
    '🥕',
    ['Waru', 'Wijaya Kusuma', 'Wortel'],
    ['Walabi', 'Whale (paus)', 'Wombat'],
    ['Wajan', 'Wardrobe (lemari)', 'Water heater'],
  ),
  _LetterLesson(
    'X',
    'Xilofon',
    '🎶',
    ['Xanthium'],
    ['Xerus (tupai tanah Afrika)'],
    ['Xylophone (alat musik)'],
  ),
  _LetterLesson(
    'Y',
    'Yoyo',
    '🪀',
    ['Yarrow', 'Yacón', 'Ylang-ylang'],
    ['Yak', 'Yellowjacket (tawon kuning)', 'Yuyu'],
    ['Yoyo', 'Yacht (kapal pesiar)'],
  ),
  _LetterLesson(
    'Z',
    'Zebra',
    '🦓',
    ['Zaitun', 'Zinnia', 'Zamio'],
    ['Zebra', 'Zokor', 'Zebu'],
    ['Zipper (resleting)', 'Zenith (alat ukur)', 'Zirah'],
  ),
];

class _VowelLesson {
  const _VowelLesson(this.letter, this.examples);

  final String letter;
  final List<_LetterLesson> examples;
}

const _vowels = [
  _VowelLesson('A', [
    _LetterLesson('A', 'Apel', '🍎'),
    _LetterLesson('A', 'Ayam', '🐔'),
    _LetterLesson('A', 'Awan', '☁️'),
  ]),
  _VowelLesson('I', [
    _LetterLesson('I', 'Ikan', '🐟'),
    _LetterLesson('I', 'Itik', '🦆'),
    _LetterLesson('I', 'Ibu', '👩‍👧'),
  ]),
  _VowelLesson('U', [
    _LetterLesson('U', 'Ular', '🐍'),
    _LetterLesson('U', 'Udang', '🦐'),
    _LetterLesson('U', 'Ubi', '🍠'),
  ]),
  _VowelLesson('E', [
    _LetterLesson('E', 'Es', '🧊'),
    _LetterLesson('E', 'Elang', '🦅'),
    _LetterLesson('E', 'Ember', '🪣'),
  ]),
  _VowelLesson('O', [
    _LetterLesson('O', 'Obat', '💊'),
    _LetterLesson('O', 'Ombak', '🌊'),
    _LetterLesson('O', 'Obor', '🔥'),
  ]),
];

const _englishVowelWords = <String, List<String>>{
  'A': ['Apple', 'Ant', 'Astronaut'],
  'I': ['Ice cream', 'Iguana', 'Ink'],
  'U': ['Umbrella', 'Unicorn', 'Uniform'],
  'E': ['Elephant', 'Eagle', 'Egg'],
  'O': ['Orange', 'Octopus', 'Owl'],
};

const _numberWords = [
  'nol',
  'satu',
  'dua',
  'tiga',
  'empat',
  'lima',
  'enam',
  'tujuh',
  'delapan',
  'sembilan',
  'sepuluh',
];

const _letterAudioAssets = <String, String>{
  'A': 'audio/audio/huruf/A.mp3',
  'B': 'audio/audio/huruf/B.mp3',
  'C': 'audio/audio/huruf/C.mp3',
  'D': 'audio/audio/huruf/D.mp3',
  'E': 'audio/audio/huruf/E.mp3',
  'F': 'audio/audio/huruf/F.mp3',
  'G': 'audio/audio/huruf/G.mp3',
  'H': 'audio/audio/huruf/H.mp3',
  'I': 'audio/audio/huruf/I.mp3',
  'J': 'audio/audio/huruf/J.mp3',
  'K': 'audio/audio/huruf/K.mp3',
  'L': 'audio/audio/huruf/L.mp3',
  'M': 'audio/audio/huruf/M.mp3',
  'N': 'audio/audio/huruf/N.mp3',
  'O': 'audio/audio/huruf/O.mp3',
  'P': 'audio/audio/huruf/P.mp3',
  'Q': 'audio/audio/huruf/Q.mp3',
  'R': 'audio/audio/huruf/R.mp3',
  'S': 'audio/audio/huruf/S.mp3',
  'T': 'audio/audio/huruf/T.mp3',
  'U': 'audio/audio/huruf/U.mp3',
  'V': 'audio/audio/huruf/V.mp3',
  'W': 'audio/audio/huruf/W.mp3',
  'X': 'audio/audio/huruf/X.mp3',
  'Y': 'audio/audio/huruf/Y.mp3',
  'Z': 'audio/audio/huruf/Z.mp3',
};

const _spellingAudioAssets = <String, String>{
  'A': 'audio/audio/ejaan huruf/Huruf A. A untuk Alpukat.mp3',
  'B': 'audio/audio/ejaan huruf/Huruf B. B untuk Bola.mp3',
  'C': 'audio/audio/ejaan huruf/Huruf C. C untuk Cabai.mp3',
  'D': 'audio/audio/ejaan huruf/Huruf D. D untuk Domba.mp3',
  'E': 'audio/audio/ejaan huruf/Huruf E. E untuk Elang.mp3',
  'F': 'audio/audio/ejaan huruf/Huruf F. F untuk Foto.mp3',
  'G': 'audio/audio/ejaan huruf/Huruf G. G untuk Gajah.mp3',
  'H': 'audio/audio/ejaan huruf/Huruf H. H untuk Harimau.mp3',
  'I': 'audio/audio/ejaan huruf/Huruf I. I untuk Ikan.mp3',
  'J': 'audio/audio/ejaan huruf/Huruf J. J untuk Jagung.mp3',
  'K': 'audio/audio/ejaan huruf/Huruf K. K untuk Kucing.mp3',
  'L': 'audio/audio/ejaan huruf/Huruf L. L untuk Lebah.mp3',
  'M': 'audio/audio/ejaan huruf/Huruf M. M untuk Mobil.mp3',
  'N': 'audio/audio/ejaan huruf/Huruf N. N untuk Nanas.mp3',
  'O': 'audio/audio/ejaan huruf/Huruf O. O untuk Oven.mp3',
  'P': 'audio/audio/ejaan huruf/Huruf P. P untuk Pisang.mp3',
  'Q': 'audio/audio/ejaan huruf/Huruf Q. Q untuk Quince.mp3',
  'R': 'audio/audio/ejaan huruf/Huruf R. R untuk Radio.mp3',
  'S': 'audio/audio/ejaan huruf/Huruf S. S untuk Sapi.mp3',
  'T': 'audio/audio/ejaan huruf/Huruf T. T untuk Topi.mp3',
  'U': 'audio/audio/ejaan huruf/Huruf U. U untuk Ular.mp3',
  'V': 'audio/audio/ejaan huruf/Huruf V. V untuk Vas.mp3',
  'W': 'audio/audio/ejaan huruf/Huruf W. W untuk Wortel.mp3',
  'X': 'audio/audio/ejaan huruf/Huruf X. X untuk Xilofon.mp3',
  'Y': 'audio/audio/ejaan huruf/Huruf Y. Y untuk Yoyo.mp3',
  'Z': 'audio/audio/ejaan huruf/Huruf Z. Z untuk Zebra.mp3',
};

String? _spellingAudioAsset(int letterIndex, String word) {
  final lesson = _letters[letterIndex];
  if (word != lesson.letter &&
      _plantAudioKey(word) != _plantAudioKey(lesson.word)) {
    return null;
  }
  return _spellingAudioAssets[lesson.letter];
}

String? _spellingAudioAssetForWord(String word) {
  final index = _letters.indexWhere(
    (lesson) => _plantAudioKey(word) == _plantAudioKey(lesson.word),
  );
  return index < 0 ? null : _spellingAudioAsset(index, word);
}

const _numberAudioAssets = <String, String>{
  'nol': 'audio/audio/angka/nol.mp3',
  'satu': 'audio/audio/angka/satu.mp3',
  'dua': 'audio/audio/angka/dua.mp3',
  'tiga': 'audio/audio/angka/tiga.mp3',
  'empat': 'audio/audio/angka/empat.mp3',
  'lima': 'audio/audio/angka/lima.mp3',
  'enam': 'audio/audio/angka/enam.mp3',
  'tujuh': 'audio/audio/angka/tujuh.mp3',
  'delapan': 'audio/audio/angka/delapan.mp3',
  'sembilan': 'audio/audio/angka/sembilan.mp3',
  'sepuluh': 'audio/audio/angka/sepuluh.mp3',
};

const _vowelAudioAssets = <String, String>{
  'A': 'audio/audio/ejaan vokal/Huruf vokal A.mp3',
  'E': 'audio/audio/ejaan vokal/Huruf vokal E.mp3',
  'I': 'audio/audio/ejaan vokal/Huruf vokal I.mp3',
  'O': 'audio/audio/ejaan vokal/Huruf vokal O.mp3',
  'U': 'audio/audio/ejaan vokal/Huruf vokal U.mp3',
};

const _vowelExampleAudioAssets = <String, String>{
  'Apel': 'audio/audio/contoh vokal/A untuk Apel.mp3',
  'Ayam': 'audio/audio/contoh vokal/A untuk Ayam.mp3',
  'Awan': 'audio/audio/contoh vokal/A untuk Awan.mp3',
  'Es': 'audio/audio/contoh vokal/E untuk Es.mp3',
  'Ibu': 'audio/audio/contoh vokal/I untuk Ibu.mp3',
  'Ikan': 'audio/audio/contoh vokal/I untuk Ikan.mp3',
  'Itik': 'audio/audio/contoh vokal/I untuk Itik.mp3',
  'Obat': 'audio/audio/contoh vokal/O untuk Obat.mp3',
  'Obor': 'audio/audio/contoh vokal/O untuk Obor.mp3',
  'Ombak': 'audio/audio/contoh vokal/O untuk Ombak.mp3',
  'Ubi': 'audio/audio/contoh vokal/U untuk Ubi.mp3',
  'Udang': 'audio/audio/contoh vokal/U untuk Udang.mp3',
  'Ular': 'audio/audio/contoh vokal/U untuk Ular.mp3',
};

const _numberEmojis = ['⭐', '🍎', '🍌', '🐠', '🦋', '🌼'];

const _englishNumberWords = [
  'zero',
  'one',
  'two',
  'three',
  'four',
  'five',
  'six',
  'seven',
  'eight',
  'nine',
  'ten',
];

const _englishCountAudioAssets = <int, String>{
  1: 'audio/audio/audio_assets/let_us_count_one.mp3',
  2: 'audio/audio/audio_assets/let_us_count_one_two.mp3',
  3: 'audio/audio/audio_assets/let_us_count_one_two_three.mp3',
  4: 'audio/audio/audio_assets/let_us_count_one_two_three_four.mp3',
  5: 'audio/audio/audio_assets/let_us_count_one_two_three_four_five.mp3',
  6: 'audio/audio/audio_assets/let_us_count_one_two_three_four_five_six.mp3',
  7: 'audio/audio/audio_assets/let_us_count_one_two_three_four_five_six_seven.mp3',
  8: 'audio/audio/audio_assets/let_us_count_one_two_three_four_five_six_seven_eight.mp3',
  9: 'audio/audio/audio_assets/let_us_count_one_two_three_four_five_six_seven_eight_nine.mp3',
  10: 'audio/audio/audio_assets/let_us_count_one_two_three_four_five_six_seven_eight_nine_ten.mp3',
};

String _englishCountPrompt(int number) =>
    'Let us count: ${List.generate(number, (index) => _englishNumberWords[index + 1]).join(', ')}.';

const _englishAudioFiles = <String, String>{
  'a': 'a.mp3',
  'b': 'b.mp3',
  'c': 'c.mp3',
  'd': 'd.mp3',
  'e': 'e.mp3',
  'f': 'f.mp3',
  'g': 'g.mp3',
  'h': 'h.mp3',
  'i': 'i.mp3',
  'j': 'j.mp3',
  'k': 'k.mp3',
  'l': 'l.mp3',
  'm': 'm.mp3',
  'n': 'n.mp3',
  'o': 'o.mp3',
  'p': 'p.mp3',
  'q': 'q.mp3',
  'r': 'r.mp3',
  's': 's.mp3',
  't': 't.mp3',
  'u': 'u.mp3',
  'v': 'v.mp3',
  'w': 'w.mp3',
  'x': 'x.mp3',
  'y': 'y.mp3',
  'z': 'z.mp3',
  'zero': 'zero.mp3',
  'one': 'one.mp3',
  'two': 'two.mp3',
  'three': 'three.mp3',
  'four': 'four.mp3',
  'five': 'five.mp3',
  'six': 'six.mp3',
  'seven': 'seven.mp3',
  'eight': 'eight.mp3',
  'nine': 'nine.mp3',
  'ten': 'ten.mp3',
  'ant': 'ant.mp3',
  'apple': 'apple.mp3',
  'anchor': 'anchor.mp3',
  'astronaut': 'a_is_for_astronaut.mp3',
  'bamboo': 'bamboo.mp3',
  'bear': 'bear.mp3',
  'book': 'book.mp3',
  'cactus': 'cactus.mp3',
  'cat': 'cat.mp3',
  'cup': 'cup.mp3',
  'dog': 'dog.mp3',
  'door': 'door.mp3',
  'durian': 'durian.mp3',
  'edelweiss': 'edelweiss.mp3',
  'elephant': 'elephant.mp3',
  'eraser': 'eraser.mp3',
  'flametree': 'flame_tree.mp3',
  'fork': 'fork.mp3',
  'fox': 'fox.mp3',
  'glass': 'glass.mp3',
  'goat': 'goat.mp3',
  'grape': 'grape.mp3',
  'hat': 'hat.mp3',
  'hibiscus': 'hibiscus.mp3',
  'horse': 'horse.mp3',
  'iguana': 'iguana.mp3',
  'ink': 'ink.mp3',
  'jacket': 'jacket.mp3',
  'jaguar': 'jaguar.mp3',
  'jasmine': 'jasmine.mp3',
  'kangaroo': 'kangaroo.mp3',
  'key': 'key.mp3',
  'kiwi': 'kiwi.mp3',
  'lamp': 'lamp.mp3',
  'lavender': 'lavender.mp3',
  'lion': 'lion.mp3',
  'mango': 'mango.mp3',
  'monkey': 'monkey.mp3',
  'mug': 'mug.mp3',
  'narwhal': 'narwhal.mp3',
  'nectarine': 'nectarine.mp3',
  'notebook': 'notebook.mp3',
  'olive': 'olive.mp3',
  'oven': 'oven.mp3',
  'owl': 'owl.mp3',
  'pencil': 'pencil.mp3',
  'penguin': 'penguin.mp3',
  'pineapple': 'pineapple.mp3',
  'quail': 'quail.mp3',
  'quince': 'quince.mp3',
  'rabbit': 'rabbit.mp3',
  'radio': 'radio.mp3',
  'rose': 'rose.mp3',
  'snake': 'snake.mp3',
  'spoon': 'spoon.mp3',
  'sunflower': 'sunflower.mp3',
  'table': 'table.mp3',
  'tiger': 'tiger.mp3',
  'tomato': 'tomato.mp3',
  'ube': 'ube.mp3',
  'umbrella': 'umbrella.mp3',
  'urial': 'urial.mp3',
  'vanilla': 'vanilla.mp3',
  'vase': 'vase.mp3',
  'vulture': 'vulture.mp3',
  'watch': 'watch.mp3',
  'watermelon': 'watermelon.mp3',
  'whale': 'whale.mp3',
  'xanthium': 'xanthium.mp3',
  'xerus': 'xerus.mp3',
  'xylophone': 'xylophone.mp3',
  'yak': 'yak.mp3',
  'yarrow': 'yarrow.mp3',
  'yoyo': 'yo_yo.mp3',
  'zebra': 'zebra.mp3',
  'zinnia': 'zinnia.mp3',
  'zipper': 'zipper.mp3',
};

const _englishAdditionalAudioFiles = <String, String>{
  'ball': 'ball.mp3',
  'banana': 'banana.mp3',
  'cow': 'cow.mp3',
  'chair': 'chair.mp3',
  'fish': 'fish.mp3',
};

const _englishVowelExampleAudioFiles = <String, String>{
  'eagle': 'e_is_for_eagle.mp3',
  'egg': 'e_is_for_egg.mp3',
  'icecream': 'i_is_for_ice_cream.mp3',
  'unicorn': 'u_is_for_unicorn.mp3',
  'uniform': 'u_is_for_uniform.mp3',
  'octopus': 'o_is_for_octopus.mp3',
  'orange': 'o_is_for_orange.mp3',
};

const _englishDedicatedAudioAssets = <String, String>{
  'a': 'audio/audio/letters/a.mp3',
  'indigo': 'audio/audio/plant/indigo.mp3',
  'quilt': 'audio/audio/object/quilt.mp3',
};

const _englishVowelFolderAudioFiles = <String, String>{
  'ant': 'a_is_for_ant.mp3',
  'apple': 'a_is_for_apple.mp3',
  'elephant': 'e_is_for_elephant.mp3',
  'iguana': 'i_is_for_iguana.mp3',
  'ink': 'i_is_for_ink.mp3',
  'owl': 'o_is_for_owl.mp3',
  'umbrella': 'u_is_for_umbrella.mp3',
};

String? _englishAudioAsset(String word) {
  final key = _plantAudioKey(word);
  final dedicatedAsset = _englishDedicatedAudioAssets[key];
  if (dedicatedAsset != null) return dedicatedAsset;
  final additionalFileName = _englishAdditionalAudioFiles[key];
  if (additionalFileName != null) {
    return 'audio/audio/audio tambahan/$additionalFileName';
  }
  final fileName = _englishAudioFiles[key];
  return fileName == null ? null : 'audio/audio/audio_assets/$fileName';
}

String? _englishVowelExampleAudioAsset(String word) {
  final key = _plantAudioKey(word);
  final vowelFileName = _englishVowelFolderAudioFiles[key];
  if (vowelFileName != null) return 'audio/audio/vowel/$vowelFileName';
  final fileName = _englishVowelExampleAudioFiles[key];
  if (fileName != null) return 'audio/audio/audio_assets/$fileName';
  return _englishAudioAsset(word);
}

String? _englishFeedbackAudioAsset({
  required bool sessionComplete,
  required bool tryAgain,
}) {
  if (tryAgain) return 'audio/audio/audio_assets/let_s_try_again.mp3';
  return sessionComplete
      ? 'audio/audio/audio_assets/yay_great_job.mp3'
      : 'audio/audio/audio_assets/right.mp3';
}

class _LearningHome extends StatefulWidget {
  const _LearningHome({required this.initialLanguage});

  final _AppLanguage initialLanguage;

  @override
  State<_LearningHome> createState() => _LearningHomeState();
}

class _LearningHomeState extends State<_LearningHome>
    with SingleTickerProviderStateMixin {
  final FlutterTts _tts = FlutterTts();
  final AudioPlayer _audioPlayer = AudioPlayer();
  List<Map<String, String>>? _availableTtsVoices;
  bool _voiceLookupAttempted = false;
  int _speechRequestId = 0;
  Completer<void>? _speechCancellation;
  Future<void> _speechOperationQueue = Future<void>.value();
  late final AnimationController _shakeController;
  late _AppLanguage _language;
  _Section _section = _Section.home;
  _Category? _selectedCategory;
  int _selectedVowel = 0;
  int _score = 0;
  _Game? _activeGame;
  int _gameRound = 0;
  int _gameShuffleSeed = 0;
  int _wrongAttempts = 0;
  bool _gameFinished = false;

  @override
  void initState() {
    super.initState();
    _language = widget.initialLanguage;
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 440),
    );
  }

  String _text(String indonesian, String english) =>
      _language == _AppLanguage.indonesia ? indonesian : english;

  void _speakListenWord(String word) {
    unawaited(
      _speak(
        word,
        audioAsset: _language == _AppLanguage.indonesia
            ? _listenGameAudioAsset(word)
            : _englishAudioAsset(word),
      ),
    );
  }

  String _numberWord(int number) => _language == _AppLanguage.indonesia
      ? _numberWords[number]
      : _englishNumberWords[number];

  String _gameTitle(_Game game) {
    if (_language == _AppLanguage.indonesia) return game.title;
    return switch (game) {
      _Game.picture => 'Picture and Word',
      _Game.letter => 'Guess the Letter',
      _Game.object => 'Guess the Object',
      _Game.animal => 'Guess the Animal',
      _Game.plant => 'Guess the Plant',
      _Game.caseMatch => 'Upper and Lowercase',
      _Game.counting => 'Count Objects',
      _Game.numberWord => 'Number Names',
      _Game.listen => 'Listen and Guess',
      _Game.vowel => 'Vowels and Words',
    };
  }

  String _englishGameDescription(_Game game) => switch (game) {
    _Game.picture => 'Match the picture with its word.',
    _Game.letter => 'Choose the correct letter.',
    _Game.object => 'Choose the name of the object.',
    _Game.animal => 'Choose the correct animal name.',
    _Game.plant => 'Choose the correct plant name.',
    _Game.caseMatch => 'Match uppercase and lowercase letters.',
    _Game.counting => 'Choose the number that matches the objects.',
    _Game.numberWord => 'Match the number with its written name.',
    _Game.listen => 'Listen to the sound, then choose the answer.',
    _Game.vowel => 'Choose a word with the matching vowel.',
  };

  String _englishGameExample(_Game game) => switch (game) {
    _Game.picture => '🍎  with  apple',
    _Game.letter => 'Apple  A',
    _Game.object => '🪑  Chair',
    _Game.animal => '🐘  Elephant',
    _Game.plant => 'Jasmine',
    _Game.caseMatch => 'B  with  b',
    _Game.counting => '🍌 🍌 🍌  how many?',
    _Game.numberWord => '3  with  three',
    _Game.listen => '🔊  Listen, then choose',
    _Game.vowel => 'A - Apple',
  };

  (int, Completer<void>) _beginSpeechRequest() {
    final previousCancellation = _speechCancellation;
    if (previousCancellation != null && !previousCancellation.isCompleted) {
      previousCancellation.complete();
    }

    final cancellation = Completer<void>();
    final requestId = ++_speechRequestId;
    _speechCancellation = cancellation;
    return (requestId, cancellation);
  }

  bool _isCurrentSpeechRequest(int requestId) =>
      mounted && requestId == _speechRequestId;

  void _finishSpeechRequest(int requestId, Completer<void> cancellation) {
    if (requestId == _speechRequestId &&
        identical(_speechCancellation, cancellation)) {
      _speechCancellation = null;
    }
  }

  void _cancelSpeechRequest() {
    _speechRequestId++;
    final cancellation = _speechCancellation;
    _speechCancellation = null;
    if (cancellation != null && !cancellation.isCompleted) {
      cancellation.complete();
    }
  }

  Future<void> _stopCurrentSpeech({int? requestId}) {
    final stop = _speechOperationQueue.then((_) async {
      if (requestId != null && !_isCurrentSpeechRequest(requestId)) return;
      await Future.wait<void>([_tts.stop(), _audioPlayer.stop()]);
    });
    _speechOperationQueue = stop.then<void>(
      (_) {},
      onError: (Object error, StackTrace stackTrace) {},
    );
    return stop;
  }

  Future<void> _playAudioAssetInOrder(int requestId, String assetPath) {
    final play = _speechOperationQueue.then((_) async {
      if (!_isCurrentSpeechRequest(requestId)) return;
      await _audioPlayer.play(AssetSource(assetPath));
    });
    _speechOperationQueue = play.then<void>(
      (_) {},
      onError: (Object error, StackTrace stackTrace) {},
    );
    return play;
  }

  Future<List<Map<String, String>>> _ttsVoices() async {
    if (_voiceLookupAttempted) return _availableTtsVoices ?? const [];
    _voiceLookupAttempted = true;

    try {
      final result = await _tts.getVoices;
      if (result is! List) return const [];

      final voices = <Map<String, String>>[];
      for (final item in result) {
        if (item is! Map) continue;
        final voice = <String, String>{};
        for (final key in ['name', 'locale', 'identifier', 'gender']) {
          final value = item[key];
          if (value is String) voice[key] = value;
        }
        if (voice.containsKey('locale')) voices.add(voice);
      }
      _availableTtsVoices = voices;
      return voices;
    } on Exception catch (error) {
      debugPrint(
        'TTS voice discovery unavailable; using the default voice: $error',
      );
      return const [];
    }
  }

  Future<void> _configureTts(_AppLanguage language) async {
    await _tts.setLanguage(language.code);
    await _tts.setSpeechRate(kIsWeb ? 0.9 : 0.48);
    await _tts.setPitch(1.12);
    await _tts.setVolume(1.0);
    await _tts.awaitSpeakCompletion(true);

    final languagePrefix = language.code.split('-').first.toLowerCase();
    final voices = (await _ttsVoices()).where((voice) {
      final locale = voice['locale']?.replaceAll('_', '-').toLowerCase();
      return locale != null &&
          (locale == language.code.toLowerCase() ||
              locale.startsWith('$languagePrefix-'));
    }).toList();
    if (voices.isEmpty) return;

    int voiceScore(Map<String, String> voice) {
      final locale = voice['locale']?.replaceAll('_', '-').toLowerCase();
      final name = voice['name']?.toLowerCase() ?? '';
      final gender = voice['gender']?.toLowerCase() ?? '';
      var score = locale == language.code.toLowerCase() ? 4 : 0;
      if (gender.contains('female')) score += 3;
      if ([
        'female',
        'woman',
        'natural',
        'neural',
        'enhanced',
      ].any(name.contains)) {
        score++;
      }
      return score;
    }

    voices.sort((left, right) => voiceScore(right).compareTo(voiceScore(left)));
    final voice = voices.first;
    final usesNativeVoiceIdentifier =
        !kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.iOS ||
            defaultTargetPlatform == TargetPlatform.macOS);
    final identifier = voice['identifier'];
    final name = voice['name'];
    final locale = voice['locale'];
    final settings = usesNativeVoiceIdentifier && identifier != null
        ? {'identifier': identifier}
        : name != null && locale != null
        ? {'name': name, 'locale': locale}
        : null;
    if (settings == null) return;

    try {
      await _tts.setVoice(settings);
    } on Exception catch (error) {
      debugPrint(
        'TTS voice selection unavailable; using the language default: $error',
      );
    }
  }

  Future<bool> _tryPlayAudioAsset(
    String assetPath, {
    required int requestId,
    required Completer<void> cancellation,
    bool waitForCompletion = false,
  }) async {
    Completer<void>? audioComplete;
    StreamSubscription<void>? completionSubscription;
    if (waitForCompletion) {
      audioComplete = Completer<void>();
      completionSubscription = _audioPlayer.onPlayerComplete.listen((_) {
        if (!audioComplete!.isCompleted) audioComplete.complete();
      });
    }

    try {
      if (!_isCurrentSpeechRequest(requestId)) return false;
      await _playAudioAssetInOrder(requestId, assetPath);
      if (audioComplete != null) {
        await Future.any<void>([audioComplete.future, cancellation.future])
            .timeout(const Duration(seconds: 15));
      }
      return _isCurrentSpeechRequest(requestId);
    } on Exception catch (error) {
      if (!_isCurrentSpeechRequest(requestId)) return false;
      await _stopCurrentSpeech(requestId: requestId);
      debugPrint(
        'Audio asset "$assetPath" failed to load or play; falling back to TTS: $error',
      );
      return false;
    } finally {
      await completionSubscription?.cancel();
    }
  }

  Future<void> _runSpeechRequest(
    int requestId,
    Completer<void> cancellation,
    String text, {
    required _AppLanguage language,
    String? audioAsset,
    bool waitForAudioCompletion = false,
  }) async {
    try {
      await _stopCurrentSpeech(requestId: requestId);
      if (!_isCurrentSpeechRequest(requestId)) return;

      if (audioAsset != null) {
        final played = await _tryPlayAudioAsset(
          audioAsset,
          requestId: requestId,
          cancellation: cancellation,
          waitForCompletion: waitForAudioCompletion,
        );
        if (played || !_isCurrentSpeechRequest(requestId)) return;
      }

      await _configureTts(language);
      if (!_isCurrentSpeechRequest(requestId)) return;
      await _tts.speak(text);
    } on Exception catch (error) {
      if (!_isCurrentSpeechRequest(requestId)) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _text(
              'Suara belum tersedia di perangkat ini: $error',
              'Voice is not available on this device: $error',
            ),
          ),
          backgroundColor: _palette[0],
        ),
      );
    }
  }

  Future<void> _speak(
    String text, {
    String? audioAsset,
    bool waitForAudioCompletion = false,
  }) async {
    final language = _language;
    final (requestId, cancellation) = _beginSpeechRequest();
    try {
      await _runSpeechRequest(
        requestId,
        cancellation,
        text,
        language: language,
        audioAsset: audioAsset,
        waitForAudioCompletion: waitForAudioCompletion,
      );
    } finally {
      _finishSpeechRequest(requestId, cancellation);
    }
  }

  Future<void> _playCorrectFeedback({required bool sessionComplete}) async {
    final language = _language;
    final (requestId, cancellation) = _beginSpeechRequest();
    try {
      await _runSpeechRequest(
        requestId,
        cancellation,
        language == _AppLanguage.indonesia
            ? sessionComplete
                  ? 'Yeay, kamu hebat!!!'
                  : 'Benar!!!'
            : sessionComplete
            ? 'Yay, great job!!!'
            : 'Correct!!!',
        language: language,
        audioAsset: language == _AppLanguage.indonesia
            ? sessionComplete
                  ? 'audio/1 kamu hebat.mp3'
                  : 'audio/Benar.mp3'
            : _englishFeedbackAudioAsset(
                sessionComplete: sessionComplete,
                tryAgain: false,
              ),
      );
    } finally {
      _finishSpeechRequest(requestId, cancellation);
    }
  }

  Future<void> _playTryAgainFeedback({required bool sessionComplete}) async {
    final language = _language;
    final isIndonesian = language == _AppLanguage.indonesia;
    final (requestId, cancellation) = _beginSpeechRequest();
    try {
      await _runSpeechRequest(
        requestId,
        cancellation,
        isIndonesian ? 'Coba lagi' : 'Try again.',
        language: language,
        audioAsset: isIndonesian
            ? 'audio/2 ayo coba lagi.mp3'
            : _englishFeedbackAudioAsset(
                sessionComplete: sessionComplete,
                tryAgain: true,
              ),
        waitForAudioCompletion: sessionComplete,
      );
      if (!sessionComplete || !_isCurrentSpeechRequest(requestId)) return;

      await _runSpeechRequest(
        requestId,
        cancellation,
        isIndonesian ? 'Yeay, kamu hebat!!!' : "Yay, great job!!!",
        language: language,
        audioAsset: isIndonesian
            ? 'audio/1 kamu hebat.mp3'
            : _englishFeedbackAudioAsset(
                sessionComplete: sessionComplete,
                tryAgain: false,
              ),
      );
    } finally {
      _finishSpeechRequest(requestId, cancellation);
    }
  }

  Future<void> _stopSpeech() async {
    _cancelSpeechRequest();
    try {
      await _stopCurrentSpeech();
    } on Exception catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _text(
              'Suara tidak dapat dihentikan: $error',
              'Sound could not be stopped: $error',
            ),
          ),
          backgroundColor: _palette[0],
        ),
      );
    }
  }

  void _selectSection(_Section section) {
    setState(() {
      _section = section;
      _selectedCategory = null;
      _activeGame = null;
    });
  }

  void _openLetter(int index, _Category category) {
    final lesson = _letters[index];
    unawaited(
      _speak(
        lesson.letter,
        audioAsset: _language == _AppLanguage.indonesia
            ? _letterAudioAssets[lesson.letter] ??
                  _spellingAudioAsset(index, lesson.letter)
            : _englishAudioAsset(lesson.letter),
      ),
    );
    showDialog<void>(
      context: context,
      builder: (context) => _LetterDialog(
        index: index,
        category: category,
        language: _language,
        onSpeak: (text) => _speak(
          text,
          audioAsset: _language != _AppLanguage.indonesia
              ? _englishAudioAsset(text)
              : text == _letters[index].letter
              ? _letterAudioAssets[text] ?? _spellingAudioAsset(index, text)
              : _wordAudioAsset(text, category) ??
                    (category == _Category.plants
                        ? _spellingAudioAsset(index, text)
                        : null),
        ),
        onStop: _stopSpeech,
        onMove: (nextIndex) {
          Navigator.of(context).pop();
          _openLetter(nextIndex, category);
        },
      ),
    );
  }

  void _openNumber(int number) {
    showDialog<void>(
      context: context,
      builder: (context) => _NumberDialog(
        number: number,
        language: _language,
        onSpeak: (text) => _speak(
          text,
          audioAsset: _language == _AppLanguage.indonesia
              ? text == _numberWords[number]
                    ? _numberAudioAssets[text]
                    : null
              : text == _englishNumberWords[number]
              ? _englishAudioAsset(text)
              : null,
        ),
        onCount: (text) => _speak(
          text,
          audioAsset: _language == _AppLanguage.indonesia
              ? null
              : _englishCountAudioAssets[number],
          waitForAudioCompletion:
              _language == _AppLanguage.english &&
              _englishCountAudioAssets.containsKey(number),
        ),
        onStop: _stopSpeech,
        onMove: (nextNumber) {
          Navigator.of(context).pop();
          _openNumber(nextNumber);
        },
      ),
    );
  }

  void _startGame(_Game game) {
    setState(() {
      _section = _Section.games;
      _activeGame = game;
      _gameRound = 0;
      _score = 0;
      _wrongAttempts = 0;
      _gameFinished = false;
      _gameShuffleSeed = Random().nextInt(0x7fffffff);
    });
    if (game == _Game.listen) {
      _speakListenWord(_questionFor(game, 0, _language).audioText);
    }
  }

  void _showGameFeedback(
    String message, {
    required Color color,
    Duration duration = const Duration(milliseconds: 900),
  }) {
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..removeCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: color,
          duration: duration,
        ),
      );
  }

  void _answerGame(String answer, _GameQuestion question) {
    if (_gameFinished) return;
    final isCorrect = answer == question.answer;
    final isLastQuestion = _gameRound == 9;

    if (isCorrect) {
      setState(() {
        _score++;
        _wrongAttempts = 0;
        if (isLastQuestion) {
          _gameFinished = true;
        } else {
          _gameRound++;
        }
      });
      _playCorrectFeedback(sessionComplete: isLastQuestion);
      _showGameFeedback(
        isLastQuestion
            ? _text('Yeay, kamu hebat!!!', 'Yay, great job!!!')
            : _text('Benar!!!', 'Correct!!!'),
        color: _palette[3],
        duration: isLastQuestion
            ? const Duration(milliseconds: 2500)
            : const Duration(milliseconds: 900),
      );
    } else {
      final shouldAdvance = _wrongAttempts + 1 >= 3;
      final sessionComplete = shouldAdvance && isLastQuestion;
      setState(() {
        if (shouldAdvance) {
          _wrongAttempts = 0;
          if (sessionComplete) {
            _gameFinished = true;
          } else {
            _gameRound++;
          }
        } else {
          _wrongAttempts++;
        }
      });
      _shakeController.forward(from: 0);
      _playTryAgainFeedback(sessionComplete: sessionComplete);
      _showGameFeedback(_text('Coba lagi', 'Try again'), color: _palette[0]);
      if (sessionComplete) {
        Future<void>.delayed(const Duration(milliseconds: 900), () {
          _showGameFeedback(
            _text('yeay ,kamu hebat!!!', 'Yay, great job!!!'),
            color: _palette[3],
          );
        });
      }
    }
  }

  @override
  void dispose() {
    _cancelSpeechRequest();
    unawaited(_tts.stop());
    unawaited(_audioPlayer.dispose());
    _shakeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFFFBF2), _background, Color(0xFFFFF1DE)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 920),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _topBar(),
                    const SizedBox(height: 14),
                    if (_section != _Section.home) ...[
                      _sectionHeading(),
                      SizedBox(
                        height:
                            _section == _Section.letters &&
                                _selectedCategory != null
                            ? 14
                            : 22,
                      ),
                    ] else
                      const SizedBox(height: 34),
                    if (_section == _Section.home) _homePage(),
                    if (_section == _Section.letters) _lettersPage(),
                    if (_section == _Section.vowels) _vowelsPage(),
                    if (_section == _Section.numbers) _numbersPage(),
                    if (_section == _Section.games) _gamesPage(),
                    const SizedBox(height: 30),
                    Center(
                      child: Text(
                        _text(
                          '© 2026 Belajar Bersama · Taman Belajar Ceria',
                          '© 2026 Learning Together · Happy Learning Garden',
                        ),
                        textAlign: TextAlign.center,
                        style: TextStyle(color: _muted, fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _topBar() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 520;
        final textScale = _responsiveTextScale(context);
        final baseSize = compact ? 16.0 : 20.0;
        final size = max(compact ? 20.0 : 42.0, baseSize * textScale + 8);
        final height = max(compact ? 34.0 : 46.0, baseSize * textScale + 12);
        final contentWidth = max(0.0, constraints.maxWidth - 24);
        final navigationItems = [
          for (var i = 0; i < 6; i++)
            Padding(
              padding: EdgeInsets.only(right: compact ? 3 : 6),
              child: Container(
                width: size,
                height: height,
                decoration: BoxDecoration(
                  color: _palette[i % _palette.length],
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.55),
                    width: 1.5,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: _palette[i % _palette.length].withValues(
                        alpha: 0.4,
                      ),
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: Text(
                  i < 3 ? String.fromCharCode(65 + i) : '${i - 2}',
                  style: TextStyle(
                    color: _textPrimary,
                    fontSize: baseSize,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
        ];
        final navigationWidth =
            size * navigationItems.length +
            (compact ? 3 : 6) * navigationItems.length;
        final navigation = navigationWidth <= contentWidth
            ? Row(mainAxisSize: MainAxisSize.min, children: navigationItems)
            : Wrap(
                spacing: compact ? 3 : 6,
                runSpacing: 3,
                children: navigationItems,
              );
        return Container(
          padding: EdgeInsets.all(compact ? 10 : 14),
          decoration: BoxDecoration(
            color: _panel.withValues(alpha: 0.92),
            border: Border.all(color: _line, width: 1.5),
            borderRadius: BorderRadius.circular(24),
            boxShadow: const [
              BoxShadow(
                color: Color(0x164A6B4E),
                blurRadius: 16,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: compact ? 8 : 12,
            runSpacing: 8,
            children: [
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: compact ? 9 : 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: _palette[3].withValues(alpha: 0.13),
                  border: Border.all(
                    color: _palette[3].withValues(alpha: 0.48),
                  ),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.school_rounded,
                      color: _palette[3],
                      size: compact ? 18 : 22,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        _text('Teman Belajar', 'Learn & Play'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: _textPrimary,
                          fontSize: compact ? 12 : 14,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              navigation,
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final language in _AppLanguage.values)
                    Padding(
                      padding: EdgeInsets.only(right: compact ? 2 : 4),
                      child: OutlinedButton(
                        key: ValueKey('language-${language.shortLabel}'),
                        onPressed: () async {
                          setState(() => _language = language);
                          await _stopSpeech();
                        },
                        style: OutlinedButton.styleFrom(
                          minimumSize: Size(compact ? 34 : 48, 38),
                          padding: EdgeInsets.symmetric(
                            horizontal: compact ? 4 : 8,
                          ),
                          foregroundColor: _textPrimary,
                          backgroundColor: _language == language
                              ? _palette[2].withValues(alpha: 0.24)
                              : _panel,
                          side: BorderSide(
                            color: _language == language ? _palette[2] : _line,
                            width: _language == language ? 2 : 1,
                          ),
                        ),
                        child: Text(
                          language.shortLabel,
                          style: const TextStyle(fontWeight: FontWeight.w900),
                        ),
                      ),
                    ),
                ],
              ),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: compact ? 8 : 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: _palette[1].withValues(alpha: 0.14),
                  border: Border.all(color: _palette[1], width: 2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.star_rounded,
                      color: _palette[1],
                      size: compact ? 19 : 24,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '$_score',
                      style: TextStyle(
                        color: _palette[1],
                        fontSize: compact ? 15 : 17,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _sectionHeading() {
    final title = switch (_section) {
      _Section.home => '',
      _Section.letters => _text('Huruf', 'Letters'),
      _Section.vowels => _text('Vokal', 'Vowels'),
      _Section.numbers => _text('Angka', 'Numbers'),
      _Section.games => _text('Main', 'Games'),
    };
    final accent = switch (_section) {
      _Section.home => _primary,
      _Section.letters => _palette[0],
      _Section.vowels => _palette[3],
      _Section.numbers => _palette[1],
      _Section.games => _palette[4],
    };
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 10,
      runSpacing: 8,
      children: [
        OutlinedButton.icon(
          key: const ValueKey('back-to-home'),
          onPressed: () => _selectSection(_Section.home),
          icon: const Icon(Icons.chevron_left_rounded),
          label: Text(_text('Kembali', 'Back')),
          style: OutlinedButton.styleFrom(
            foregroundColor: _textPrimary,
            backgroundColor: _panel,
            side: BorderSide(color: accent.withValues(alpha: 0.55)),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 11),
          decoration: BoxDecoration(
            color: accent.withValues(alpha: 0.13),
            border: Border.all(
              color: accent.withValues(alpha: 0.65),
              width: 1.5,
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.auto_awesome_rounded, color: accent, size: 19),
              const SizedBox(width: 7),
              Flexible(
                child: Text(
                  '${_text('Menu', 'Menu')}: $title',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: accent, fontWeight: FontWeight.w900),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _homePage() {
    const menus = [
      (_Section.letters, null, '🔤'),
      (_Section.vowels, null, '🗣️'),
      (_Section.numbers, null, '🔢'),
      (_Section.games, null, '🎮'),
    ];
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
          decoration: BoxDecoration(
            color: const Color(0xFFFFE9B8).withValues(alpha: 0.55),
            border: Border.all(color: _palette[1].withValues(alpha: 0.55)),
            borderRadius: BorderRadius.circular(26),
            boxShadow: const [
              BoxShadow(
                color: Color(0x124A6B4E),
                blurRadius: 12,
                offset: Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            children: [
              Text(
                _text('Pilih Menu Belajar', 'Choose a Learning Menu'),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall
                    ?.copyWith(color: const Color(0xFF477E54), fontSize: 30),
              ),
              const SizedBox(height: 8),
              Text(
                _text(
                  'Klik menu pilihan di bawah untuk mulai petualangan!',
                  'Tap a menu below to start the adventure!',
                ),
                textAlign: TextAlign.center,
                style: TextStyle(color: _muted, fontSize: 16),
              ),
            ],
          ),
        ),
        const SizedBox(height: 34),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth < 480
                ? 2
                : constraints.maxWidth < 760
                ? 3
                : 4;
            return GridView.builder(
              key: const ValueKey('main-menu'),
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: menus.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
                childAspectRatio: _scaledAspectRatio(
                  context,
                  columns == 2 ? 1 : 1.05,
                ),
              ),
              itemBuilder: (context, index) {
                final (section, _, emoji) = menus[index];
                final label = switch (section) {
                  _Section.letters => _text('Huruf', 'Letters'),
                  _Section.vowels => _text('Vokal', 'Vowels'),
                  _Section.numbers => _text('Angka', 'Numbers'),
                  _Section.games => _text('Main', 'Games'),
                  _Section.home => '',
                };
                final color = _palette[index % _palette.length];
                return _LearningCard(
                  key: ValueKey('menu-${section.name}'),
                  color: color,
                  selected: index == 0,
                  onTap: () => _selectSection(section),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(emoji, style: const TextStyle(fontSize: 36)),
                      const SizedBox(height: 8),
                      Text(
                        label,
                        style: const TextStyle(
                          color: _textPrimary,
                          fontSize: 21,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }

  Widget _pageIntro(String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
        decoration: BoxDecoration(
          color: const Color(0xFFE6F4E4).withValues(alpha: 0.76),
          border: Border.all(color: _palette[2].withValues(alpha: 0.48)),
          borderRadius: BorderRadius.circular(22),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 5),
            Text(
              subtitle,
              style: const TextStyle(color: _muted, height: 1.5, fontSize: 15),
            ),
          ],
        ),
      ),
    );
  }

  Widget _lettersPage() {
    final category = _selectedCategory;
    if (category == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            _text('Pilih Kategori Kata', 'Choose a Word Category'),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall
                ?.copyWith(color: _palette[1]),
          ),
          const SizedBox(height: 6),
          Text(
            _text(
              'Pilih topik yang ingin kamu pelajari hari ini',
              'Choose a topic you want to learn today',
            ),
            textAlign: TextAlign.center,
            style: TextStyle(color: _muted),
          ),
          const SizedBox(height: 22),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 544),
            child: Column(
              children: _Category.values
                  .map(
                    (item) => Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: _CategoryMenuCard(
                        category: item,
                        language: _language,
                        onTap: () => setState(() => _selectedCategory = item),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              key: const ValueKey('back-to-categories'),
              onPressed: () => setState(() => _selectedCategory = null),
              icon: const Icon(Icons.chevron_left_rounded, size: 20),
              label: Text(
                _text('Kembali ke kategori', 'Back to categories'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: _textPrimary,
                backgroundColor: _panel,
                minimumSize: const Size(0, 44),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                side: BorderSide(color: _textPrimary.withValues(alpha: 0.55)),
                shape: const StadiumBorder(),
                textStyle: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
        _pageIntro(
          _text(
            'Huruf ${category.title}',
            'Letters: ${category.titleFor(_language)}',
          ),
          _text(
            'Pilih huruf untuk melihat satu contoh ${category.title.toLowerCase()}.',
            'Choose a letter to see one ${category.titleFor(_language).toLowerCase()} example.',
          ),
        ),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth < 520
                ? 2
                : constraints.maxWidth < 760
                ? 3
                : 4;
            return GridView.builder(
              key: const ValueKey('letter-grid'),
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _letters.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: _scaledAspectRatio(
                  context,
                  columns == 2 ? 0.86 : 0.95,
                ),
              ),
              itemBuilder: (context, index) {
                final lesson = _letters[index];
                final word = _wordForLetter(lesson, category, _language);
                return _LearningCard(
                  color: category.color,
                  onTap: () => _openLetter(index, category),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _CategoryWordImage(
                        category: category,
                        word: word,
                        letter: lesson.letter,
                        index: 0,
                        size: 58,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${lesson.letter}${lesson.letter.toLowerCase()}',
                              style: const TextStyle(
                                color: _textPrimary,
                                fontSize: 30,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              word,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: _textPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }

  Widget _vowelsPage() {
    final vowel = _vowels[_selectedVowel];
    final color = _palette[_selectedVowel % _palette.length];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _pageIntro(
          _text('Huruf Vokal', 'Vowel Letters'),
          _text(
            'Ada lima huruf vokal: a, i, u, e, o. Pilih huruf, lalu ikuti ucapannya.',
            'There are five vowels: a, i, u, e, o. Choose a letter, then repeat its sound.',
          ),
        ),
        Row(
          children: List.generate(_vowels.length, (index) {
            final selected = index == _selectedVowel;
            final tileColor = _palette[index % _palette.length];
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.only(right: 7),
                child: _LearningCard(
                  color: tileColor,
                  selected: selected,
                  onTap: () {
                    setState(() => _selectedVowel = index);
                    unawaited(
                      _speak(
                        _vowels[index].letter,
                        audioAsset: _language == _AppLanguage.indonesia
                            ? _vowelAudioAssets[_vowels[index].letter]
                            : _englishAudioAsset(_vowels[index].letter),
                      ),
                    );
                  },
                  child: Text(
                    _vowels[index].letter,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: _textPrimary,
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Container(
              width: 112,
              height: 116,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [color.withValues(alpha: 0.3), _panel],
                ),
                border: Border.all(color: color, width: 2.5),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: color.withValues(alpha: 0.17),
                    blurRadius: 12,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: Text(
                '${vowel.letter}${vowel.letter.toLowerCase()}',
                style: const TextStyle(
                  color: _textPrimary,
                  fontSize: 38,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _text(
                      'Ini huruf vokal ${vowel.letter}.',
                      'This is the vowel ${vowel.letter}.',
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _text(
                      'Ucapkan bunyinya pelan-pelan: ${vowel.letter.toLowerCase()} ... ${vowel.letter.toLowerCase()} ... ${vowel.letter.toLowerCase()}',
                      'Say the sound slowly: ${vowel.letter.toLowerCase()} ... ${vowel.letter.toLowerCase()} ... ${vowel.letter.toLowerCase()}',
                    ),
                    style: const TextStyle(color: _muted, height: 1.4),
                  ),
                  const SizedBox(height: 9),
                  FilledButton.icon(
                    onPressed: () => _speak(
                      vowel.letter,
                      audioAsset: _language == _AppLanguage.indonesia
                          ? _vowelAudioAssets[vowel.letter]
                          : _englishAudioAsset(vowel.letter),
                    ),
                    icon: const Icon(Icons.volume_up_rounded),
                    label: Text(_text('Dengar vokal', 'Hear the vowel')),
                    style: FilledButton.styleFrom(
                      backgroundColor: color,
                      foregroundColor: _textPrimary,
                    ),
                  ),
                  IconButton(
                    key: const ValueKey('stop-speech'),
                    tooltip: _language == _AppLanguage.indonesia
                        ? 'Hentikan suara'
                        : 'Stop sound',
                    onPressed: _stopSpeech,
                    icon: const Icon(Icons.stop_circle_rounded),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth < 520
                ? 1
                : constraints.maxWidth < 760
                ? 2
                : 3;
            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: vowel.examples.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: _scaledAspectRatio(
                  context,
                  columns == 1 ? 3.2 : 1.4,
                ),
              ),
              itemBuilder: (context, index) {
                final example = vowel.examples[index];
                final word = _language == _AppLanguage.english
                    ? _englishVowelWords[vowel.letter]![index]
                    : example.word;
                final exampleColor =
                    _palette[(index + _selectedVowel) % _palette.length];
                return _LearningCard(
                  color: exampleColor,
                  onTap: () => _speak(
                    _language == _AppLanguage.indonesia
                        ? '$word, dimulai dengan huruf ${vowel.letter}'
                        : word,
                    audioAsset: _language == _AppLanguage.indonesia
                        ? _vowelExampleAudioAsset(example.word)
                        : _englishVowelExampleAudioAsset(word),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _VowelExampleImage(
                          word: word,
                          emoji: _emojiForWord(word),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          word,
                          style: const TextStyle(
                            color: _textPrimary,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            decoration: TextDecoration.underline,
                            decorationColor: _textPrimary,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Icon(
                          Icons.volume_up_rounded,
                          size: 18,
                          color: _textPrimary,
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }

  Widget _numbersPage() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _pageIntro(
          _text('Belajar Angka', 'Learn Numbers'),
          _text(
            'Ketuk sebuah angka, lalu hitung benda-bendanya bersama-sama.',
            'Tap a number, then count the objects together.',
          ),
        ),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth < 440
                ? 2
                : constraints.maxWidth < 720
                ? 3
                : 4;
            return GridView.builder(
              key: const ValueKey('number-grid'),
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _numberWords.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: _scaledAspectRatio(context, 1.0),
              ),
              itemBuilder: (context, number) {
                final color = _palette[number % _palette.length];
                return _LearningCard(
                  color: color,
                  onTap: () => _openNumber(number),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '$number',
                        style: const TextStyle(
                          color: _textPrimary,
                          fontSize: 34,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Text(
                        _numberWord(number),
                        style: const TextStyle(
                          color: _textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }

  Widget _gamesPage() {
    final game = _activeGame;
    if (game != null) {
      final rawQuestion = _questionFor(game, _gameRound, _language);
      final shuffledOptions = [...rawQuestion.options]
        ..shuffle(
          Random(_gameShuffleSeed + _gameRound * 7919 + game.index * 104729),
        );
      final question = _GameQuestion(
        prompt: rawQuestion.prompt,
        emoji: rawQuestion.emoji,
        answer: rawQuestion.answer,
        options: shuffledOptions,
        audioText: rawQuestion.audioText,
      );
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconButton(
                key: const ValueKey('back-to-games'),
                onPressed: () => setState(() => _activeGame = null),
                icon: const Icon(Icons.arrow_back_rounded),
              ),
              Expanded(
                child: Text(
                  _gameTitle(game),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              Text(
                '⭐ $_score',
                style: TextStyle(
                  color: _palette[1],
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          LinearProgressIndicator(
            value: ((_gameRound % 10) + 1) / 10,
            minHeight: 8,
            borderRadius: BorderRadius.circular(8),
            color: game.color,
            backgroundColor: _panel,
          ),
          const SizedBox(height: 8),
          Text(
            '${_text('Soal', 'Question')} ${(_gameRound % 10) + 1} ${_text('dari', 'of')} 10',
            style: const TextStyle(color: _muted),
          ),
          const SizedBox(height: 12),
          AnimatedBuilder(
            animation: _shakeController,
            child: _LearningCard(
              color: game.color,
              child: SizedBox(
                width: double.infinity,
                child: Column(
                  children: [
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: game == _Game.plant
                          ? () => _speak(
                              question.answer,
                              audioAsset: _language == _AppLanguage.indonesia
                                  ? _plantAudioAsset(question.answer)
                                  : _englishAudioAsset(question.answer),
                            )
                          : null,
                      child: _GameQuestionIllustration(
                        word: question.answer,
                        emoji: question.emoji,
                        size: 72,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      question.prompt,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (game == _Game.listen)
                      Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            OutlinedButton.icon(
                              onPressed: () =>
                                  _speakListenWord(question.audioText),
                              icon: const Icon(Icons.volume_up_rounded),
                              label: Text(
                                _text('Dengarkan lagi', 'Listen again'),
                              ),
                            ),
                            IconButton(
                              key: const ValueKey('stop-speech'),
                              tooltip: _language == _AppLanguage.indonesia
                                  ? 'Hentikan suara'
                                  : 'Stop sound',
                              onPressed: _stopSpeech,
                              icon: const Icon(Icons.stop_circle_rounded),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
            builder: (context, child) {
              final progress = _shakeController.value;
              final offset = sin(progress * pi * 8) * (1 - progress) * 8;
              return Transform.translate(
                key: const ValueKey('game-question-shake'),
                offset: Offset(offset, 0),
                child: child,
              );
            },
          ),
          const SizedBox(height: 16),
          ...question.options.asMap().entries.map((entry) {
            final option = entry.value;
            final optionColor =
                _palette[(entry.key + game.index) % _palette.length];
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  key: ValueKey('answer-$option'),
                  onPressed: _gameFinished
                      ? null
                      : () => _answerGame(option, question),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      vertical: 15,
                      horizontal: 18,
                    ),
                    side: BorderSide(color: optionColor, width: 2),
                    backgroundColor: optionColor.withValues(alpha: 0.13),
                    foregroundColor: _textPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: Text(
                    option,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            );
          }),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _pageIntro(
          _text('Ayo Main!', 'Let us Play!'),
          _text(
            'Pilih permainan. Setiap jawaban benar membawa bintang.',
            'Choose a game. Every correct answer earns a star.',
          ),
        ),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth < 600 ? 1 : 2;
            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _Game.values.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: _scaledAspectRatio(
                  context,
                  columns == 1 ? 2.5 : 1.8,
                ),
              ),
              itemBuilder: (context, index) {
                final game = _Game.values[index];
                return _LearningCard(
                  key: ValueKey('game-card-${game.name}'),
                  color: game.color,
                  onTap: () => _startGame(game),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _gameTitle(game),
                        style: const TextStyle(
                          color: _textPrimary,
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        _text(game.description, _englishGameDescription(game)),
                        style: const TextStyle(color: _muted),
                      ),
                      const SizedBox(height: 8),
                      if (game == _Game.plant)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _PlantCharacter(word: 'Melati', size: 32),
                            const SizedBox(width: 6),
                            Text(
                              _text(game.example, _englishGameExample(game)),
                              style: const TextStyle(
                                color: _textPrimary,
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        )
                      else
                        Text(
                          _text(game.example, _englishGameExample(game)),
                          style: const TextStyle(
                            color: _textPrimary,
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }
}

class _LearningCard extends StatelessWidget {
  const _LearningCard({
    super.key,
    required this.color,
    required this.child,
    this.onTap,
    this.selected = false,
  });

  final Color color;
  final Widget child;
  final VoidCallback? onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final tint = color.withValues(alpha: selected ? 0.22 : 0.12);
    return Material(
      color: tint,
      borderRadius: BorderRadius.circular(23),
      elevation: 1.5,
      shadowColor: color.withValues(alpha: 0.2),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(23),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [tint, _panel.withValues(alpha: 0.86)],
            ),
            border: Border.all(
              color: color.withValues(alpha: selected ? 0.95 : 0.62),
              width: selected ? 2.5 : 1.5,
            ),
            borderRadius: BorderRadius.circular(23),
          ),
          child: DefaultTextStyle(
            style: const TextStyle(color: _textPrimary),
            child: child,
          ),
        ),
      ),
    );
  }
}

class _CategoryMenuCard extends StatelessWidget {
  const _CategoryMenuCard({
    required this.category,
    required this.language,
    required this.onTap,
  });

  final _Category category;
  final _AppLanguage language;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = category.color;
    return Material(
      color: color.withValues(alpha: 0.10),
      borderRadius: BorderRadius.circular(22),
      elevation: 1.5,
      shadowColor: color.withValues(alpha: 0.18),
      child: InkWell(
        key: ValueKey('category-${category.name}'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Container(
          constraints: const BoxConstraints(minHeight: 88),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [color.withValues(alpha: 0.16), _panel],
            ),
            border: Border.all(
              color: color.withValues(alpha: 0.66),
              width: 1.5,
            ),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  category.emoji,
                  style: const TextStyle(fontSize: 28),
                ),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Text(
                  category.titleFor(language),
                  style: const TextStyle(
                    color: _textPrimary,
                    fontSize: 23,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              Icon(Icons.arrow_forward_rounded, color: color),
            ],
          ),
        ),
      ),
    );
  }
}

class _LetterDialog extends StatelessWidget {
  const _LetterDialog({
    required this.index,
    required this.category,
    required this.language,
    required this.onSpeak,
    required this.onStop,
    required this.onMove,
  });

  final int index;
  final _Category category;
  final _AppLanguage language;
  final Future<void> Function(String) onSpeak;
  final Future<void> Function() onStop;
  final ValueChanged<int> onMove;

  @override
  Widget build(BuildContext context) {
    final lesson = _letters[index];
    final word = _wordForLetter(lesson, category, language);
    final words = [word];
    final color = category.color;
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      backgroundColor: _panel,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: color.withValues(alpha: 0.72), width: 2.5),
        borderRadius: BorderRadius.circular(28),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 520,
          maxHeight: _dialogMaxHeight(context),
        ),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _DialogHeader(
                  title: language == _AppLanguage.indonesia
                      ? 'HURUF ${lesson.letter}'
                      : 'LETTER ${lesson.letter}',
                  onClose: () => Navigator.pop(context),
                  language: language,
                ),
                const SizedBox(height: 12),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final compact =
                        constraints.maxWidth < 420 ||
                        _responsiveTextScale(context) > 1.25;
                    final overview = compact
                        ? Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  _letterBadge(lesson.letter, color, size: 72),
                                  const SizedBox(width: 12),
                                  _CategoryWordImage(
                                    category: category,
                                    word: word,
                                    letter: lesson.letter,
                                    index: 0,
                                    size: 64,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                word,
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.titleLarge
                                    ?.copyWith(color: _textPrimary),
                              ),
                              Text(
                                language == _AppLanguage.indonesia
                                    ? 'Ketuk contoh kata untuk mendengarnya'
                                    : 'Tap an example word to hear it',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: _muted, fontSize: 12),
                              ),
                            ],
                          )
                        : Row(
                            children: [
                              _letterBadge(lesson.letter, color, size: 96),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Row(
                                  children: [
                                    _CategoryWordImage(
                                      category: category,
                                      word: word,
                                      letter: lesson.letter,
                                      index: 0,
                                      size: 72,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            word,
                                            style: Theme.of(context)
                                                .textTheme
                                                .titleLarge
                                                ?.copyWith(color: _textPrimary),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            language == _AppLanguage.indonesia
                                                ? 'Ketuk contoh kata untuk mendengarnya'
                                                : 'Tap an example word to hear it',
                                            style: TextStyle(
                                              color: _muted,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          );
                    return overview;
                  },
                ),
                const SizedBox(height: 12),
                _responsiveDialogActions(
                  context,
                  _DialogAction(
                    color: color,
                    label: language == _AppLanguage.indonesia
                        ? 'Dengar huruf'
                        : 'Hear letter',
                    icon: Icons.volume_up_rounded,
                    onPressed: () => onSpeak(lesson.letter),
                    onStop: onStop,
                    language: language,
                  ),
                  _DialogAction(
                    color: color,
                    label: language == _AppLanguage.indonesia
                        ? 'Dengar kata'
                        : 'Hear word',
                    icon: Icons.volume_up_rounded,
                    onPressed: () => onSpeak(word),
                    onStop: onStop,
                    language: language,
                  ),
                ),
                const SizedBox(height: 12),
                _LetterCategoryCard(
                  title: category.titleFor(language),
                  category: category,
                  letter: lesson.letter,
                  icon: category.icon,
                  color: category.color,
                  words: words,
                  language: language,
                  onSpeak: (text) => onSpeak(_localizedWord(text, language)),
                  onStop: onStop,
                ),
                const SizedBox(height: 8),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton(
                      onPressed: index > 0 ? () => onMove(index - 1) : null,
                      child: Text(
                        language == _AppLanguage.indonesia
                            ? 'Sebelumnya'
                            : 'Previous',
                      ),
                    ),
                    OutlinedButton(
                      onPressed: index < _letters.length - 1
                          ? () => onMove(index + 1)
                          : null,
                      child: Text(
                        language == _AppLanguage.indonesia
                            ? 'Berikutnya'
                            : 'Next',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _letterBadge(String letter, Color color, {required double size}) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: _panel,
        border: Border.all(color: color, width: 2),
        borderRadius: BorderRadius.circular(18),
      ),
      alignment: Alignment.center,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Text(
            '$letter${letter.toLowerCase()}',
            style: const TextStyle(
              color: _textPrimary,
              fontSize: 36,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ),
    );
  }
}

String _plantCreditForWord(_AppLanguage language) =>
    language == _AppLanguage.indonesia
    ? 'Ilustrasi ramah anak'
    : 'Child-friendly illustration';

class _PlantIllustration extends StatelessWidget {
  const _PlantIllustration({required this.word, required this.size});

  final String word;
  final double size;

  @override
  Widget build(BuildContext context) {
    final illustrationKey = _canonicalIllustrationName(word);
    return Semantics(
      label: word,
      image: true,
      child: SizedBox(
        width: size,
        height: size,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          switchInCurve: Curves.easeOutBack,
          switchOutCurve: Curves.easeIn,
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: ScaleTransition(scale: animation, child: child),
          ),
          child: RepaintBoundary(
            key: ValueKey(illustrationKey),
            child: CustomPaint(
              size: Size.square(size),
              painter: _PlantCharacterPainter(word),
            ),
          ),
        ),
      ),
    );
  }
}

class _PlantPhoto extends StatelessWidget {
  const _PlantPhoto({
    required this.letter,
    required this.index,
    required this.label,
    required this.illustrationWord,
    required this.size,
  });

  final String letter;
  final int index;
  final String label;
  final String illustrationWord;
  final double size;

  @override
  Widget build(BuildContext context) {
    final assetKey = '${letter.toLowerCase()}_$index';
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Container(
        key: ValueKey('plant-photo-$assetKey'),
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: const Color(0xFFFFFEFA),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.white, width: 3),
          boxShadow: const [
            BoxShadow(
              color: Color(0x1A4F6A45),
              blurRadius: 5,
              offset: Offset(0, 2),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Semantics(
          label: label,
          image: true,
          child: _PlantIllustration(word: illustrationWord, size: size),
        ),
      ),
    );
  }
}

class _VowelExampleImage extends StatelessWidget {
  const _VowelExampleImage({required this.word, required this.emoji});

  final String word;
  final String emoji;

  @override
  Widget build(BuildContext context) {
    if (_canonicalIllustrationName(word) == 'torch') {
      return _TorchIllustration(
        word: word,
        key: const ValueKey('vowel-example-illustration-torch'),
      );
    }
    return Text(emoji, style: const TextStyle(fontSize: 30));
  }
}

class _TorchIllustration extends StatelessWidget {
  const _TorchIllustration({super.key, required this.word});

  final String word;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: word,
      image: true,
      child: CustomPaint(
        size: const Size.square(36),
        painter: _TorchIllustrationPainter(),
      ),
    );
  }
}

class _TorchIllustrationPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 100);
    final flame = Path()
      ..moveTo(51, 4)
      ..cubicTo(54, 18, 77, 29, 68, 46)
      ..cubicTo(64, 56, 55, 60, 49, 56)
      ..cubicTo(34, 60, 23, 49, 28, 36)
      ..cubicTo(31, 26, 43, 18, 51, 4)
      ..close();
    canvas.drawPath(flame, Paint()..color = const Color(0xFFFF8A3D));
    final innerFlame = Path()
      ..moveTo(51, 27)
      ..cubicTo(54, 35, 63, 41, 58, 50)
      ..cubicTo(55, 56, 45, 54, 43, 48)
      ..cubicTo(40, 42, 48, 34, 51, 27)
      ..close();
    canvas.drawPath(innerFlame, Paint()..color = const Color(0xFFFFD66E));

    final handle = Path()
      ..moveTo(38, 48)
      ..lineTo(63, 48)
      ..lineTo(56, 94)
      ..lineTo(45, 94)
      ..close();
    canvas.drawPath(handle, Paint()..color = const Color(0xFF9B7048));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(36, 44, 30, 9),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFF704B32),
    );
    canvas.drawLine(
      const Offset(47, 57),
      const Offset(47, 86),
      Paint()
        ..color = const Color(0xFFD8A664)
        ..strokeWidth = 3,
    );
  }

  @override
  bool shouldRepaint(covariant _TorchIllustrationPainter oldDelegate) => false;
}

class _PlantCharacter extends StatelessWidget {
  const _PlantCharacter({super.key, required this.word, required this.size});

  final String word;
  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _PlantCharacterPainter(word),
    );
  }
}

class _PlantCharacterPainter extends CustomPainter {
  _PlantCharacterPainter(this.word);

  final String word;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 100;
    canvas.scale(scale);
    final normalized = word.toLowerCase();

    final paint = Paint()..style = PaintingStyle.fill;
    paint.color = const Color(0xFFFFF8E8);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(0, 0, 100, 100),
        const Radius.circular(18),
      ),
      paint,
    );

    if (normalized.contains('wijaya kusuma') ||
        normalized.contains('queen of the night')) {
      _drawFlower(canvas);
    } else if (normalized.contains('melati') ||
        normalized.contains('jasmine')) {
      _drawJasmine(canvas);
    } else if (normalized.contains('matahari') ||
        normalized.contains('sunflower')) {
      _drawSunflower(canvas);
    } else if (normalized.contains('kaktus') || normalized.contains('cactus')) {
      _drawCactus(canvas);
    } else if (normalized.contains('jagung') || normalized.contains('corn')) {
      _drawCorn(canvas);
    } else if (normalized.contains('padi') ||
        normalized == 'rice' ||
        normalized.contains('rice plant')) {
      _drawRice(canvas);
    } else if (normalized.contains('sugar palm') ||
        normalized.contains('enau')) {
      _drawPalm(canvas);
    } else if (normalized.contains('gandum') || normalized.contains('wheat')) {
      _drawWheat(canvas);
    } else if (normalized.contains('ilalang') ||
        normalized.contains('cogon grass')) {
      _drawGrass(canvas);
    } else if (normalized.contains('bambu') ||
        normalized.contains('bamboo') ||
        normalized.contains('tebu') ||
        normalized.contains('sugarcane') ||
        normalized.contains('oat') ||
        normalized.contains('cogon')) {
      _drawBamboo(canvas);
    } else if (normalized.contains('nanas') ||
        normalized.contains('pineapple') ||
        normalized.contains('melon') ||
        normalized.contains('semangka') ||
        normalized.contains('watermelon') ||
        normalized.contains('kelapa') ||
        normalized.contains('coconut') ||
        normalized.contains('pisang') ||
        normalized.contains('banana') ||
        normalized.contains('apel') ||
        normalized.contains('apple') ||
        normalized.contains('alpukat') ||
        normalized.contains('avocado') ||
        normalized.contains('mangga') ||
        normalized.contains('mango') ||
        normalized.contains('grape') ||
        normalized.contains('kiwi') ||
        normalized.contains('nectarine') ||
        normalized.contains('gelugur') ||
        normalized.contains('garcinia') ||
        normalized.contains('tamarind') ||
        normalized.contains('asam jawa') ||
        normalized.contains('jeruk') ||
        normalized.contains('orange') ||
        normalized.contains('jambu') ||
        normalized.contains('guava') ||
        normalized.contains('nangka') ||
        normalized.contains('jackfruit') ||
        normalized.contains('pepaya') ||
        normalized.contains('papaya') ||
        normalized.contains('srikaya') ||
        normalized.contains('sugar apple') ||
        normalized.contains('rambutan') ||
        normalized.contains('rimbang') ||
        normalized.contains('turkey berry') ||
        normalized.contains('durian') ||
        normalized.contains('quince') ||
        normalized.contains('zaitun') ||
        normalized.contains('olive') ||
        normalized.contains('pear') ||
        normalized.contains('pir') ||
        normalized.contains('lemon') ||
        normalized.contains('lime') ||
        normalized.contains('limau') ||
        normalized.contains('persik') ||
        normalized.contains('peach') ||
        normalized.contains('plum') ||
        normalized.contains('cherry') ||
        normalized.contains('ceri') ||
        normalized.contains('strawberry') ||
        normalized.contains('stroberi') ||
        normalized.contains('raspberry') ||
        normalized.contains('rasberi') ||
        normalized.contains('frambos') ||
        normalized.contains('blueberry') ||
        normalized.contains('bluberi') ||
        normalized.contains('pomegranate') ||
        normalized.contains('delima') ||
        normalized.contains('fig') ||
        normalized.contains('buah ara') ||
        normalized.contains('tin')) {
      _drawFruit(canvas, normalized);
    } else if (normalized.contains('melati') ||
        normalized.contains('anggrek') ||
        normalized.contains('edelweis') ||
        normalized.contains('lavender') ||
        normalized.contains('hibiscus') ||
        normalized.contains('flame tree') ||
        normalized.contains('rose') ||
        normalized.contains('edelweiss') ||
        normalized.contains('mawar') ||
        normalized.contains('rosa') ||
        normalized.contains('waru') ||
        normalized.contains('ylang') ||
        normalized.contains('wijaya') ||
        normalized.contains('dandelion') ||
        normalized.contains('edelweis') ||
        normalized.contains('flamboyan') ||
        normalized.contains('cengkeh') ||
        normalized.contains('vinca') ||
        normalized.contains('periwinkle') ||
        normalized.contains('yarrow') ||
        normalized.contains('zinnia') ||
        normalized.contains('melastoma') ||
        normalized.contains('hops') ||
        normalized.contains('opium') ||
        normalized.contains('vanilla') ||
        normalized.contains('vanili') ||
        normalized.contains('urang-aring') ||
        normalized.contains('false daisy') ||
        normalized.contains('bunga') ||
        normalized.contains('orchid')) {
      _drawFlower(canvas);
    } else if (normalized.contains('cacao tree') ||
        normalized.contains('cokelat') ||
        normalized.contains('banyan') ||
        normalized.contains('ficus') ||
        normalized.contains('ebony') ||
        normalized.contains('eboni') ||
        normalized.contains('agarwood') ||
        normalized.contains('gaharu') ||
        normalized.contains('ironwood') ||
        normalized.contains('ulin') ||
        normalized.contains('gnetum') ||
        normalized.contains('melinjo') ||
        normalized.contains('olive tree')) {
      _drawLeafyTree(canvas);
    } else if (normalized.contains('wortel') ||
        normalized.contains('carrot') ||
        normalized.contains('lobak') ||
        normalized.contains('radish') ||
        normalized.contains('bayam') ||
        normalized.contains('spinach') ||
        normalized.contains('sawi') ||
        normalized.contains('mustard greens') ||
        normalized.contains('selada') ||
        normalized.contains('lettuce') ||
        normalized.contains('kangkung') ||
        normalized.contains('daun') ||
        normalized.contains('spring onion') ||
        normalized.contains('lumut') ||
        normalized.contains('moss') ||
        normalized.contains('kentang') ||
        normalized.contains('potato') ||
        normalized.contains('nilam') ||
        normalized.contains('patchouli') ||
        normalized.contains('ubi') ||
        normalized.contains('ube') ||
        normalized.contains('sweet potato') ||
        normalized.contains('yacon') ||
        normalized.contains('vicia') ||
        normalized.contains('vetch') ||
        normalized.contains('oncom') ||
        normalized.contains('soybean ferment') ||
        normalized.contains('iles-iles') ||
        normalized.contains('konjac') ||
        normalized.contains('cabai') ||
        normalized.contains('chili pepper') ||
        normalized.contains('tomat') ||
        normalized.contains('tomato') ||
        normalized.contains('terong') ||
        normalized.contains('eggplant') ||
        normalized.contains('jagung')) {
      _drawVegetable(canvas, normalized);
    } else if (normalized.contains('xanthium') ||
        normalized.contains('cocklebur')) {
      _drawBurr(canvas);
    } else if (normalized.contains('haworthia') ||
        normalized.contains('aloe')) {
      _drawCactus(canvas);
    } else {
      _drawLeafyPlant(canvas);
    }
  }

  void _drawFace(Canvas canvas, Offset center, {Color? face}) {
    final facePaint = Paint()..color = face ?? const Color(0xFFFFF1C7);
    canvas.drawCircle(center, 4.2, facePaint);
    canvas.drawCircle(Offset(center.dx - 11, center.dy - 2), 4.2, facePaint);

    final blush = Paint()..color = const Color(0x88FF7A88);
    canvas.drawCircle(Offset(center.dx - 18, center.dy + 2), 2.2, blush);
    canvas.drawCircle(Offset(center.dx - 1, center.dy + 2), 2.2, blush);

    final eye = Paint()..color = const Color(0xFF26364F);
    canvas.drawCircle(Offset(center.dx - 13, center.dy - 3), 1.7, eye);
    canvas.drawCircle(Offset(center.dx - 5, center.dy - 3), 1.7, eye);

    final smile = Paint()
      ..color = const Color(0xFF26364F)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(center.dx - 9, center.dy + 2),
        width: 8,
        height: 6,
      ),
      0.15,
      2.8,
      false,
      smile,
    );
  }

  void _drawSunflower(Canvas canvas) {
    final petal = Paint()..color = const Color(0xFFFFC857);
    for (var i = 0; i < 12; i++) {
      final angle = i * 3.14159265 / 6;
      canvas.save();
      canvas.translate(50, 43);
      canvas.rotate(angle);
      canvas.drawOval(const Rect.fromLTWH(-5, -27, 10, 17), petal);
      canvas.restore();
    }
    final center = Paint()..color = const Color(0xFFB66A35);
    canvas.drawCircle(const Offset(50, 43), 16, center);
    canvas.drawCircle(
      const Offset(50, 43),
      13,
      Paint()..color = const Color(0xFF5B3A29),
    );
    _drawFace(canvas, const Offset(59, 45));

    final stem = Paint()
      ..color = const Color(0xFF4CCB91)
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(50, 58), const Offset(50, 87), stem);
    canvas.drawOval(
      const Rect.fromLTWH(51, 68, 20, 10),
      Paint()..color = const Color(0xFF69B86B),
    );
  }

  void _drawCactus(Canvas canvas) {
    final green = Paint()..color = const Color(0xFF69B86B);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(38, 27, 26, 58),
        const Radius.circular(13),
      ),
      green,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(22, 43, 17, 27),
        const Radius.circular(9),
      ),
      green,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(63, 50, 17, 24),
        const Radius.circular(9),
      ),
      green,
    );
    final pot = Paint()..color = const Color(0xFFFFA45B);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(31, 78, 40, 16),
        const Radius.circular(5),
      ),
      pot,
    );
    _drawFace(canvas, const Offset(59, 51));

    final flower = Paint()..color = const Color(0xFFFF7A88);
    canvas.drawCircle(const Offset(51, 24), 8, flower);
  }

  void _drawFruit(Canvas canvas, String normalized) {
    final canonical = _canonicalIllustrationName(normalized);
    final fruitColor = switch (canonical) {
      'apple' => const Color(0xFFE84B57),
      'pear' => const Color(0xFF9BBE55),
      'lemon' => const Color(0xFFFFD84D),
      'lime' => const Color(0xFF78B84A),
      'peach' => const Color(0xFFFFA45B),
      'plum' => const Color(0xFF7752A8),
      'cherry' => const Color(0xFFD83951),
      'strawberry' => const Color(0xFFE84B57),
      'raspberry' => const Color(0xFFD94A68),
      'blueberry' => const Color(0xFF6477B7),
      'pomegranate' => const Color(0xFFC83D4D),
      'fig' => const Color(0xFF86579A),
      'melon' => const Color(0xFF8FBF65),
      'orange' => const Color(0xFFFFA45B),
      'avocado' => const Color(0xFF3D7736),
      'banana' => const Color(0xFFFFE36E),
      'coconut' => const Color(0xFF9B7048),
      'durian' => const Color(0xFFFFC857),
      'grape' => const Color(0xFFA67CF5),
      'kiwi' => const Color(0xFF84A95A),
      'mango' => const Color(0xFFFFA45B),
      'nectarine' => const Color(0xFFFFA45B),
      'olive' => const Color(0xFF82A84E),
      'pineapple' => const Color(0xFFFFC857),
      'quince' => const Color(0xFFFFE36E),
      'papaya' => const Color(0xFFFFA45B),
      'jackfruit' => const Color(0xFF7FB069),
      _ => const Color(0xFFFF7A88),
    };

    final fruit = Paint()..color = fruitColor;
    if (canonical == 'avocado') {
      final shape = Path()
        ..moveTo(50, 88)
        ..cubicTo(35, 83, 22, 65, 23, 47)
        ..cubicTo(24, 28, 38, 19, 50, 22)
        ..cubicTo(65, 18, 78, 32, 77, 50)
        ..cubicTo(76, 67, 64, 83, 50, 88)
        ..close();
      canvas.drawPath(shape, fruit);
      canvas.drawPath(
        Path()
          ..moveTo(50, 80)
          ..cubicTo(39, 75, 30, 61, 31, 47)
          ..cubicTo(32, 34, 41, 28, 50, 30)
          ..cubicTo(61, 27, 69, 37, 68, 50)
          ..cubicTo(67, 63, 59, 75, 50, 80)
          ..close(),
        Paint()..color = const Color(0xFFB7D779),
      );
      canvas.drawCircle(
        const Offset(50, 55),
        13,
        Paint()..color = const Color(0xFF8A552D),
      );
      canvas.drawCircle(
        const Offset(46, 51),
        3,
        Paint()..color = const Color(0xFFD8A664),
      );
    } else if (canonical == 'apple') {
      final apple = Path()
        ..moveTo(50, 88)
        ..cubicTo(39, 82, 22, 65, 24, 47)
        ..cubicTo(26, 31, 39, 28, 50, 37)
        ..cubicTo(61, 28, 74, 31, 76, 47)
        ..cubicTo(78, 65, 61, 82, 50, 88)
        ..close();
      canvas.drawPath(apple, fruit);
      canvas.drawLine(
        const Offset(50, 37),
        const Offset(52, 23),
        Paint()
          ..color = const Color(0xFF8A552D)
          ..strokeWidth = 4
          ..strokeCap = StrokeCap.round,
      );
    } else if (canonical == 'lemon' || canonical == 'lime') {
      final citrus = Path()
        ..moveTo(18, 56)
        ..cubicTo(29, 34, 70, 34, 82, 56)
        ..cubicTo(70, 78, 30, 78, 18, 56)
        ..close();
      canvas.drawPath(citrus, fruit);
      canvas.drawCircle(const Offset(20, 56), 4, fruit);
      canvas.drawCircle(const Offset(80, 56), 4, fruit);
    } else if (canonical == 'peach') {
      canvas.drawOval(const Rect.fromLTWH(23, 29, 54, 58), fruit);
      canvas.drawArc(
        const Rect.fromLTWH(38, 35, 29, 45),
        0.9,
        2.2,
        false,
        Paint()
          ..color = const Color(0xFFFFD1A8)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    } else if (canonical == 'pineapple') {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(29, 36, 42, 48),
          const Radius.circular(15),
        ),
        fruit,
      );
      for (var i = 0; i < 5; i++) {
        canvas.drawLine(
          Offset(31 + i * 9.5, 42),
          Offset(31 + i * 9.5, 77),
          Paint()
            ..color = const Color(0xFFB66A35)
            ..strokeWidth = 2,
        );
      }
    } else if (canonical == 'banana') {
      canvas.drawArc(
        const Rect.fromLTWH(20, 24, 64, 58),
        0.15,
        2.8,
        false,
        Paint()
          ..color = fruitColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 18
          ..strokeCap = StrokeCap.round,
      );
    } else if (canonical == 'grape') {
      for (var row = 0; row < 4; row++) {
        for (var col = 0; col < 3 - (row % 2); col++) {
          canvas.drawCircle(
            Offset(39 + col * 18.0 + (row % 2) * 9, 35 + row * 14.0),
            8,
            fruit,
          );
        }
      }
    } else if (canonical == 'pear') {
      final shape = Path()
        ..moveTo(43, 31)
        ..cubicTo(44, 21, 43, 16, 50, 15)
        ..cubicTo(57, 16, 56, 22, 57, 31)
        ..cubicTo(65, 38, 78, 51, 76, 65)
        ..cubicTo(74, 81, 63, 88, 50, 88)
        ..cubicTo(37, 88, 26, 81, 24, 65)
        ..cubicTo(22, 51, 35, 38, 43, 31)
        ..close();
      canvas.drawPath(shape, fruit);
    } else if (canonical == 'strawberry') {
      final shape = Path()
        ..moveTo(25, 34)
        ..cubicTo(28, 22, 44, 22, 50, 32)
        ..cubicTo(58, 21, 74, 24, 76, 36)
        ..cubicTo(78, 54, 60, 75, 50, 88)
        ..cubicTo(40, 76, 22, 53, 25, 34)
        ..close();
      canvas.drawPath(shape, fruit);
    } else if (canonical == 'cherry') {
      final stem = Paint()
        ..color = const Color(0xFF4F9B5A)
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(const Offset(49, 47), const Offset(41, 22), stem);
      canvas.drawLine(const Offset(51, 47), const Offset(62, 23), stem);
      canvas.drawCircle(const Offset(38, 63), 19, fruit);
      canvas.drawCircle(const Offset(64, 63), 19, fruit);
    } else if (canonical == 'raspberry' || canonical == 'blueberry') {
      final berryRadius = canonical == 'blueberry' ? 23.0 : 11.0;
      if (canonical == 'blueberry') {
        canvas.drawCircle(const Offset(50, 57), berryRadius, fruit);
      } else {
        for (var row = 0; row < 3; row++) {
          for (var col = 0; col < 3; col++) {
            canvas.drawCircle(
              Offset(34 + col * 16.0 + (row % 2) * 8, 43 + row * 15.0),
              berryRadius,
              fruit,
            );
          }
        }
      }
    } else if (canonical == 'watermelon' || canonical == 'melon') {
      canvas.drawOval(const Rect.fromLTWH(18, 29, 64, 52), fruit);
      final stripe = Paint()
        ..color = canonical == 'melon'
            ? const Color(0xFFB6D98A)
            : const Color(0xFF4CCB91)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4;
      for (var x = 30; x <= 70; x += 20) {
        canvas.drawArc(
          Rect.fromLTWH(x - 18, 34, 36, 52),
          -1.2,
          2.4,
          false,
          stripe,
        );
      }
    } else if (canonical == 'pomegranate') {
      canvas.drawOval(const Rect.fromLTWH(25, 28, 50, 60), fruit);
      canvas.drawPath(
        Path()
          ..moveTo(42, 30)
          ..lineTo(45, 17)
          ..lineTo(50, 23)
          ..lineTo(56, 16)
          ..lineTo(59, 30)
          ..close(),
        fruit,
      );
    } else {
      canvas.drawOval(const Rect.fromLTWH(22, 28, 56, 58), fruit);
    }

    if (canonical != 'avocado') {
      final leaf = Paint()..color = const Color(0xFF4CCB91);
      canvas.drawOval(const Rect.fromLTWH(48, 13, 22, 12), leaf);
      canvas.drawOval(const Rect.fromLTWH(33, 15, 19, 10), leaf);
      _drawFace(canvas, const Offset(59, 57));
    }
  }

  void _drawJasmine(Canvas canvas) {
    final stem = Paint()
      ..color = const Color(0xFF4F9B5A)
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(50, 54), const Offset(50, 89), stem);

    final leaf = Paint()..color = const Color(0xFF69B86B);
    canvas.save();
    canvas.translate(50, 70);
    canvas.rotate(-0.4);
    canvas.drawOval(const Rect.fromLTWH(-26, -8, 29, 15), leaf);
    canvas.restore();
    canvas.save();
    canvas.translate(50, 79);
    canvas.rotate(0.35);
    canvas.drawOval(const Rect.fromLTWH(0, -7, 25, 14), leaf);
    canvas.restore();

    final petal = Paint()..color = Colors.white;
    final petalEdge = Paint()
      ..color = const Color(0xFFDCE8D5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    for (var i = 0; i < 6; i++) {
      final angle = i * 3.14159265 / 3;
      canvas.save();
      canvas.translate(50, 39);
      canvas.rotate(angle);
      const petalRect = Rect.fromLTWH(-7, -27, 14, 23);
      canvas.drawOval(petalRect, petal);
      canvas.drawOval(petalRect, petalEdge);
      canvas.restore();
    }

    canvas.drawCircle(
      const Offset(50, 39),
      11,
      Paint()..color = const Color(0xFFFFD66E),
    );
    _drawFace(canvas, const Offset(59, 41), face: Colors.white);
  }

  void _drawFlower(Canvas canvas) {
    final canonical = _canonicalIllustrationName(word);
    final petalColor = switch (canonical) {
      'rose' => const Color(0xFFE84B57),
      'lavender' => const Color(0xFFB79AF5),
      'edelweiss' => const Color(0xFFFFFFFF),
      'hibiscus' => const Color(0xFFFF7A88),
      'flame tree' => const Color(0xFFE84B57),
      'orchid' => const Color(0xFFB79AF5),
      'clove' => const Color(0xFFFFF1C7),
      'melastoma' => const Color(0xFFB79AF5),
      'opium poppy' => const Color(0xFFE84B57),
      'false daisy' => Colors.white,
      'periwinkle' => const Color(0xFFA67CF5),
      'queen of the night cactus' => Colors.white,
      'dandelion' => const Color(0xFFFFC857),
      'zinnia' => const Color(0xFFFF7A88),
      'yarrow' => const Color(0xFFFFD66E),
      'vanilla' => Colors.white,
      _ => const Color(0xFFFFD66E),
    };
    final petal = Paint()..color = petalColor;
    for (var i = 0; i < 6; i++) {
      final angle = i * 3.14159265 / 3;
      canvas.save();
      canvas.translate(50, 43);
      canvas.rotate(angle);
      canvas.drawOval(const Rect.fromLTWH(-7, -28, 14, 20), petal);
      canvas.restore();
    }
    canvas.drawCircle(
      const Offset(50, 43),
      14,
      Paint()..color = const Color(0xFFFFF1C7),
    );
    _drawFace(canvas, const Offset(59, 45));
    canvas.drawLine(
      const Offset(50, 57),
      const Offset(50, 89),
      Paint()
        ..color = const Color(0xFF4CCB91)
        ..strokeWidth = 7
        ..strokeCap = StrokeCap.round,
    );
  }

  void _drawVegetable(Canvas canvas, String normalized) {
    final canonical = _canonicalIllustrationName(normalized);
    final green = Paint()
      ..color = canonical == 'carrot'
          ? const Color(0xFFFFA45B)
          : canonical == 'sweet potato'
          ? const Color(0xFFD97736)
          : canonical == 'ube'
          ? const Color(0xFF9A65C7)
          : canonical == 'potato'
          ? const Color(0xFFB8895B)
          : canonical == 'radish'
          ? const Color(0xFFF2E5D5)
          : canonical == 'yacon'
          ? const Color(0xFFC79555)
          : canonical == 'chili pepper'
          ? const Color(0xFFE85D75)
          : canonical == 'tomato'
          ? const Color(0xFFFF7A88)
          : canonical == 'eggplant'
          ? const Color(0xFFA67CF5)
          : normalized.contains('cabai')
          ? const Color(0xFFE85D75)
          : const Color(0xFF69B86B);

    if (canonical == 'carrot') {
      canvas.drawPath(
        Path()
          ..moveTo(29, 37)
          ..quadraticBezierTo(49, 26, 71, 37)
          ..lineTo(51, 91)
          ..quadraticBezierTo(47, 94, 44, 88)
          ..close(),
        green,
      );
      final ridge = Paint()
        ..color = const Color(0xFFD97736)
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(const Offset(38, 48), const Offset(58, 51), ridge);
      canvas.drawLine(const Offset(34, 59), const Offset(54, 62), ridge);
      canvas.drawLine(const Offset(31, 70), const Offset(50, 73), ridge);
    } else if (canonical == 'chili pepper') {
      canvas.drawArc(
        Rect.fromLTWH(25, 28, 50, 50),
        0.4,
        2.5,
        false,
        Paint()
          ..color = green.color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 28
          ..strokeCap = StrokeCap.round,
      );
    } else {
      canvas.drawOval(const Rect.fromLTWH(24, 32, 52, 54), green);
    }
    canvas.drawOval(
      const Rect.fromLTWH(40, 18, 24, 13),
      Paint()..color = const Color(0xFF4CCB91),
    );
    _drawFace(canvas, const Offset(59, 58));
  }

  void _drawBamboo(Canvas canvas) {
    final stem = Paint()..color = const Color(0xFF69B86B);
    for (final x in [34.0, 50.0, 66.0]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x - 7, 29, 14, 57),
          const Radius.circular(7),
        ),
        stem,
      );
    }
    canvas.drawOval(
      const Rect.fromLTWH(24, 18, 24, 12),
      Paint()..color = const Color(0xFF4CCB91),
    );
    canvas.drawOval(
      const Rect.fromLTWH(54, 18, 24, 12),
      Paint()..color = const Color(0xFF4CCB91),
    );
    _drawFace(canvas, const Offset(59, 60));
  }

  void _drawRice(Canvas canvas) {
    final stem = Paint()
      ..color = const Color(0xFF69B86B)
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    for (final x in [36.0, 50.0, 64.0]) {
      canvas.drawLine(Offset(x, 87), Offset(x - 3, 29), stem);
      canvas.drawLine(
        Offset(x - 3, 62),
        Offset(x - 20, 50),
        Paint()
          ..color = const Color(0xFF4CCB91)
          ..strokeWidth = 4
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawLine(
        Offset(x - 1, 72),
        Offset(x + 16, 59),
        Paint()
          ..color = const Color(0xFF4CCB91)
          ..strokeWidth = 4
          ..strokeCap = StrokeCap.round,
      );
      for (var grain = 0; grain < 4; grain++) {
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(x - 2 + grain * 4.0, 25 + grain * 5.0),
            width: 7,
            height: 11,
          ),
          Paint()..color = const Color(0xFFFFD66E),
        );
      }
    }
  }

  void _drawWheat(Canvas canvas) {
    final stem = Paint()
      ..color = const Color(0xFF69B86B)
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    for (final x in [36.0, 50.0, 64.0]) {
      canvas.drawLine(Offset(x, 87), Offset(x, 31), stem);
      for (var grain = 0; grain < 5; grain++) {
        final y = 31.0 + grain * 8.0;
        canvas.drawOval(
          Rect.fromCenter(center: Offset(x - 6.0, y), width: 7, height: 12),
          Paint()..color = const Color(0xFFFFC857),
        );
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(x + 6.0, y + 3.0),
            width: 7,
            height: 12,
          ),
          Paint()..color = const Color(0xFFFFD66E),
        );
      }
    }
    _drawFace(canvas, const Offset(59, 80));
  }

  void _drawGrass(Canvas canvas) {
    final grass = Paint()
      ..color = const Color(0xFF69B86B)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round;
    for (var blade = 0; blade < 7; blade++) {
      final x = 20.0 + blade * 10.0;
      canvas.drawLine(
        Offset(x, 88),
        Offset(x + (blade - 3) * 4.0, 25.0 + (blade % 3) * 8.0),
        grass,
      );
    }
    _drawFace(canvas, const Offset(59, 71));
  }

  void _drawCorn(Canvas canvas) {
    final husk = Paint()..color = const Color(0xFF4CCB91);
    canvas.drawOval(const Rect.fromLTWH(29, 34, 24, 54), husk);
    canvas.drawOval(const Rect.fromLTWH(47, 34, 24, 54), husk);
    final cob = Paint()..color = const Color(0xFFFFC857);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(37, 25, 27, 62),
        const Radius.circular(14),
      ),
      cob,
    );
    for (var row = 0; row < 4; row++) {
      for (var column = 0; column < 2; column++) {
        canvas.drawCircle(
          Offset(46 + column * 9.0, 40 + row * 9.0),
          2.2,
          Paint()..color = const Color(0xFFE9A92E),
        );
      }
    }
    _drawFace(canvas, const Offset(59, 60));
  }

  void _drawBurr(Canvas canvas) {
    final burr = Paint()..color = const Color(0xFF69B86B);
    for (var index = 0; index < 12; index++) {
      final angle = index * 3.14159265 / 6;
      canvas.save();
      canvas.translate(50, 54);
      canvas.rotate(angle);
      canvas.drawPath(
        Path()
          ..moveTo(-5, -20)
          ..lineTo(0, -34)
          ..lineTo(5, -20)
          ..close(),
        burr,
      );
      canvas.restore();
    }
    canvas.drawCircle(const Offset(50, 54), 23, burr);
    _drawFace(canvas, const Offset(59, 56));
  }

  void _drawLeafyTree(Canvas canvas) {
    final trunk = Paint()..color = const Color(0xFFB8895B);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(44, 58, 12, 29),
        const Radius.circular(6),
      ),
      trunk,
    );
    final leaves = Paint()..color = const Color(0xFF69B86B);
    canvas.drawCircle(const Offset(50, 43), 29, leaves);
    canvas.drawCircle(
      const Offset(31, 50),
      17,
      Paint()..color = const Color(0xFF82C55A),
    );
    canvas.drawCircle(
      const Offset(69, 50),
      17,
      Paint()..color = const Color(0xFF82C55A),
    );
    _drawFace(canvas, const Offset(59, 45));
  }

  void _drawPalm(Canvas canvas) {
    final trunk = Paint()..color = const Color(0xFFB8895B);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(44, 43, 12, 49),
        const Radius.circular(6),
      ),
      trunk,
    );
    final frond = Paint()
      ..color = const Color(0xFF4F9B5A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    for (var index = 0; index < 7; index++) {
      final angle = -2.7 + index * 0.45;
      final end = Offset(50.0 + 34.0 * cos(angle), 43.0 + 27.0 * sin(angle));
      canvas.drawLine(const Offset(50, 45), end, frond);
      canvas.drawLine(
        end,
        Offset(
          end.dx + 7.0 * cos(angle + 0.45),
          end.dy + 7.0 * sin(angle + 0.45),
        ),
        Paint()
          ..color = const Color(0xFF69B86B)
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round,
      );
    }
    _drawFace(canvas, const Offset(59, 69));
  }

  void _drawLeafyPlant(Canvas canvas) {
    final stem = Paint()
      ..color = const Color(0xFF4F9B5A)
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(50, 88), const Offset(50, 34), stem);
    final leaf = Paint()..color = const Color(0xFF69B86B);
    for (var index = 0; index < 3; index++) {
      final y = 70.0 - index * 17.0;
      canvas.save();
      canvas.translate(50, y);
      canvas.rotate(-0.42);
      canvas.drawOval(const Rect.fromLTWH(-30, -10, 31, 18), leaf);
      canvas.restore();
      canvas.save();
      canvas.translate(50, y - 7);
      canvas.rotate(0.42);
      canvas.drawOval(const Rect.fromLTWH(0, -9, 29, 17), leaf);
      canvas.restore();
    }
    _drawFace(canvas, const Offset(59, 40));
  }

  @override
  bool shouldRepaint(covariant _PlantCharacterPainter oldDelegate) =>
      oldDelegate.word != word;
}

class _CatCharacter extends StatelessWidget {
  const _CatCharacter({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Kucing oranye duduk dengan kalung merah dan lonceng emas',
      image: true,
      child: CustomPaint(
        key: const ValueKey('illustration-cat'),
        size: Size.square(size),
        painter: _CatCharacterPainter(),
      ),
    );
  }
}

class _CatCharacterPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 100);
    final orange = Paint()..color = const Color(0xFFF28B38);
    final whiteOutline = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;

    final tail = Path()
      ..moveTo(69, 72)
      ..cubicTo(88, 78, 91, 48, 77, 47);
    canvas.drawPath(
      tail,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 14
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawPath(
      tail,
      Paint()
        ..color = orange.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 9
        ..strokeCap = StrokeCap.round,
    );

    const body = Rect.fromLTWH(29, 48, 43, 43);
    canvas.drawOval(body, whiteOutline);
    canvas.drawOval(body, orange);
    canvas.drawOval(
      const Rect.fromLTWH(35, 78, 14, 11),
      Paint()..color = const Color(0xFFFFB267),
    );
    canvas.drawOval(
      const Rect.fromLTWH(53, 78, 14, 11),
      Paint()..color = const Color(0xFFFFB267),
    );

    final head = Path()
      ..moveTo(28, 34)
      ..lineTo(23, 12)
      ..lineTo(41, 23)
      ..quadraticBezierTo(50, 19, 59, 23)
      ..lineTo(77, 12)
      ..lineTo(71, 36)
      ..quadraticBezierTo(80, 57, 50, 60)
      ..quadraticBezierTo(20, 57, 28, 34)
      ..close();
    canvas.drawPath(head, whiteOutline);
    canvas.drawPath(head, orange);

    final innerEar = Paint()..color = const Color(0xFFFFB1A1);
    canvas.drawPath(
      Path()
        ..moveTo(29, 20)
        ..lineTo(39, 26)
        ..lineTo(32, 31)
        ..close(),
      innerEar,
    );
    canvas.drawPath(
      Path()
        ..moveTo(70, 20)
        ..lineTo(60, 26)
        ..lineTo(67, 31)
        ..close(),
      innerEar,
    );

    final eye = Paint()..color = const Color(0xFF51382D);
    canvas.drawCircle(const Offset(42, 39), 2.4, eye);
    canvas.drawCircle(const Offset(58, 39), 2.4, eye);
    final blush = Paint()..color = const Color(0x99FF6F79);
    canvas.drawCircle(const Offset(36, 46), 4, blush);
    canvas.drawCircle(const Offset(64, 46), 4, blush);
    canvas.drawCircle(
      const Offset(50, 46),
      2.5,
      Paint()..color = const Color(0xFFCE6670),
    );

    final smile = Paint()
      ..color = const Color(0xFF51382D)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(const Rect.fromLTWH(45, 45, 10, 9), 0.2, 2.7, false, smile);
    canvas.drawLine(const Offset(29, 42), const Offset(39, 44), smile);
    canvas.drawLine(const Offset(61, 44), const Offset(71, 42), smile);

    final collar = Paint()
      ..color = const Color(0xFFE84B57)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      const Rect.fromLTWH(32, 46, 36, 24),
      0.2,
      2.75,
      false,
      collar,
    );
    canvas.drawCircle(
      const Offset(50, 66),
      5,
      Paint()..color = const Color(0xFFFFC857),
    );
    canvas.drawCircle(
      const Offset(50, 66),
      2,
      Paint()..color = const Color(0xFFFFE7A8),
    );
  }

  @override
  bool shouldRepaint(covariant _CatCharacterPainter oldDelegate) => false;
}

enum _ObjectIllustration { zipper, table, oven, xylophone, tray }

_ObjectIllustration? _objectIllustrationForWord(String word) {
  final normalized = word.trim().toLowerCase();
  if (normalized.startsWith('zipper') || normalized == 'resleting') {
    return _ObjectIllustration.zipper;
  }
  if (normalized == 'table' || normalized == 'meja') {
    return _ObjectIllustration.table;
  }
  if (normalized == 'oven') return _ObjectIllustration.oven;
  if (normalized.startsWith('xylophone') || normalized == 'xilofon') {
    return _ObjectIllustration.xylophone;
  }
  if (normalized == 'tray' || normalized == 'nampan') {
    return _ObjectIllustration.tray;
  }
  return null;
}

class _ObjectIllustrationPainter extends CustomPainter {
  const _ObjectIllustrationPainter(this.illustration);

  final _ObjectIllustration illustration;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100, size.height / 100);
    switch (illustration) {
      case _ObjectIllustration.zipper:
        _paintZipper(canvas);
      case _ObjectIllustration.table:
        _paintTable(canvas);
      case _ObjectIllustration.oven:
        _paintOven(canvas);
      case _ObjectIllustration.xylophone:
        _paintXylophone(canvas);
      case _ObjectIllustration.tray:
        _paintTray(canvas);
    }
    canvas.restore();
  }

  void _paintZipper(Canvas canvas) {
    for (final (left, color) in [(true, _palette[0]), (false, _palette[2])]) {
      final x = left ? 20.0 : 58.0;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, 15, 22, 70),
          const Radius.circular(7),
        ),
        Paint()..color = color,
      );
    }
    final teeth = Paint()..color = _panel;
    for (var y = 20.0; y < 82; y += 9) {
      canvas.drawRect(Rect.fromLTWH(43, y, 6, 5), teeth);
      canvas.drawRect(Rect.fromLTWH(51, y + 4, 6, 5), teeth);
    }
    final slider = Paint()..color = _textPrimary;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(43, 43, 14, 17),
        const Radius.circular(4),
      ),
      slider,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(47, 57, 6, 17),
        const Radius.circular(3),
      ),
      Paint()..color = _palette[1],
    );
  }

  void _paintTable(Canvas canvas) {
    final wood = Paint()..color = _palette[1];
    final legs = Paint()..color = _textPrimary;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(12, 24, 76, 17),
        const Radius.circular(5),
      ),
      wood,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(23, 41, 54, 8),
        const Radius.circular(3),
      ),
      Paint()..color = _palette[0],
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(23, 48, 9, 41),
        const Radius.circular(3),
      ),
      legs,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(68, 48, 9, 41),
        const Radius.circular(3),
      ),
      legs,
    );
  }

  void _paintOven(Canvas canvas) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(18, 12, 64, 77),
        const Radius.circular(10),
      ),
      Paint()..color = _palette[0],
    );
    for (final x in [32.0, 50.0, 68.0]) {
      canvas.drawCircle(Offset(x, 25), 5, Paint()..color = _panel);
      canvas.drawCircle(Offset(x, 25), 2, Paint()..color = _textPrimary);
    }
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(26, 37, 48, 41),
        const Radius.circular(6),
      ),
      Paint()..color = _textPrimary,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(32, 43, 36, 27),
        const Radius.circular(4),
      ),
      Paint()..color = _line,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(40, 73, 20, 3),
        const Radius.circular(2),
      ),
      Paint()..color = _panel,
    );
  }

  void _paintXylophone(Canvas canvas) {
    for (var index = 0; index < _palette.length; index++) {
      final x = 14.0 + index * 15;
      final height = 37.0 + index % 2 * 7;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, 50 - height / 2, 12, height),
          const Radius.circular(4),
        ),
        Paint()..color = _palette[index],
      );
    }
    final mallet = Paint()
      ..color = _textPrimary
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(27, 24), const Offset(45, 43), mallet);
    canvas.drawLine(const Offset(69, 20), const Offset(56, 38), mallet);
    canvas.drawCircle(const Offset(25, 22), 5, Paint()..color = _palette[1]);
    canvas.drawCircle(const Offset(71, 18), 5, Paint()..color = _palette[1]);
  }

  void _paintTray(Canvas canvas) {
    final rim = Paint()..color = _palette[1];
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(8, 29, 84, 49),
        const Radius.circular(12),
      ),
      rim,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(17, 37, 66, 33),
        const Radius.circular(7),
      ),
      Paint()..color = _panel,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(2, 43, 8, 20),
        const Radius.circular(4),
      ),
      rim,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(90, 43, 8, 20),
        const Radius.circular(4),
      ),
      rim,
    );
    canvas.drawCircle(const Offset(50, 54), 9, Paint()..color = _line);
  }

  @override
  bool shouldRepaint(covariant _ObjectIllustrationPainter oldDelegate) =>
      illustration != oldDelegate.illustration;
}

class _GameQuestionIllustration extends StatelessWidget {
  const _GameQuestionIllustration({
    required this.word,
    required this.emoji,
    required this.size,
  });

  final String word;
  final String emoji;
  final double size;

  @override
  Widget build(BuildContext context) {
    final normalized = word.trim().toLowerCase();
    final objectIllustration = _objectIllustrationForWord(word);
    if (objectIllustration != null) {
      return CustomPaint(
        key: const ValueKey('game-question-visual'),
        size: Size.square(size),
        painter: _ObjectIllustrationPainter(objectIllustration),
      );
    }
    if (_categoryForWord(normalized) == _Category.plants) {
      if (_canonicalIllustrationName(word) == 'jasmine' || emoji.isEmpty) {
        return _PlantCharacter(
          word: word,
          size: size,
          key: ValueKey('illustration-${_canonicalIllustrationName(word)}'),
        );
      }
      if (emoji.isNotEmpty) {
        return Text(
          emoji,
          key: const ValueKey('game-question-visual'),
          style: const TextStyle(fontSize: 64),
        );
      }
    }
    if (normalized == 'kucing' || normalized == 'cat') {
      return _CatCharacter(size: size);
    }
    if (normalized == 'melati' || normalized == 'jasmine') {
      return _PlantCharacter(
        word: 'Melati',
        size: size,
        key: const ValueKey('illustration-jasmine'),
      );
    }
    return Text(
      emoji,
      key: const ValueKey('game-question-visual'),
      style: const TextStyle(fontSize: 64),
    );
  }
}

class _CategoryWordImage extends StatelessWidget {
  const _CategoryWordImage({
    required this.category,
    required this.word,
    this.letter,
    this.index = 0,
    this.size = 56,
  });

  final _Category category;
  final String word;
  final String? letter;
  final int index;
  final double size;

  @override
  Widget build(BuildContext context) {
    final normalized = word.trim().toLowerCase();
    final Widget child;
    if (category == _Category.plants && letter != null) {
      child = SizedBox.expand(
        child: _PlantIllustration(word: word, size: size),
      );
    } else if (category == _Category.animals &&
        (normalized == 'kucing' || normalized == 'cat')) {
      child = _CatCharacter(size: size);
    } else {
      final objectIllustration = _objectIllustrationForWord(word);
      child = Center(
        child: objectIllustration == null
            ? Text(
                _emojiForWord(word),
                key: ValueKey('category-image-${category.name}-$word'),
                style: TextStyle(fontSize: size * 0.58),
              )
            : CustomPaint(
                key: ValueKey('category-image-${category.name}-$word'),
                size: Size.square(size * 0.82),
                painter: _ObjectIllustrationPainter(objectIllustration),
              ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Container(
        key: category == _Category.plants && letter != null
            ? ValueKey(
                'category-image-${category.name}-${letter!.toLowerCase()}-$index',
              )
            : null,
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: category.color.withValues(alpha: 0.16),
          border: Border.all(
            color: category.color.withValues(alpha: 0.8),
            width: 1.5,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        clipBehavior: Clip.antiAlias,
        child: child,
      ),
    );
  }
}

class _LetterCategoryCard extends StatelessWidget {
  const _LetterCategoryCard({
    required this.title,
    required this.category,
    required this.letter,
    required this.icon,
    required this.color,
    required this.words,
    required this.language,
    required this.onSpeak,
    required this.onStop,
  });

  final String title;
  final _Category category;
  final String letter;
  final IconData icon;
  final Color color;
  final List<String> words;
  final _AppLanguage language;
  final Future<void> Function(String) onSpeak;
  final Future<void> Function() onStop;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: _panel,
        border: Border.all(color: color.withValues(alpha: 0.8)),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 19, color: color),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: _textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          if (category == _Category.plants) ...[
            for (var index = 0; index < words.length; index++)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    _PlantPhoto(
                      letter: letter,
                      index: index,
                      label: _localizedWord(words[index], language),
                      illustrationWord: _localizedWord(words[index], language),
                      size: 68,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ActionChip(
                            key: ValueKey('example-${words[index]}'),
                            onPressed: () => onSpeak(words[index]),
                            backgroundColor: _background,
                            side: BorderSide(
                              color: color.withValues(alpha: 0.65),
                            ),
                            visualDensity: VisualDensity.compact,
                            label: Text(
                              _localizedWord(words[index], language),
                              style: const TextStyle(
                                color: _textPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(left: 8),
                            child: Text(
                              _plantCreditForWord(language),
                              style: const TextStyle(
                                color: _muted,
                                fontSize: 10,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            Text(
              language == _AppLanguage.indonesia
                  ? 'Ilustrasi dibuat khusus untuk belajar'
                  : 'Custom illustrations for learning',
              style: TextStyle(color: _muted, fontSize: 10),
            ),
          ] else
            Column(
              children: words
                  .map(
                    (word) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: _background,
                          border: Border.all(
                            color: color.withValues(alpha: 0.55),
                          ),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final image = _CategoryWordImage(
                              category: category,
                              word: _localizedWord(word, language),
                              size: 52,
                            );
                            final wordChip = ActionChip(
                              key: ValueKey('example-$word'),
                              onPressed: () =>
                                  onSpeak(_localizedWord(word, language)),
                              backgroundColor: _panel,
                              side: BorderSide(
                                color: color.withValues(alpha: 0.65),
                              ),
                              visualDensity: VisualDensity.compact,
                              avatar: Icon(
                                Icons.volume_up_rounded,
                                size: 15,
                                color: color,
                              ),
                              label: Text(
                                _localizedWord(word, language),
                                softWrap: true,
                                style: const TextStyle(
                                  color: _textPrimary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            );
                            final stopButton = IconButton(
                              key: ValueKey('stop-$word'),
                              tooltip: language == _AppLanguage.indonesia
                                  ? 'Hentikan suara'
                                  : 'Stop sound',
                              onPressed: onStop,
                              icon: const Icon(
                                Icons.stop_circle_rounded,
                                size: 18,
                              ),
                            );
                            final compact =
                                constraints.maxWidth < 360 ||
                                _responsiveTextScale(context) > 1.25;
                            if (compact) {
                              return Column(
                                children: [
                                  Row(
                                    children: [
                                      image,
                                      const SizedBox(width: 10),
                                      Expanded(child: wordChip),
                                    ],
                                  ),
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: stopButton,
                                  ),
                                ],
                              );
                            }
                            return Row(
                              children: [
                                image,
                                const SizedBox(width: 10),
                                Expanded(child: wordChip),
                                stopButton,
                              ],
                            );
                          },
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
        ],
      ),
    );
  }
}

class _NumberDialog extends StatelessWidget {
  const _NumberDialog({
    required this.number,
    required this.language,
    required this.onSpeak,
    required this.onCount,
    required this.onStop,
    required this.onMove,
  });

  final int number;
  final _AppLanguage language;
  final Future<void> Function(String) onSpeak;
  final Future<void> Function(String) onCount;
  final Future<void> Function() onStop;
  final ValueChanged<int> onMove;

  @override
  Widget build(BuildContext context) {
    final color = _palette[number % _palette.length];
    final emoji = _numberEmojis[number % _numberEmojis.length];
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      backgroundColor: _panel,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: color.withValues(alpha: 0.72), width: 2.5),
        borderRadius: BorderRadius.circular(28),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 540,
          maxHeight: _dialogMaxHeight(context),
        ),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _DialogHeader(
                  title: language == _AppLanguage.indonesia
                      ? 'ANGKA'
                      : 'NUMBER',
                  onClose: () => Navigator.pop(context),
                  language: language,
                ),
                const SizedBox(height: 12),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final compact =
                        constraints.maxWidth < 420 ||
                        _responsiveTextScale(context) > 1.25;
                    final numberLabel = Text(
                      language == _AppLanguage.indonesia
                          ? _numberWords[number]
                          : _englishNumberWords[number],
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall,
                    );
                    final numberBadge = Container(
                      width: compact ? 88 : 116,
                      height: compact ? 96 : 128,
                      decoration: BoxDecoration(
                        color: _panel,
                        border: Border.all(color: color, width: 2),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      alignment: Alignment.center,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Padding(
                          padding: const EdgeInsets.all(4),
                          child: Text(
                            '$number',
                            style: TextStyle(
                              color: _textPrimary,
                              fontSize: compact ? 48 : 62,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ),
                    );
                    return compact
                        ? Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              numberBadge,
                              const SizedBox(height: 8),
                              numberLabel,
                            ],
                          )
                        : Row(
                            children: [
                              numberBadge,
                              const SizedBox(width: 16),
                              Expanded(child: numberLabel),
                            ],
                          );
                  },
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  constraints: const BoxConstraints(minHeight: 62),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: _panel,
                    border: Border.all(color: _line, width: 1.5),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: number == 0
                      ? Center(
                          child: Text(
                            language == _AppLanguage.indonesia
                                ? 'Belum ada benda'
                                : 'No objects yet',
                            style: TextStyle(color: _muted),
                          ),
                        )
                      : Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 5,
                          runSpacing: 4,
                          children: List.generate(
                            number,
                            (index) => Text(
                              emoji,
                              style: const TextStyle(fontSize: 24),
                            ),
                          ),
                        ),
                ),
                const SizedBox(height: 12),
                if (number == 0)
                  _DialogAction(
                    color: color,
                    label: language == _AppLanguage.indonesia
                        ? 'Dengar angka'
                        : 'Hear number',
                    icon: Icons.volume_up_rounded,
                    onPressed: () => onSpeak(
                      language == _AppLanguage.indonesia
                          ? _numberWords[number]
                          : _englishNumberWords[number],
                    ),
                    onStop: onStop,
                    language: language,
                  )
                else
                  _responsiveDialogActions(
                    context,
                    _DialogAction(
                      color: color,
                      label: language == _AppLanguage.indonesia
                          ? 'Dengar angka'
                          : 'Hear number',
                      icon: Icons.volume_up_rounded,
                      onPressed: () => onSpeak(
                        language == _AppLanguage.indonesia
                            ? _numberWords[number]
                            : _englishNumberWords[number],
                      ),
                      onStop: onStop,
                      language: language,
                    ),
                    _DialogAction(
                      color: color,
                      label: language == _AppLanguage.indonesia
                          ? 'Hitung bersama'
                          : 'Count together',
                      icon: Icons.touch_app_rounded,
                      onPressed: () => onCount(
                        language == _AppLanguage.indonesia
                            ? 'Mari berhitung: ${List.generate(number, (index) => _numberWords[index + 1]).join(', ')}.'
                            : _englishCountPrompt(number),
                      ),
                      onStop: onStop,
                      language: language,
                    ),
                  ),
                const SizedBox(height: 8),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton(
                      onPressed: number > 0 ? () => onMove(number - 1) : null,
                      child: Text(
                        language == _AppLanguage.indonesia
                            ? 'Sebelumnya'
                            : 'Previous',
                      ),
                    ),
                    OutlinedButton(
                      onPressed: number < 10 ? () => onMove(number + 1) : null,
                      child: Text(
                        language == _AppLanguage.indonesia
                            ? 'Berikutnya'
                            : 'Next',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DialogHeader extends StatelessWidget {
  const _DialogHeader({
    required this.title,
    required this.onClose,
    this.language = _AppLanguage.indonesia,
  });

  final String title;
  final _AppLanguage language;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(left: 14, right: 4, top: 3, bottom: 3),
      decoration: BoxDecoration(
        color: _palette[1].withValues(alpha: 0.15),
        border: Border.all(color: _palette[1].withValues(alpha: 0.46)),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Icon(Icons.auto_awesome_rounded, color: _palette[1], size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              softWrap: true,
              style: TextStyle(
                color: _textPrimary,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          IconButton(
            onPressed: onClose,
            tooltip: language == _AppLanguage.indonesia ? 'Tutup' : 'Close',
            icon: const Icon(Icons.close_rounded),
          ),
        ],
      ),
    );
  }
}

class _DialogAction extends StatelessWidget {
  const _DialogAction({
    required this.color,
    required this.label,
    required this.icon,
    required this.onPressed,
    required this.onStop,
    required this.language,
  });

  final Color color;
  final String label;
  final IconData icon;
  final VoidCallback onPressed;
  final Future<void> Function() onStop;
  final _AppLanguage language;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact =
            constraints.maxWidth < 190 || _responsiveTextScale(context) > 1.4;
        final button = FilledButton.icon(
          onPressed: onPressed,
          icon: Icon(icon, size: 17),
          label: Text(label, textAlign: TextAlign.center, softWrap: true),
          style: FilledButton.styleFrom(
            backgroundColor: color.withValues(alpha: 0.24),
            foregroundColor: _textPrimary,
            padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 7),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: BorderSide(color: color, width: 2),
            ),
          ),
        );
        final stopButton = IconButton(
          key: const ValueKey('stop-speech'),
          tooltip: language == _AppLanguage.indonesia
              ? 'Hentikan suara'
              : 'Stop sound',
          onPressed: onStop,
          icon: const Icon(Icons.stop_circle_rounded),
        );
        if (compact) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(width: double.infinity, child: button),
              stopButton,
            ],
          );
        }
        return Row(
          children: [
            Expanded(child: button),
            stopButton,
          ],
        );
      },
    );
  }
}

enum _Game {
  picture,
  letter,
  object,
  animal,
  plant,
  caseMatch,
  counting,
  numberWord,
  listen,
  vowel,
}

extension on _Game {
  String get title => switch (this) {
    _Game.picture => 'Gambar dan Kata',
    _Game.letter => 'Tebak Huruf',
    _Game.object => 'Tebak Benda',
    _Game.animal => 'Tebak Hewan',
    _Game.plant => 'Tebak Tumbuhan',
    _Game.caseMatch => 'Huruf Besar dan Kecil',
    _Game.counting => 'Angka dan Jumlah',
    _Game.numberWord => 'Angka dan Tulisan',
    _Game.listen => 'Dengar dan Tebak',
    _Game.vowel => 'Vokal dan Kata',
  };

  String get description => switch (this) {
    _Game.picture => 'Pasangkan gambar dengan tulisannya.',
    _Game.letter => 'Pilih huruf yang tepat untuk gambar.',
    _Game.object => 'Pilih nama benda dari gambar.',
    _Game.animal => 'Pilih nama hewan yang benar.',
    _Game.plant => 'Pilih nama tumbuhan yang benar.',
    _Game.caseMatch => 'Pasangkan huruf besar dengan huruf kecil.',
    _Game.counting => 'Pilih angka sesuai jumlah benda.',
    _Game.numberWord => 'Pasangkan angka dengan cara menulisnya.',
    _Game.listen => 'Dengarkan suaranya, lalu pilih jawaban.',
    _Game.vowel => 'Pilih kata dengan vokal yang sesuai.',
  };

  String get example => switch (this) {
    _Game.picture => '🍎  dengan  apel',
    _Game.letter => 'Gambar apel  A',
    _Game.object => '🪑  Kursi',
    _Game.animal => '🐘  Gajah',
    _Game.plant => 'Melati',
    _Game.caseMatch => 'B  dengan  b',
    _Game.counting => '🍌 🍌 🍌  berapa?',
    _Game.numberWord => '3  dengan  tiga',
    _Game.listen => '🔊  Dengarkan, lalu pilih',
    _Game.vowel => 'A - Apel',
  };

  Color get color => _palette[index % _palette.length];
}

class _GameQuestion {
  const _GameQuestion({
    required this.prompt,
    required this.emoji,
    required this.answer,
    required this.options,
    this.audioText = '',
  });

  final String prompt;
  final String emoji;
  final String answer;
  final List<String> options;
  final String audioText;
}

_GameQuestion _questionFor(_Game game, int round, _AppLanguage language) {
  final index = round % 10;
  String text(String id, String en) =>
      language == _AppLanguage.indonesia ? id : en;
  switch (game) {
    case _Game.picture:
      const questions = [
        ('Alpukat', 'Avocado', '🥑', ['Alpukat', 'Bola', 'Rumah']),
        ('Ikan', 'Fish', '🐟', ['Ikan', 'Bola', 'Topi']),
        ('Gajah', 'Elephant', '🐘', ['Gajah', 'Ayam', 'Kursi']),
        ('Pisang', 'Banana', '🍌', ['Pisang', 'Padi', 'Mobil']),
        ('Sapi', 'Cow', '🐄', ['Sapi', 'Anjing', 'Buku']),
        ('Melati', 'Jasmine', '', ['Melati', 'Jagung', 'Ular']),
        ('Kursi', 'Chair', '🪑', ['Kursi', 'Gunting', 'Hiu']),
        ('Zebra', 'Zebra', '🦓', ['Zebra', 'Kelapa', 'Payung']),
        ('Wortel', 'Carrot', '🥕', ['Wortel', 'Laba-laba', 'Radio']),
        ('Pensil', 'Pencil', '✏️', ['Pensil', 'Panda', 'Nanas']),
      ];
      final question = questions[index];
      final answer = _localizedWord(question.$1, language);
      final options = language == _AppLanguage.indonesia
          ? question.$4
          : question.$4.map(_englishWord).toList();
      return _GameQuestion(
        prompt: text(
          'Apa nama gambar ini?',
          'What is the name of this picture?',
        ),
        emoji: question.$3,
        answer: answer,
        options: options,
      );
    case _Game.letter:
      final letter = ['A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'I', 'J'][index];
      return _GameQuestion(
        prompt: text('Huruf apakah ini?', 'Which letter is this?'),
        emoji: letter,
        answer: letter,
        options: [letter, 'Z', 'M'],
      );
    case _Game.object:
      const objects = [
        ('Bola', 'Ball', '⚽'),
        ('Buku', 'Book', '📖'),
        ('Kursi', 'Chair', '🪑'),
        ('Pensil', 'Pencil', '✏️'),
        ('Mobil', 'Car', '🚗'),
        ('Lampu', 'Lamp', '💡'),
        ('Tas', 'Bag', '🎒'),
        ('Pintu', 'Door', '🚪'),
        ('Meja', 'Table', '🪵'),
        ('Sepatu', 'Shoes', '👟'),
      ];
      final item = objects[index];
      final answer = _localizedWord(item.$1, language);
      return _GameQuestion(
        prompt: text('Apa nama benda ini?', 'What is the name of this object?'),
        emoji: item.$3,
        answer: answer,
        options: [answer, text('Rumah', 'House'), text('Topi', 'Hat')]..sort(),
      );
    case _Game.animal:
      const animals = [
        ('Gajah', 'Elephant', '🐘'),
        ('Ayam', 'Chicken', '🐔'),
        ('Ikan', 'Fish', '🐟'),
        ('Sapi', 'Cow', '🐄'),
        ('Singa', 'Lion', '🦁'),
        ('Zebra', 'Zebra', '🦓'),
        ('Panda', 'Panda', '🐼'),
        ('Penyu', 'Turtle', '🐢'),
        ('Kucing', 'Cat', ''),
        ('Harimau', 'Tiger', '🐅'),
      ];
      final item = animals[index];
      final answer = _localizedWord(item.$1, language);
      return _GameQuestion(
        prompt: text('Hewan apakah ini?', 'Which animal is this?'),
        emoji: item.$3,
        answer: answer,
        options: [answer, text('Ikan', 'Fish'), text('Bebek', 'Duck')]..sort(),
      );
    case _Game.plant:
      const plants = [
        ('Melati', 'Jasmine', ''),
        ('Mangga', 'Mango', '🥭'),
        ('Pisang', 'Banana', '🍌'),
        ('Kelapa', 'Coconut', '🥥'),
        ('Bayam', 'Spinach', '🥬'),
        ('Kaktus', 'Cactus', '🌵'),
        ('Padi', 'Rice', '🌾'),
        ('Wortel', 'Carrot', '🥕'),
        ('Jeruk', 'Orange', '🍊'),
        ('Nanas', 'Pineapple', '🍍'),
      ];
      final item = plants[index];
      final answer = _localizedWord(item.$1, language);
      return _GameQuestion(
        prompt: text('Tumbuhan apakah ini?', 'Which plant is this?'),
        emoji: item.$3,
        answer: answer,
        options: [
          answer,
          text('Bunga Matahari', 'Sunflower'),
          text('Lavender', 'Lavender'),
        ]..sort(),
      );
    case _Game.caseMatch:
      const letters = ['B', 'M', 'S', 'A', 'K', 'T', 'Z', 'P', 'D', 'L'];
      final letter = letters[index];
      final distractors = letter == 'A'
          ? ['z', 'b']
          : [letters[(index + 3) % letters.length].toLowerCase(), 'x'];
      return _GameQuestion(
        prompt: text(
          'Pilih huruf kecil dari $letter',
          'Choose the lowercase letter for $letter',
        ),
        emoji: letter,
        answer: letter.toLowerCase(),
        options: [letter.toLowerCase(), ...distractors]..sort(),
      );
    case _Game.counting:
      final count = index + 1;
      final emoji = count <= 5 ? '🍌' : '⭐';
      return _GameQuestion(
        prompt: text('Ada berapa benda?', 'How many objects are there?'),
        emoji: List.filled(count, emoji).join(' '),
        answer: '$count',
        options: ['$count', '${count + 1}', '${count == 1 ? 2 : count - 1}']
          ..sort(),
      );
    case _Game.numberWord:
      final number = index;
      return _GameQuestion(
        prompt: text(
          'Apa tulisan angka $number?',
          'How do you write the number $number?',
        ),
        emoji: '$number',
        answer: language == _AppLanguage.indonesia
            ? _numberWords[number]
            : _englishNumberWords[number],
        options: [
          language == _AppLanguage.indonesia
              ? _numberWords[number]
              : _englishNumberWords[number],
          language == _AppLanguage.indonesia
              ? _numberWords[(number + 3) % 11]
              : _englishNumberWords[(number + 3) % 11],
          language == _AppLanguage.indonesia
              ? _numberWords[(number + 7) % 11]
              : _englishNumberWords[(number + 7) % 11],
        ]..sort(),
      );
    case _Game.listen:
      const words = [
        'Apel',
        'Ikan',
        'Bola',
        'Gajah',
        'Pisang',
        'Sapi',
        'Melati',
        'Kursi',
        'Zebra',
        'Pensil',
      ];
      final answer = words[index];
      const otherOptions = ['Rumah', 'Topi', 'Ayam', 'Buku'];
      return _GameQuestion(
        prompt: text('Kata apakah yang kamu dengar?', 'What word do you hear?'),
        emoji: _emojiForWord(answer),
        answer: language == _AppLanguage.indonesia
            ? answer
            : _englishWord(answer),
        options: [
          language == _AppLanguage.indonesia ? answer : _englishWord(answer),
          language == _AppLanguage.indonesia
              ? otherOptions[index % 4]
              : _englishWord(otherOptions[index % 4]),
          language == _AppLanguage.indonesia
              ? otherOptions[(index + 1) % 4]
              : _englishWord(otherOptions[(index + 1) % 4]),
        ]..sort(),
        audioText: language == _AppLanguage.indonesia
            ? answer
            : _englishWord(answer),
      );
    case _Game.vowel:
      const vowels = ['A', 'I', 'U', 'E', 'O'];
      const examples = [
        ('Apel', 'Apple'),
        ('Ikan', 'Fish'),
        ('Ular', 'Snake'),
        ('Es', 'Ice'),
        ('Obat', 'Medicine'),
      ];
      final vowel = vowels[index % 5];
      final example = examples[index % 5];
      final answer = _localizedWord(example.$1, language);
      return _GameQuestion(
        prompt: text(
          'Pilih kata yang dimulai dengan vokal $vowel',
          'Choose a word that starts with vowel $vowel',
        ),
        emoji: '🗣️',
        answer: answer,
        options: [answer, text('Topi', 'Hat'), text('Bola', 'Ball')]..sort(),
      );
  }
}
