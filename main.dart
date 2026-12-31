import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const supabaseUrl = 'https://pqqzgtuvesgaqhhirwry.supabase.co';
const supabasePublishableKey = 'sb_publishable_bejARWDYnmpk8jIwCEUDog_MDhP6cKi';

const Color pwBackground = Color(0xff0b1120);
const Color pwSurface = Color(0xff151f30);
const Color pwElevated = Color(0xff1c293b);
const Color pwBlue = Color(0xff3978f6);
const Color pwTeal = Color(0xff20c7b5);
const Color pwText = Color(0xfff4f7fc);
const Color pwMuted = Color(0xff9ba9bc);
const Color pwBorder = Color(0xff26364c);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: supabaseUrl,
    anonKey: supabasePublishableKey,
  );
  runApp(const PlixWaveApp());
}

final supa = Supabase.instance.client;

class PlixWaveApp extends StatelessWidget {
  const PlixWaveApp({super.key});

  @override
  Widget build(BuildContext context) {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.fromSeed(
        seedColor: pwBlue,
        brightness: Brightness.dark,
      ).copyWith(
        primary: pwBlue,
        secondary: pwTeal,
        surface: pwSurface,
        onSurface: pwText,
      ),
      scaffoldBackgroundColor: pwBackground,
      textTheme: GoogleFonts.manropeTextTheme(ThemeData.dark().textTheme).apply(
        bodyColor: pwText,
        displayColor: pwText,
      ),
    );

    return MaterialApp(
      title: 'PLIXWAVE',
      debugShowCheckedModeBanner: false,
      theme: base.copyWith(
        appBarTheme: const AppBarTheme(
          backgroundColor: pwBackground,
          foregroundColor: pwText,
          elevation: 0,
          centerTitle: false,
          titleTextStyle: TextStyle(
            color: pwText,
            fontSize: 20,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.2,
          ),
        ),
        cardTheme: CardThemeData(
          color: pwSurface,
          elevation: 0,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: pwBorder),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: pwElevated,
          hintStyle: const TextStyle(color: pwMuted),
          labelStyle: const TextStyle(color: pwMuted),
          prefixIconColor: pwMuted,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 17,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: const BorderSide(color: pwBorder),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: const BorderSide(color: pwBorder),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: const BorderSide(color: pwBlue, width: 1.5),
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: pwBlue,
            foregroundColor: Colors.white,
            minimumSize: const Size(double.infinity, 54),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            textStyle: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 15,
            ),
          ),
        ),
        dividerTheme: const DividerThemeData(color: pwBorder),
        snackBarTheme: SnackBarThemeData(
          backgroundColor: pwElevated,
          contentTextStyle: const TextStyle(color: pwText),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: pwSurface,
          indicatorColor: pwBlue.withValues(alpha: 0.22),
          labelTextStyle: WidgetStateProperty.all(
            const TextStyle(fontWeight: FontWeight.w700, fontSize: 11),
          ),
        ),
      ),
      home: const LaunchGate(),
    );
  }
}

// Shows a short branded launch screen, then routes according to the auth session.
class LaunchGate extends StatefulWidget {
  const LaunchGate({super.key});

  @override
  State<LaunchGate> createState() => _LaunchGateState();
}

class _LaunchGateState extends State<LaunchGate> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (mounted) {
        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            pageBuilder: (_, __, ___) => const AuthGate(),
            transitionDuration: const Duration(milliseconds: 450),
            transitionsBuilder: (_, animation, __, child) =>
                FadeTransition(opacity: animation, child: child),
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const Positioned.fill(child: _WaveBackdrop()),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const _BrandMark(size: 88),
                const SizedBox(height: 20),
                Text(
                  'PLIXWAVE',
                  style: GoogleFonts.manrope(
                    fontSize: 30,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 4,
                    color: pwText,
                  ),
                ),
                const SizedBox(height: 9),
                const Text(
                  'Ideas. People. Possibilities.',
                  style: TextStyle(
                    color: pwMuted,
                    fontSize: 13,
                    letterSpacing: 1.1,
                  ),
                ),
                const SizedBox(height: 42),
                const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: pwTeal,
                  ),
                ),
              ],
            ),
          ),
          const Positioned(
            bottom: 34,
            left: 0,
            right: 0,
            child: Text(
              'A WORLD OF IDEAS, IN ONE PLACE',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xff65758b),
                fontSize: 9,
                letterSpacing: 2,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WaveBackdrop extends StatelessWidget {
  const _WaveBackdrop();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(-0.75, -0.75),
          radius: 1.35,
          colors: [Color(0xff183b70), pwBackground, Color(0xff080d18)],
          stops: [0, 0.48, 1],
        ),
      ),
      child: CustomPaint(painter: _WavePainter()),
    );
  }
}

class _WavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final blue = Paint()
      ..color = pwBlue.withValues(alpha: 0.15)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    final teal = Paint()
      ..color = pwTeal.withValues(alpha: 0.11)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    for (int i = 0; i < 7; i++) {
      final path = Path();
      final y = size.height * (0.57 + i * 0.045);
      path.moveTo(-20, y);
      path.cubicTo(
        size.width * 0.25,
        y - 65,
        size.width * 0.55,
        y + 75,
        size.width + 20,
        y - 25,
      );
      canvas.drawPath(path, i.isEven ? blue : teal);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _BrandMark extends StatelessWidget {
  final double size;
  const _BrandMark({this.size = 54});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.29),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xff5794ff), pwBlue, Color(0xff1850bc)],
        ),
        boxShadow: [
          BoxShadow(
            color: pwBlue.withValues(alpha: 0.32),
            blurRadius: 28,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Icon(
        Icons.waves_rounded,
        color: Colors.white,
        size: size * 0.62,
      ),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) => StreamBuilder<AuthState>(
        stream: supa.auth.onAuthStateChange,
        builder: (_, snap) {
          if (supa.auth.currentSession == null) {
            return const WelcomeScreen();
          }
          return const Shell();
        },
      );
}

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  void _go(BuildContext context, {required bool signup}) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => AuthScreen(initialSignup: signup)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const Positioned.fill(child: _WaveBackdrop()),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(26, 34, 26, 26),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight - 60,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const _BrandMark(size: 48),
                          const SizedBox(width: 12),
                          Text(
                            'PLIXWAVE',
                            style: GoogleFonts.manrope(
                              fontWeight: FontWeight.w900,
                              fontSize: 19,
                              letterSpacing: 2,
                            ),
                          ),
                          const Spacer(),
                          const Icon(
                            Icons.public_rounded,
                            color: pwMuted,
                            size: 21,
                          ),
                        ],
                      ),
                      const SizedBox(height: 70),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: pwTeal.withValues(alpha: 0.10),
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(
                            color: pwTeal.withValues(alpha: 0.25),
                          ),
                        ),
                        child: const Text(
                          'YOUR WORLD. YOUR WAVE.',
                          style: TextStyle(
                            color: pwTeal,
                            fontSize: 10,
                            letterSpacing: 1.6,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'A world of ideas,\\npeople and possibilities.',
                        style: GoogleFonts.manrope(
                          fontSize: 36,
                          height: 1.16,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -1.4,
                        ),
                      ),
                      const SizedBox(height: 18),
                      const Text(
                        'Discover conversations, share what matters, '
                        'build communities and grow with people around '
                        'the world.',
                        style: TextStyle(
                          color: pwMuted,
                          fontSize: 15,
                          height: 1.7,
                        ),
                      ),
                      const SizedBox(height: 34),
                      _WelcomeFeature(
                        icon: Icons.forum_rounded,
                        title: 'Connect',
                        subtitle: 'Meet people and join conversations.',
                      ),
                      const SizedBox(height: 17),
                      _WelcomeFeature(
                        icon: Icons.lightbulb_rounded,
                        title: 'Discover',
                        subtitle: 'Explore ideas, knowledge and creativity.',
                      ),
                      const SizedBox(height: 17),
                      _WelcomeFeature(
                        icon: Icons.trending_up_rounded,
                        title: 'Grow',
                        subtitle: 'Share opportunities and build together.',
                      ),
                      const SizedBox(height: 38),
                      FilledButton(
                        onPressed: () => _go(context, signup: true),
                        child: const Text('Create your account'),
                      ),
                      const SizedBox(height: 13),
                      OutlinedButton(
                        onPressed: () => _go(context, signup: false),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: pwText,
                          minimumSize: const Size(double.infinity, 54),
                          side: const BorderSide(color: pwBorder),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                        ),
                        child: const Text(
                          'Sign in',
                          style: TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                      const SizedBox(height: 22),
                      const Center(
                        child: Text(
                          'CONNECT  •  LEARN  •  GROW',
                          style: TextStyle(
                            color: Color(0xff65758b),
                            fontSize: 10,
                            letterSpacing: 2,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WelcomeFeature extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _WelcomeFeature({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 43,
          height: 43,
          decoration: BoxDecoration(
            color: pwBlue.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(icon, color: pwTeal, size: 21),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: const TextStyle(color: pwMuted, fontSize: 12),
              ),
            ],
          ),
        ),
      ],
    );
  }
}