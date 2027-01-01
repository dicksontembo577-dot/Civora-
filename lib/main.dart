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

class AuthScreen extends StatefulWidget {
  final bool initialSignup;
  const AuthScreen({super.key, this.initialSignup = false});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final email = TextEditingController();
  final password = TextEditingController();
  final username = TextEditingController();
  bool signup = false;
  bool busy = false;
  bool showPassword = false;
  String error = '';

  @override
  void initState() {
    super.initState();
    signup = widget.initialSignup;
  }

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    username.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (email.text.trim().isEmpty || password.text.isEmpty) {
      setState(() => error = 'Enter your email address and password.');
      return;
    }
    if (signup && username.text.trim().isEmpty) {
      setState(() => error = 'Choose a username to continue.');
      return;
    }

    setState(() {
      busy = true;
      error = '';
    });

    try {
      if (signup) {
        final res = await supa.auth.signUp(
          email: email.text.trim(),
          password: password.text,
        );

        if (res.session != null && res.user != null) {
          await supa.from('profiles').upsert({
            'id': res.user!.id,
            'username': username.text.trim(),
            'full_name': '',
          });
        }

        if (mounted && res.session == null) {
          setState(() {
            error =
                'Your account has been created. Check your email for the verification link, then return here to sign in.';
          });
        }
      } else {
        final auth = await supa.auth.signInWithPassword(
          email: email.text.trim(),
          password: password.text,
        );
        final user = auth.user;
        if (user != null) {
          final existing = await supa
              .from('profiles')
              .select('id')
              .eq('id', user.id)
              .maybeSingle();
          if (existing == null) {
            await supa.from('profiles').insert({
              'id': user.id,
              'username': email.text.trim().split('@').first,
              'full_name': '',
            });
          }
        }
      }
    } on AuthException catch (e) {
      if (mounted) setState(() => error = e.message);
    } catch (e) {
      if (mounted) setState(() => error = 'Something went wrong: $e');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> forgot() async {
    final controller = TextEditingController(text: email.text.trim());
    final chosen = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Reset password'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(labelText: 'Email address'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Send link'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (chosen == null || chosen.isEmpty) return;
    try {
      await supa.auth.resetPasswordForEmail(chosen);
      if (mounted) {
        msg(context, 'Password reset email requested. Check your inbox and spam folder.');
      }
    } catch (e) {
      if (mounted) msg(context, 'Could not send reset link: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const Positioned.fill(child: _WaveBackdrop()),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 14, 24, 28),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: IconButton(
                          onPressed: () => Navigator.maybePop(context),
                          icon: const Icon(Icons.arrow_back_rounded),
                          tooltip: 'Back',
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Center(child: _BrandMark(size: 65)),
                      const SizedBox(height: 17),
                      Text(
                        signup ? 'Join PlixWave' : 'Welcome back',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.manrope(
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        signup
                            ? 'Create your account and find your wave.'
                            : 'Sign in and pick up where you left off.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: pwMuted, fontSize: 13),
                      ),
                      const SizedBox(height: 30),
                      if (signup) ...[
                        TextField(
                          controller: username,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            labelText: 'Username',
                            hintText: 'Choose a username',
                            prefixIcon: Icon(Icons.alternate_email_rounded),
                          ),
                        ),
                        const SizedBox(height: 14),
                      ],
                      TextField(
                        controller: email,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Email address',
                          hintText: 'you@example.com',
                          prefixIcon: Icon(Icons.mail_outline_rounded),
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: password,
                        obscureText: !showPassword,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => busy ? null : submit(),
                        decoration: InputDecoration(
                          labelText: 'Password',
                          prefixIcon: const Icon(Icons.lock_outline_rounded),
                          suffixIcon: IconButton(
                            onPressed: () =>
                                setState(() => showPassword = !showPassword),
                            icon: Icon(
                              showPassword
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                            ),
                          ),
                        ),
                      ),
                      if (error.isNotEmpty) ...[
                        const SizedBox(height: 15),
                        Container(
                          padding: const EdgeInsets.all(13),
                          decoration: BoxDecoration(
                            color: const Color(0xff542d39).withValues(alpha: 0.45),
                            borderRadius: BorderRadius.circular(13),
                            border: Border.all(
                              color: const Color(0xffa84b60).withValues(alpha: 0.5),
                            ),
                          ),
                          child: Text(
                            error,
                            style: const TextStyle(
                              color: Color(0xffffb9c5),
                              fontSize: 12,
                              height: 1.45,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 22),
                      FilledButton(
onPressed: busy
    ? null
    : () {
        msg(context, 'Sign-in button tapped.');
        submit();
      },
                    
                        child: Text(
                          busy
                              ? 'Please wait…'
                              : signup
                                  ? 'Create account'
                                  : 'Sign in securely',
                        ),
                      ),
                      if (!signup)
                        Align(
                          alignment: Alignment.center,
                          child: TextButton(
                            onPressed: busy ? null : forgot,
                            child: const Text('Forgot password?'),
                          ),
                        ),
                      const SizedBox(height: 12),
                      Row(
                        children: const [
                          Expanded(child: Divider()),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 12),
                            child: Text(
                              'OR',
                              style: TextStyle(
                                color: pwMuted,
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          Expanded(child: Divider()),
                        ],
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton(
                        onPressed: busy
                            ? null
                            : () => setState(() {
                                  signup = !signup;
                                  error = '';
                                }),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: pwText,
                          minimumSize: const Size(double.infinity, 52),
                          side: const BorderSide(color: pwBorder),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                        ),
                        child: Text(
                          signup
                              ? 'Already have an account? Sign in'
                              : 'New to PlixWave? Create account',
                        ),
                      ),
                      const SizedBox(height: 22),
                      const Text(
                        'By continuing, you agree to use PlixWave responsibly and respect other members.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Color(0xff718198),
                          fontSize: 10,
                          height: 1.5,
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

class Shell extends StatefulWidget {
  const Shell({super.key});

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int index = 0;

  final pages = const [
    HomeScreen(),
    DiscoverScreen(),
    CreateScreen(),
    CommunitiesScreen(),
    ProfileScreen(),
  ];

  final labels = ['Home', 'Discover', 'Create', 'Communities', 'Profile'];
  final icons = [
    Icons.home_rounded,
    Icons.explore_rounded,
    Icons.add_box_rounded,
    Icons.groups_rounded,
    Icons.person_rounded,
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: Row(
            children: [
              const _BrandMark(size: 31),
              const SizedBox(width: 10),
              Text(
                'PLIXWAVE',
                style: GoogleFonts.manrope(
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.4,
                  fontSize: 17,
                ),
              ),
            ],
          ),
          actions: [
            IconButton(
              tooltip: 'Notifications',
              icon: const Icon(Icons.notifications_none_rounded),
              onPressed: () => openPage(context, const NotificationsScreen()),
            ),
            IconButton(
              tooltip: 'Messages',
              icon: const Icon(Icons.chat_bubble_outline_rounded),
              onPressed: () => openPage(context, const MessagesScreen()),
            ),
            IconButton(
              tooltip: 'Settings',
              icon: const Icon(Icons.settings_outlined),
              onPressed: () => openPage(context, const SettingsScreen()),
            ),
            const SizedBox(width: 4),
          ],
        ),
        body: IndexedStack(index: index, children: pages),
        bottomNavigationBar: NavigationBar(
          selectedIndex: index,
          onDestinationSelected: (v) => setState(() => index = v),
          destinations: List.generate(
            5,
            (i) => NavigationDestination(
              icon: Icon(icons[i]),
              label: labels[i],
            ),
          ),
        ),
      );
}

void openPage(BuildContext context, Widget page) {
  Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
}

void msg(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(message)),
  );
}

Widget sectionTitle(String title, {String? subtitle}) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.manrope(
              fontSize: 23,
              fontWeight: FontWeight.w900,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: const TextStyle(color: pwMuted, fontSize: 13),
            ),
          ],
        ],
      ),
    );

Widget waitOrError(AsyncSnapshot snapshot) => snapshot.hasError
    ? Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Text('Could not load content. ${snapshot.error}'),
        ),
      )
    : const Center(child: CircularProgressIndicator(color: pwTeal));

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool grow = false;

  Future<List<Map<String, dynamic>>> load() => supa
      .from('posts')
      .select('id,author_id,community_id,content,post_type,created_at')
      .order('created_at', ascending: false)
      .limit(50);

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
            child: SegmentedButton<bool>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(
                  value: false,
                  label: Text('VIBE'),
                  icon: Icon(Icons.play_circle_outline),
                ),
                ButtonSegment(
                  value: true,
                  label: Text('GROW'),
                  icon: Icon(Icons.lightbulb_outline),
                ),
              ],
              selected: {grow},
              onSelectionChanged: (v) => setState(() => grow = v.first),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Map<String, dynamic>>>(
              future: load(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: pwTeal),
                  );
                }
                if (snapshot.hasError) return waitOrError(snapshot);
                final rows = snapshot.data ?? [];
                if (rows.isEmpty) return const EmptyFeed();
                return RefreshIndicator(
                  onRefresh: () async => setState(() {}),
                  child: ListView.builder(
                    padding: const EdgeInsets.only(top: 8, bottom: 20),
                    itemCount: rows.length,
                    itemBuilder: (context, i) => PostCard(post: rows[i]),
                  ),
                );
              },
            ),
          ),
        ],
      );
}

class CreateScreen extends StatefulWidget {
  const CreateScreen({super.key});

  @override
  State<CreateScreen> createState() => _CreateScreenState();
}

class _CreateScreenState extends State<CreateScreen> {
  final text = TextEditingController();
  bool busy = false;
  String type = 'discussion';

  @override
  void dispose() {
    text.dispose();
    super.dispose();
  }

  Future<void> publish() async {
    if (text.text.trim().isEmpty) {
      msg(context, 'Write something first.');
      return;
    }
    setState(() => busy = true);
    try {
      await supa.from('posts').insert({
        'author_id': supa.auth.currentUser!.id,
        'content': text.text.trim(),
        'post_type': type,
      });
      text.clear();
      if (mounted) msg(context, 'Your post was published!');
    } catch (e) {
      if (mounted) msg(context, 'Publishing failed: $e');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          sectionTitle(
            'Create something',
            subtitle: 'Share an idea with the PlixWave community.',
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.auto_awesome, color: pwTeal),
                      SizedBox(width: 9),
                      Text(
                        'YOUR CREATIVE SPACE',
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 11,
                          letterSpacing: 1,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: type,
                    decoration: const InputDecoration(labelText: 'Post type'),
                    items: const [
                      DropdownMenuItem(
                        value: 'discussion',
                        child: Text('Discussion'),
                      ),
                      DropdownMenuItem(value: 'article', child: Text('Article')),
                      DropdownMenuItem(value: 'poll', child: Text('Poll')),
                      DropdownMenuItem(
                        value: 'civic_report',
                        child: Text('Civic report'),
                      ),
                    ],
                    onChanged: (v) => setState(() => type = v!),
                  ),
                  const SizedBox(height: 13),
                  TextField(
                    controller: text,
                    minLines: 6,
                    maxLines: 12,
                    decoration: const InputDecoration(
                      hintText: 'What would you like to share?',
                      alignLabelWithHint: true,
                    ),
                  ),
                  const SizedBox(height: 15),
                  FilledButton.icon(
                    onPressed: busy ? null : publish,
                    icon: const Icon(Icons.send_rounded),
                    label: Text(busy ? 'Publishing…' : 'Publish'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          const Card(
            child: ListTile(
              leading: Icon(Icons.movie_creation_outlined, color: pwTeal),
              title: Text('Video Creator Studio'),
              subtitle: Text(
                'Advanced video editing tools are planned for a later build stage.',
              ),
              trailing: Icon(Icons.lock_outline, color: pwMuted),
            ),
          ),
        ],
      );
}

class DiscoverScreen extends StatelessWidget {
  const DiscoverScreen({super.key});

  static const cats = [
    ('Technology', 'Innovation, digital life and ideas', Icons.memory),
    ('Education', 'Skills, learning and study', Icons.school),
    ('Business', 'Entrepreneurship and opportunities', Icons.business_center),
    ('World', 'Global affairs and culture', Icons.public),
    ('Science', 'Research and discoveries', Icons.science),
    ('Creativity', 'Art, design and expression', Icons.palette),
  ];

  @override
  Widget build(BuildContext context) => ListView(
        children: [
          sectionTitle(
            'Explore the world',
            subtitle: 'Discover ideas, interests and communities.',
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 1.12,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemCount: cats.length,
              itemBuilder: (context, i) {
                final item = cats[i];
                return InkWell(
                  borderRadius: BorderRadius.circular(19),
                  onTap: () => openPage(
                    context,
                    TopicScreen(
                      topic: item.$1,
                      description: item.$2,
                      icon: item.$3,
                    ),
                  ),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(item.$3, size: 34, color: pwTeal),
                          const SizedBox(height: 12),
                          Text(
                            item.$1,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            item.$2,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 11,
                              color: pwMuted,
                              height: 1.35,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      );
}

class EmptyFeed extends StatelessWidget {
  const EmptyFeed({super.key});

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(26),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const _BrandMark(size: 66),
              const SizedBox(height: 18),
              Text(
                'Your feed starts here',
                style: GoogleFonts.manrope(
                  fontWeight: FontWeight.w900,
                  fontSize: 20,
                ),
              ),
              const SizedBox(height: 7),
              const Text(
                'Share an idea or explore communities to find your people.',
                textAlign: TextAlign.center,
                style: TextStyle(color: pwMuted, height: 1.5),
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: () => openPage(context, const DiscoverScreen()),
                child: const Text('Explore PlixWave'),
              ),
            ],
          ),
        ),
      );
}

class PostCard extends StatelessWidget {
  final Map<String, dynamic> post;
  const PostCard({super.key, required this.post});

  @override
  Widget build(BuildContext context) => Card(
        margin: const EdgeInsets.fromLTRB(12, 5, 12, 10),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const CircleAvatar(
                    backgroundColor: pwElevated,
                    child: Icon(Icons.person_outline, color: pwTeal),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'PLIXWAVE MEMBER',
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 12,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: pwBlue.withValues(alpha: 0.13),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      (post['post_type'] ?? 'discussion')
                          .toString()
                          .toUpperCase(),
                      style: const TextStyle(
                        color: Color(0xff8db4ff),
                        fontSize: 9,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 15),
              Text(
                (post['content'] ?? '').toString(),
                style: const TextStyle(fontSize: 15, height: 1.55),
              ),
              const SizedBox(height: 12),
              const Divider(),
              Wrap(
                spacing: 5,
                children: [
                  TextButton.icon(
                    onPressed: () => msg(
                      context,
                      'Reactions will be connected in the next backend stage.',
                    ),
                    icon: const Icon(Icons.favorite_border, size: 18),
                    label: const Text('Like'),
                  ),
                  TextButton.icon(
                    onPressed: () => openPage(
                      context,
                      CommentsScreen(postId: post['id'].toString()),
                    ),
                    icon: const Icon(Icons.mode_comment_outlined, size: 18),
                    label: const Text('Comment'),
                  ),
                  TextButton.icon(
                    onPressed: () =>
                        msg(context, 'Post link sharing is coming soon.'),
                    icon: const Icon(Icons.share_outlined, size: 18),
                    label: const Text('Share'),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
}

class CommunitiesScreen extends StatelessWidget {
  const CommunitiesScreen({super.key});

  @override
  Widget build(BuildContext context) => FutureBuilder<List<Map<String, dynamic>>>(
        future: supa
            .from('communities')
            .select('id,name,description,created_at')
            .order('created_at', ascending: false),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: pwTeal),
            );
          }
          if (snapshot.hasError) return waitOrError(snapshot);
          final communities = snapshot.data ?? [];
          return ListView(
            children: [
              sectionTitle(
                'Communities',
                subtitle: 'Find people around shared interests.',
              ),
              if (communities.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(20),
                  child: Text(
                    'No communities yet. Community creation will be enabled after the schema setup.',
                    style: TextStyle(color: pwMuted),
                  ),
                ),
              ...communities.map(
                (community) => Card(
                  margin: const EdgeInsets.fromLTRB(12, 4, 12, 8),
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: pwElevated,
                      child: Icon(Icons.groups_rounded, color: pwTeal),
                    ),
                    title: Text(
                      community['name']?.toString() ?? 'Community',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    subtitle: Text(
                      community['description']?.toString() ?? '',
                    ),
                    onTap: () => openPage(
                      context,
                      DetailScreen(
                        title: community['name']?.toString() ?? 'Community',
                        description:
                            community['description']?.toString() ?? 'Community space',
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      );
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = supa.auth.currentUser;
    return ListView(
      children: [
        sectionTitle('Your profile', subtitle: 'Your identity on PlixWave.'),
        const SizedBox(height: 8),
        const Center(
          child: CircleAvatar(
            radius: 45,
            backgroundColor: pwElevated,
            child: Icon(Icons.person_rounded, size: 45, color: pwTeal),
          ),
        ),
        const SizedBox(height: 12),
        Center(
          child: Text(
            user?.email ?? 'Member',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
          ),
        ),
        const SizedBox(height: 20),
        Card(
          margin: const EdgeInsets.symmetric(horizontal: 12),
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.edit_outlined, color: pwTeal),
                title: const Text('Edit profile'),
                onTap: () => openPage(context, const EditProfileScreen()),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.bookmark_border, color: pwTeal),
                title: const Text('Knowledge Vault'),
                onTap: () => openPage(context, const VaultScreen()),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.settings_outlined, color: pwTeal),
                title: const Text('Settings & security'),
                onTap: () => openPage(context, const SettingsScreen()),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class TopicScreen extends StatefulWidget {
  final String topic;
  final String description;
  final IconData icon;

  const TopicScreen({
    super.key,
    required this.topic,
    required this.description,
    required this.icon,
  });

  @override
  State<TopicScreen> createState() => _TopicScreenState();
}

class _TopicScreenState extends State<TopicScreen> {
  Future<List<Map<String, dynamic>>> load() => supa
      .from('posts')
      .select('id,author_id,content,post_type,created_at')
      .order('created_at', ascending: false)
      .limit(50);

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(widget.topic)),
        body: Column(
          children: [
            Container(
              width: double.infinity,
              margin: const EdgeInsets.fromLTRB(14, 8, 14, 12),
              padding: const EdgeInsets.all(17),
              decoration: BoxDecoration(
                color: pwSurface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: pwBorder),
              ),
              child: Row(
                children: [
                  Icon(widget.icon, size: 35, color: pwTeal),
                  const SizedBox(width: 13),
                  Expanded(child: Text(widget.description)),
                ],
              ),
            ),
            Expanded(
              child: FutureBuilder<List<Map<String, dynamic>>>(
                future: load(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(color: pwTeal),
                    );
                  }
                  if (snapshot.hasError) return waitOrError(snapshot);
                  final rows = snapshot.data ?? [];
                  return rows.isEmpty
                      ? Center(
                          child: Text(
                            'No ${widget.topic} posts yet. Be the first to share.',
                          ),
                        )
                      : ListView(
                          children: rows.map((p) => PostCard(post: p)).toList(),
                        );
                },
              ),
            ),
          ],
        ),
      );
}

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final username = TextEditingController();
  final full = TextEditingController();
  final bio = TextEditingController();
  bool loading = true;

  @override
  void initState() {
    super.initState();
    load();
  }

  @override
  void dispose() {
    username.dispose();
    full.dispose();
    bio.dispose();
    super.dispose();
  }

  Future<void> load() async {
    try {
      final profile = await supa
          .from('profiles')
          .select('username,full_name,bio')
          .eq('id', supa.auth.currentUser!.id)
          .maybeSingle();
      if (profile != null) {
        username.text = profile['username'] ?? '';
        full.text = profile['full_name'] ?? '';
        bio.text = profile['bio'] ?? '';
      }
    } catch (_) {}
    if (mounted) setState(() => loading = false);
  }

  Future<void> save() async {
    try {
      await supa.from('profiles').upsert({
        'id': supa.auth.currentUser!.id,
        'username': username.text.trim(),
        'full_name': full.text.trim(),
        'bio': bio.text.trim(),
      });
      if (mounted) {
        msg(context, 'Profile saved.');
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) msg(context, 'Save failed: $e');
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Edit profile')),
        body: loading
            ? const Center(child: CircularProgressIndicator(color: pwTeal))
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  TextField(
                    controller: username,
                    decoration: const InputDecoration(labelText: 'Username'),
                  ),
                  const SizedBox(height: 13),
                  TextField(
                    controller: full,
                    decoration: const InputDecoration(labelText: 'Full name'),
                  ),
                  const SizedBox(height: 13),
                  TextField(
                    controller: bio,
                    minLines: 3,
                    maxLines: 5,
                    decoration: const InputDecoration(labelText: 'Bio'),
                  ),
                  const SizedBox(height: 18),
                  FilledButton(
                    onPressed: save,
                    child: const Text('Save profile'),
                  ),
                ],
              ),
      );
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final email = supa.auth.currentUser?.email ?? 'No email available';
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          sectionTitle('Account & preferences'),
          ListTile(
            leading: const Icon(Icons.person_outline, color: pwTeal),
            title: const Text('Account'),
            subtitle: Text(email),
            onTap: () => openPage(
              context,
              DetailScreen(
                title: 'Account',
                description: 'Your signed-in email: $email',
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.lock_outline, color: pwTeal),
            title: const Text('Security'),
            subtitle: const Text('Password reset and account protection'),
            onTap: () => openPage(context, const SecurityScreen()),
          ),
          ListTile(
            leading: const Icon(Icons.notifications, color: pwTeal),
            title: const Text('Notifications'),
            onTap: () => openPage(context, const NotificationsScreen()),
          ),
          ListTile(
            leading: const Icon(Icons.privacy_tip_outlined, color: pwTeal),
            title: const Text('Privacy'),
            onTap: () => openPage(
              context,
              const DetailScreen(
                title: 'Privacy',
                description:
                    'Privacy controls are being connected to backend policies.',
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.language, color: pwTeal),
            title: const Text('Language'),
            onTap: () => openPage(
              context,
              const DetailScreen(
                title: 'Language',
                description:
                    'English is currently selected. Additional languages will be added.',
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.help_outline, color: pwTeal),
            title: const Text('Help & support'),
            onTap: () => openPage(
              context,
              const DetailScreen(
                title: 'Help & support',
                description: 'Contact support: support@plixwave.example',
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text(
              'Sign out',
              style: TextStyle(color: Colors.red),
            ),
            onTap: () async => supa.auth.signOut(),
          ),
        ],
      ),
    );
  }
}

class SecurityScreen extends StatelessWidget {
  const SecurityScreen({super.key});

  Future<void> reset(BuildContext context) async {
    try {
      await supa.auth.resetPasswordForEmail(
        supa.auth.currentUser!.email!,
      );
      if (context.mounted) msg(context, 'Password reset email sent.');
    } catch (e) {
      if (context.mounted) msg(context, 'Request failed: $e');
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Security')),
        body: ListView(
          children: [
            sectionTitle('Security controls'),
            ListTile(
              leading: const Icon(Icons.email_outlined, color: pwTeal),
              title: const Text('Send password reset email'),
              subtitle: Text(supa.auth.currentUser?.email ?? ''),
              onTap: () => reset(context),
            ),
            const ListTile(
              leading: Icon(Icons.verified_user_outlined, color: pwTeal),
              title: Text('Protected by Supabase authentication'),
              subtitle: Text(
                'Database access is governed by Row Level Security policies.',
              ),
            ),
          ],
        ),
      );
}

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Notifications')),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'Notifications screen is connected as a destination. Event-driven notification records will be enabled with the notification backend.',
              textAlign: TextAlign.center,
              style: TextStyle(color: pwMuted, height: 1.5),
            ),
          ),
        ),
      );
}

class MessagesScreen extends StatelessWidget {
  const MessagesScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Messages')),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'Messaging destination is ready. Direct conversations and real-time message storage require the messaging SQL stage.',
              textAlign: TextAlign.center,
              style: TextStyle(color: pwMuted, height: 1.5),
            ),
          ),
        ),
      );
}

class VaultScreen extends StatelessWidget {
  const VaultScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Knowledge Vault')),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'Your saved knowledge space. Saving and folder management will be enabled with the vault backend.',
              textAlign: TextAlign.center,
              style: TextStyle(color: pwMuted, height: 1.5),
            ),
          ),
        ),
      );
}

class CommentsScreen extends StatefulWidget {
  final String postId;
  const CommentsScreen({super.key, required this.postId});

  @override
  State<CommentsScreen> createState() => _CommentsScreenState();
}

class _CommentsScreenState extends State<CommentsScreen> {
  final text = TextEditingController();

  Future<List<Map<String, dynamic>>> load() => supa
      .from('comments')
      .select('id,author_id,content,created_at')
      .eq('post_id', widget.postId)
      .order('created_at');

  Future<void> send() async {
    if (text.text.trim().isEmpty) return;
    try {
      await supa.from('comments').insert({
        'post_id': widget.postId,
        'author_id': supa.auth.currentUser!.id,
        'content': text.text.trim(),
      });
      text.clear();
      if (mounted) setState(() {});
    } catch (e) {
      if (mounted) msg(context, 'Comment failed: $e');
    }
  }

  @override
  void dispose() {
    text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Comments')),
        body: Column(
          children: [
            Expanded(
              child: FutureBuilder<List<Map<String, dynamic>>>(
                future: load(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(color: pwTeal),
                    );
                  }
                  if (snapshot.hasError) return waitOrError(snapshot);
                  final comments = snapshot.data ?? [];
                  return comments.isEmpty
                      ? const Center(child: Text('No comments yet.'))
                      : ListView(
                          children: comments
                              .map(
                                (item) => ListTile(
                                  leading: const CircleAvatar(
                                    backgroundColor: pwElevated,
                                    child: Icon(Icons.person, color: pwTeal),
                                  ),
                                  title: Text(item['content'] ?? ''),
                                  subtitle: const Text('PLIXWAVE MEMBER'),
                                ),
                              )
                              .toList(),
                        );
                },
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: text,
                        decoration: const InputDecoration(
                          hintText: 'Write a comment',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      onPressed: send,
                      icon: const Icon(Icons.send_rounded, color: pwTeal),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
}

class DetailScreen extends StatelessWidget {
  final String title;
  final String description;

  const DetailScreen({
    super.key,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(title)),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              description,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, height: 1.5),
            ),
          ),
        ),
      );
}
