import 'dart:math';

import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';

import 'models/app_user.dart';
import 'models/study_task.dart';
import 'services/admin_api.dart';
import 'widgets/admin_panel.dart';
import 'services/auth_api.dart';
import 'services/classroom_api.dart';
import 'pages/register_page.dart';
import 'widgets/task_submission_dialog.dart';

const Color _navy = Color(0xFF090D14);
const Color _text = Color(0xFFF1F5F9);
const Color _surface = Color(0xFF1B2432);
const Color _surfaceAlt = Color(0xFF222E40);
const Color _red = Color(0xFFEF3340);
const Color _blue = Color(0xFF246BCE);
const Color _cream = Color(0xFF111722);
const Color _muted = Color(0xFFA8B3C5);

void main() => runApp(const StudyPlanApp());

class StudyPlanApp extends StatelessWidget {
  const StudyPlanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'StudyPlan',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme:
            ColorScheme.fromSeed(
              seedColor: _blue,
              brightness: Brightness.dark,
            ).copyWith(
              primary: _blue,
              secondary: _red,
              surface: _surface,
              onSurface: _text,
              error: _red,
            ),
        textTheme: ThemeData.dark().textTheme.apply(
          bodyColor: _text,
          displayColor: _text,
        ),
        useMaterial3: true,
        dialogTheme: const DialogThemeData(
          backgroundColor: Color(0xFF1B2432),
          surfaceTintColor: Colors.transparent,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: _surfaceAlt,
          labelStyle: const TextStyle(color: _muted),
          hintStyle: const TextStyle(color: _muted),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF344155)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF344155)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: _blue, width: 1.5),
          ),
        ),
        scaffoldBackgroundColor: _cream,
        fontFamily: 'Arial',
        appBarTheme: const AppBarTheme(
          backgroundColor: _surface,
          foregroundColor: _text,
          elevation: 0,
          centerTitle: false,
        ),
        cardTheme: CardThemeData(
          color: _surface,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: Color(0xFF344155)),
          ),
        ),
        navigationRailTheme: const NavigationRailThemeData(
          backgroundColor: _navy,
          selectedIconTheme: IconThemeData(color: _blue),
          selectedLabelTextStyle: TextStyle(
            color: _blue,
            fontWeight: FontWeight.w700,
          ),
          unselectedIconTheme: IconThemeData(color: _muted),
          unselectedLabelTextStyle: TextStyle(color: _muted),
          indicatorColor: Color(0xFF1C3B65),
        ),
        navigationBarTheme: const NavigationBarThemeData(
          backgroundColor: _surface,
          indicatorColor: Color(0xFF1C3B65),
          labelTextStyle: WidgetStatePropertyAll(TextStyle(color: _text)),
        ),
      ),
      home: const LandingPage(),
      // Akses Admin sengaja tidak ditampilkan pada halaman publik.
      // Buka URL Flutter Web: /#/admin
      onGenerateRoute: (settings) {
        if (settings.name == '/admin') {
          return MaterialPageRoute<void>(
            settings: settings,
            builder: (_) => const LoginPage(role: UserRole.admin),
          );
        }
        return null;
      },
    );
  }
}

class LandingPage extends StatelessWidget {
  const LandingPage({super.key});

  void _openLogin(BuildContext context, UserRole role) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => LoginPage(role: role)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 820;
    return Scaffold(
      backgroundColor: _cream,
      body: SafeArea(
        child: wide
            ? Row(
                children: [
                  Container(
                    width: 300,
                    color: _surface,
                    padding: const EdgeInsets.fromLTRB(26, 34, 24, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 52,
                              height: 52,
                              decoration: BoxDecoration(
                                color: const Color(0xFF1C3555),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: const Icon(
                                Icons.school_rounded,
                                color: _blue,
                                size: 30,
                              ),
                            ),
                            const SizedBox(width: 12),
                            const Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'StudyPlan',
                                  style: TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.w800,
                                    color: _text,
                                  ),
                                ),
                                Text(
                                  'Perencanaan Tugas Kuliah',
                                  style: TextStyle(fontSize: 13, color: _muted),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 48),
                        _SideLink(
                          icon: Icons.home_rounded,
                          label: 'Beranda',
                          selected: true,
                          onTap: () {},
                        ),
                        const SizedBox(height: 32),
                        const Padding(
                          padding: EdgeInsets.only(left: 14, bottom: 12),
                          child: Text(
                            'MASUK SEBAGAI',
                            style: TextStyle(
                              color: _muted,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.1,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        _SideLink(
                          icon: Icons.school_outlined,
                          label: 'Mahasiswa',
                          onTap: () => _openLogin(context, UserRole.mahasiswa),
                        ),
                        _SideLink(
                          icon: Icons.co_present_outlined,
                          label: 'Dosen',
                          onTap: () => _openLogin(context, UserRole.dosen),
                        ),
                        const Spacer(),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: const Color(0xFF4A202A),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'StudyPlan',
                                style: TextStyle(
                                  color: _text,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              SizedBox(height: 5),
                              Text(
                                'Rencanakan tugas, atur prioritas, dan pantau progres kuliahmu.',
                                style: TextStyle(color: _text, height: 1.4),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(width: 2, color: const Color(0xFF344155)),
                  Expanded(
                    child: _LandingHero(
                      onStudent: () => _openLogin(context, UserRole.mahasiswa),
                      onLecturer: () => _openLogin(context, UserRole.dosen),
                    ),
                  ),
                ],
              )
            : SingleChildScrollView(
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(22, 24, 22, 10),
                      child: Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: const Color(0xFF1C3555),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(
                              Icons.school_rounded,
                              color: _blue,
                              size: 28,
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'StudyPlan',
                                style: TextStyle(
                                  fontSize: 23,
                                  fontWeight: FontWeight.w800,
                                  color: _text,
                                ),
                              ),
                              Text(
                                'Perencanaan Tugas Kuliah',
                                style: TextStyle(color: _muted, fontSize: 12),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    _LandingHero(
                      onStudent: () => _openLogin(context, UserRole.mahasiswa),
                      onLecturer: () => _openLogin(context, UserRole.dosen),
                      compact: true,
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}

class _SideLink extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _SideLink({
    required this.icon,
    required this.label,
    required this.onTap,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 7),
    child: Material(
      color: selected ? const Color(0xFF1C3555) : Colors.transparent,
      borderRadius: BorderRadius.circular(28),
      child: InkWell(
        borderRadius: BorderRadius.circular(28),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
          child: Row(
            children: [
              Icon(
                icon,
                color: selected ? _blue : const Color(0xFF77808E),
                size: 21,
              ),
              const SizedBox(width: 14),
              Text(
                label,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: selected ? _blue : const Color(0xFF343C4A),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _LandingHero extends StatelessWidget {
  final VoidCallback onStudent;
  final VoidCallback onLecturer;
  final bool compact;
  const _LandingHero({
    required this.onStudent,
    required this.onLecturer,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final horizontal = compact ? 24.0 : 70.0;
    return Container(
      color: _cream,
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        horizontal,
        compact ? 36 : 52,
        horizontal,
        36,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFF4A202A),
              borderRadius: BorderRadius.circular(28),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.circle, size: 10, color: Color(0xFF39865D)),
                SizedBox(width: 9),
                Text(
                  'Selamat datang di StudyPlan',
                  style: TextStyle(color: _text, fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
          const SizedBox(height: 30),
          Text.rich(
            TextSpan(
              children: [
                const TextSpan(text: 'Rencanakan\nTugas Kuliah,\n'),
                TextSpan(
                  text: 'Raih Target.',
                  style: TextStyle(
                    color: _blue,
                    decoration: TextDecoration.underline,
                    decorationColor: _red,
                    decorationThickness: 3,
                  ),
                ),
              ],
            ),
            style: TextStyle(
              fontSize: compact ? 42 : 62,
              height: 1.12,
              fontWeight: FontWeight.w800,
              color: _text,
              letterSpacing: -1.6,
            ),
          ),
          const SizedBox(height: 22),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: const Text(
              'Kelola tugas perkuliahan, atur prioritas, dan pantau deadline dalam satu tempat. StudyPlan membantu mahasiswa dan dosen bekerja lebih terorganisir.',
              style: TextStyle(fontSize: 19, height: 1.6, color: _muted),
            ),
          ),
          const SizedBox(height: 30),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              FilledButton.icon(
                onPressed: onStudent,
                icon: const Icon(Icons.school_rounded),
                label: const Text('Masuk sebagai mahasiswa'),
                style: FilledButton.styleFrom(
                  backgroundColor: _blue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 23,
                    vertical: 18,
                  ),
                  textStyle: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                  shape: const StadiumBorder(),
                ),
              ),
              OutlinedButton.icon(
                onPressed: onLecturer,
                icon: const Icon(Icons.co_present_outlined),
                label: const Text('Masuk sebagai dosen'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: _text,
                  side: const BorderSide(color: Color(0xFF344155)),
                  backgroundColor: _surface,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 23,
                    vertical: 18,
                  ),
                  textStyle: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                  shape: const StadiumBorder(),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          const Text(
            'Mahasiswa menggunakan NIM, dosen menggunakan NIDN/NUPTK.',
            style: TextStyle(color: _muted, fontSize: 14),
          ),
          const SizedBox(height: 36),
          SizedBox(
            height: compact ? 180 : 260,
            width: double.infinity,
            child: CustomPaint(painter: _CampusIllustrationPainter()),
          ),
        ],
      ),
    );
  }
}

class _CampusIllustrationPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cardPaint = Paint()..color = _surface;
    final borderPaint = Paint()
      ..color = const Color(0xFF344155)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final bluePaint = Paint()..color = _blue;
    final redPaint = Paint()..color = _red;
    final mutedPaint = Paint()..color = _muted.withOpacity(.35);
    final whitePaint = Paint()..color = _text;

    final mainCard = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        size.width * .08,
        size.height * .12,
        size.width * .55,
        size.height * .76,
      ),
      const Radius.circular(20),
    );
    canvas.drawRRect(mainCard, cardPaint);
    canvas.drawRRect(mainCard, borderPaint);

    // Ikon kalender dan judul ringkas.
    final calendarRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(size.width * .13, size.height * .23, 38, 38),
      const Radius.circular(10),
    );
    canvas.drawRRect(calendarRect, bluePaint);
    final calendarLine = Paint()
      ..color = Colors.white
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(size.width * .13 + 10, size.height * .23 + 15),
      Offset(size.width * .13 + 28, size.height * .23 + 15),
      calendarLine,
    );
    canvas.drawLine(
      Offset(size.width * .13 + 10, size.height * .23 + 22),
      Offset(size.width * .13 + 28, size.height * .23 + 22),
      calendarLine,
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          size.width * .13 + 52,
          size.height * .23 + 5,
          size.width * .25,
          8,
        ),
        const Radius.circular(4),
      ),
      whitePaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          size.width * .13 + 52,
          size.height * .23 + 19,
          size.width * .18,
          6,
        ),
        const Radius.circular(3),
      ),
      mutedPaint,
    );

    // Tiga baris tugas dengan tanda selesai.
    for (var i = 0; i < 3; i++) {
      final y = size.height * (.48 + i * .13);
      canvas.drawCircle(
        Offset(size.width * .16, y + 5),
        9,
        i == 0 ? redPaint : bluePaint,
      );
      final check = Paint()
        ..color = Colors.white
        ..strokeWidth = 1.8
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;
      canvas.drawLine(
        Offset(size.width * .16 - 4, y + 5),
        Offset(size.width * .16 - 1, y + 8),
        check,
      );
      canvas.drawLine(
        Offset(size.width * .16 - 1, y + 8),
        Offset(size.width * .16 + 5, y + 1),
        check,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(size.width * .20, y, size.width * .32, 7),
          const Radius.circular(4),
        ),
        whitePaint,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(size.width * .20, y + 13, size.width * .22, 5),
          const Radius.circular(3),
        ),
        mutedPaint,
      );
    }

    // Kartu progres di sisi kanan.
    final progressCard = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        size.width * .68,
        size.height * .28,
        size.width * .25,
        size.height * .48,
      ),
      const Radius.circular(18),
    );
    canvas.drawRRect(progressCard, cardPaint);
    canvas.drawRRect(progressCard, borderPaint);
    canvas.drawCircle(
      Offset(size.width * .805, size.height * .48),
      size.height * .105,
      borderPaint,
    );
    final progressArc = Paint()
      ..color = _blue
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(
        center: Offset(size.width * .805, size.height * .48),
        radius: size.height * .105,
      ),
      -pi / 2,
      pi * 1.45,
      false,
      progressArc,
    );
    final progressText = TextPainter(
      text: const TextSpan(
        text: '75%',
        style: TextStyle(
          color: _text,
          fontSize: 17,
          fontWeight: FontWeight.w800,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    progressText.paint(
      canvas,
      Offset(
        size.width * .805 - progressText.width / 2,
        size.height * .48 - progressText.height / 2,
      ),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class LoginPage extends StatefulWidget {
  final UserRole role;
  const LoginPage({super.key, required this.role});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _username = TextEditingController();
  final _password = TextEditingController();
  final _captchaInput = TextEditingController();
  bool _busy = false;
  bool _showPassword = false;
  String _captcha = _newCaptcha();
  String? _usernameError;
  String? _passwordError;
  String? _captchaError;
  String? _error;

  static String _newCaptcha() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final random = Random.secure();
    return List.generate(6, (_) => chars[random.nextInt(chars.length)]).join();
  }

  String get _identityLabel => widget.role == UserRole.mahasiswa
      ? 'NIM'
      : widget.role == UserRole.dosen
      ? 'NIDN'
      : 'Username Admin';
  String get _heading => widget.role == UserRole.mahasiswa
      ? 'Halo, selamat datang!'
      : widget.role == UserRole.dosen
      ? 'Selamat datang, Bapak/Ibu'
      : 'Login Administrator';
  String get _description => widget.role == UserRole.mahasiswa
      ? 'Masuk pakai NIM dan kata sandi akun StudyPlan kamu.'
      : widget.role == UserRole.dosen
      ? 'Masuk dengan NIDN/NUPTK dan kata sandi akun StudyPlan Anda.'
      : 'Masuk menggunakan akun administrator StudyPlan.';

  Future<void> _login() async {
    final username = _username.text.trim();
    final password = _password.text;
    setState(() {
      _usernameError = null;
      _passwordError = null;
      _captchaError = null;
      _error = null;
    });
    if (username.isEmpty ||
        password.isEmpty ||
        _captchaInput.text.trim().isEmpty) {
      setState(() {
        if (username.isEmpty) _usernameError = '$_identityLabel wajib diisi.';
        if (password.isEmpty) _passwordError = 'Kata sandi wajib diisi.';
        if (_captchaInput.text.trim().isEmpty)
          _captchaError = 'Kode keamanan wajib diisi.';
      });
      return;
    }
    if (_captchaInput.text.trim().toUpperCase() != _captcha) {
      setState(() {
        _captchaError = 'Kode keamanan tidak sesuai.';
        _captcha = _newCaptcha();
        _captchaInput.clear();
      });
      return;
    }
    setState(() => _busy = true);
    try {
      final user = await AuthApi.login(username: username, password: password);
      if (user.role != widget.role) {
        await AuthApi.logout();
        throw Exception(
          'Akun ini bukan akun ${widget.role.label}. Silakan gunakan halaman login yang sesuai.',
        );
      }
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute<void>(builder: (_) => HomePage(user: user)),
      );
    } catch (e) {
      if (!mounted) return;
      final message = e.toString().replaceFirst('Exception: ', '');
      setState(() {
        if (message == 'Username tidak terdaftar.') {
          _usernameError = message;
        } else if (message == 'Password yang Anda masukkan salah.') {
          _passwordError = message;
        } else {
          _error = message;
        }
        _captcha = _newCaptcha();
        _captchaInput.clear();
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    _captchaInput.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isStudent = widget.role == UserRole.mahasiswa;
    final isAdmin = widget.role == UserRole.admin;
    return Scaffold(
      backgroundColor: _cream,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: () => Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => const LandingPage(),
                        ),
                        (_) => false,
                      ),
                      icon: const Icon(Icons.arrow_back),
                      label: const Text('Kembali ke beranda'),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF4A202A),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isStudent
                                ? Icons.school
                                : isAdmin
                                ? Icons.admin_panel_settings
                                : Icons.co_present,
                            size: 18,
                            color: _red,
                          ),
                          const SizedBox(width: 9),
                          Text(
                            widget.role.label,
                            style: const TextStyle(
                              color: _red,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                  Text(
                    _heading,
                    style: const TextStyle(
                      fontSize: 38,
                      height: 1.2,
                      fontWeight: FontWeight.w800,
                      color: _text,
                      letterSpacing: -1,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _description,
                    style: const TextStyle(
                      fontSize: 18,
                      color: _muted,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 30),
                  Text(
                    _identityLabel,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: _text,
                    ),
                  ),
                  const SizedBox(height: 9),
                  TextField(
                    controller: _username,
                    enabled: !_busy,
                    decoration: _fieldDecoration(
                      hint: 'Masukkan $_identityLabel',
                      error: _usernameError,
                    ),
                    onChanged: (_) {
                      if (_usernameError != null)
                        setState(() => _usernameError = null);
                    },
                  ),
                  const SizedBox(height: 22),
                  const Text(
                    'Kata sandi',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: _text,
                    ),
                  ),
                  const SizedBox(height: 9),
                  TextField(
                    controller: _password,
                    enabled: !_busy,
                    obscureText: !_showPassword,
                    decoration: _fieldDecoration(
                      hint: 'Masukkan kata sandi',
                      error: _passwordError,
                      suffix: TextButton(
                        onPressed: () =>
                            setState(() => _showPassword = !_showPassword),
                        child: Text(
                          _showPassword ? 'Sembunyikan' : 'Lihat',
                          style: const TextStyle(
                            color: _blue,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    onChanged: (_) {
                      if (_passwordError != null)
                        setState(() => _passwordError = null);
                    },
                    onSubmitted: (_) => _login(),
                  ),
                  const SizedBox(height: 22),
                  const Text(
                    'Kode keamanan',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: _text,
                    ),
                  ),
                  const SizedBox(height: 9),
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: 66,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: _cream,
                            border: Border.all(color: const Color(0xFF344155)),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            _captcha.split('').join(' '),
                            style: const TextStyle(
                              fontSize: 27,
                              letterSpacing: 5,
                              fontWeight: FontWeight.w800,
                              color: _text,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      IconButton.filledTonal(
                        onPressed: () => setState(() {
                          _captcha = _newCaptcha();
                          _captchaInput.clear();
                          _captchaError = null;
                        }),
                        icon: const Icon(Icons.refresh),
                        style: IconButton.styleFrom(
                          fixedSize: const Size(58, 58),
                          backgroundColor: const Color(0xFF1C3555),
                          foregroundColor: _blue,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _captchaInput,
                    enabled: !_busy,
                    textCapitalization: TextCapitalization.characters,
                    decoration: _fieldDecoration(
                      hint: 'Ketik kode keamanan',
                      error: _captchaError,
                    ),
                  ),
                  const SizedBox(height: 9),
                  const Text(
                    'Ketik 6 karakter pada gambar. Huruf besar atau kecil sama saja.',
                    style: TextStyle(color: _muted, fontSize: 13),
                  ),
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 14),
                      child: Text(
                        _error!,
                        style: const TextStyle(
                          color: Colors.red,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  const SizedBox(height: 26),
                  SizedBox(
                    height: 62,
                    child: FilledButton(
                      onPressed: _busy ? null : _login,
                      style: FilledButton.styleFrom(
                        backgroundColor: _blue,
                        foregroundColor: Colors.white,
                        shape: const StadiumBorder(),
                        textStyle: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      child: _busy
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text('Masuk'),
                                SizedBox(width: 12),
                                Icon(Icons.arrow_forward),
                              ],
                            ),
                    ),
                  ),
                  if (!isAdmin) ...[
                    const SizedBox(height: 10),
                    Center(
                      child: TextButton(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                            builder: (_) => LoginPage(
                              role: isStudent
                                  ? UserRole.dosen
                                  : UserRole.mahasiswa,
                            ),
                          ),
                        ),
                        child: Text(
                          isStudent
                              ? 'Kamu dosen? Masuk di sini'
                              : 'Mahasiswa? Masuk di sini',
                          style: const TextStyle(color: _blue, fontSize: 15),
                        ),
                      ),
                    ),
                    Center(
                      child: TextButton(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                            builder: (_) => const RegisterPage(),
                          ),
                        ),
                        child: const Text(
                          'Belum punya akun? Registrasi',
                          style: TextStyle(color: _muted),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _fieldDecoration({
    required String hint,
    String? error,
    Widget? suffix,
  }) => InputDecoration(
    hintText: hint,
    errorText: error,
    filled: true,
    fillColor: _surfaceAlt,
    contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 21),
    suffixIcon: suffix,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide.none,
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide.none,
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: _blue, width: 1.5),
    ),
  );
}

class HomePage extends StatefulWidget {
  final AppUser user;
  const HomePage({super.key, required this.user});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _adminApi = AdminApi();
  AdminSnapshot? _adminSnapshot;
  String? _adminError;
  final _classroom = ClassroomApi();
  List<StudyTask> _tasks = [];
  List<Map<String, dynamic>> _classes = [];
  List<Map<String, dynamic>> _serverNotifications = [];
  int _tab = 0;
  DateTime _selectedCalendarDate = DateTime.now();
  DateTime _visibleCalendarMonth = DateTime(
    DateTime.now().year,
    DateTime.now().month,
  );
  bool _loading = true;
  bool _refreshing = false;
  int _loadRequest = 0;
  final TextEditingController _taskSearch = TextEditingController();
  String _taskSearchQuery = '';
  TaskPriority? _priorityFilter;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _taskSearch.dispose();
    super.dispose();
  }

  Future<void> _logout() async {
    await AuthApi.logout();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LandingPage()),
      (_) => false,
    );
  }

  // Permintaan terbaru saja yang boleh mengganti data di layar.
  Future<void> _load({bool notify = false}) async {
    if (!mounted) return;
    final request = ++_loadRequest;
    setState(() => _refreshing = true);
    try {
      if (widget.user.role == UserRole.admin) {
        final snapshot = await _adminApi.fetchOverview();
        if (!mounted || request != _loadRequest) return;
        setState(() {
          _adminSnapshot = snapshot;
          _adminError = null;
        });
      } else {
        final classes = await _classroom.fetchClasses(widget.user);
        if (!mounted || request != _loadRequest) return;
        final tasks = await _classroom.fetchTasks(widget.user);
        if (!mounted || request != _loadRequest) return;
        // Ambil tugas dan kelas terbaru, tanpa mereset tab atau filter.
        setState(() {
          _classes = classes;
          _tasks = tasks;
        });
        if (widget.user.role == UserRole.mahasiswa) {
          final notifications = await _classroom.fetchNotifications(
            widget.user.id,
          );
          if (!mounted || request != _loadRequest) return;
          setState(() => _serverNotifications = notifications);
        }
      }
      if (notify && mounted && request == _loadRequest) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Data berhasil diperbarui.')),
        );
      }
    } catch (e) {
      if (!mounted || request != _loadRequest) return;
      final message = 'Gagal memperbarui data: ${e.toString().replaceFirst('Exception: ', '')}';
      if (widget.user.role == UserRole.admin && _adminSnapshot == null) {
        setState(() => _adminError = message);
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    } finally {
      if (mounted && request == _loadRequest) {
        setState(() {
          _loading = false;
          _refreshing = false;
        });
      }
    }
  }

  Widget _refreshIcon(bool busy) {
    return busy
        ? const SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : const Icon(Icons.refresh);
  }

  Widget _refreshButton() {
    return IconButton(
      tooltip: 'Refresh data',
      onPressed: _loading || _refreshing ? null : () => _load(notify: true),
      icon: _refreshIcon(_refreshing),
    );
  }

  Future<void> _addTask() async {
    if (widget.user.role != UserRole.dosen) return;
    if (_classes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Buat mata kuliah dan kelas terlebih dahulu.'),
        ),
      );
      setState(() => _tab = 2);
      return;
    }

    final title = TextEditingController();
    final description = TextEditingController();
    final deadline = TextEditingController(
      text: DateTime.now()
          .add(const Duration(days: 7))
          .toIso8601String()
          .substring(0, 10),
    );
    var selectedClass = _classes.first['id'].toString();
    var priority = TaskPriority.sedang;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          title: const Text('Bagikan tugas ke kelas'),
          content: SizedBox(
            width: 460,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: title,
                    decoration: const InputDecoration(labelText: 'Judul tugas'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: description,
                    maxLines: 3,
                    decoration: const InputDecoration(labelText: 'Deskripsi'),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    value: selectedClass,
                    decoration: const InputDecoration(
                      labelText: 'Kelas tujuan',
                    ),
                    items: _classes
                        .map(
                          (c) => DropdownMenuItem(
                            value: c['id'].toString(),
                            child: Text(
                              '${c['course_name']} • ${c['class_name']}',
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (v) =>
                        setD(() => selectedClass = v ?? selectedClass),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: deadline,
                    decoration: const InputDecoration(
                      labelText: 'Deadline (YYYY-MM-DD)',
                    ),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<TaskPriority>(
                    value: priority,
                    decoration: const InputDecoration(labelText: 'Prioritas'),
                    items: TaskPriority.values
                        .map(
                          (v) =>
                              DropdownMenuItem(value: v, child: Text(v.label)),
                        )
                        .toList(),
                    onChanged: (v) => setD(() => priority = v ?? priority),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Bagikan tugas'),
            ),
          ],
        ),
      ),
    );
    if (ok != true) return;
    if (title.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Judul tugas wajib diisi.')));
      return;
    }
    final parsedDeadline = DateTime.tryParse(deadline.text.trim());
    if (parsedDeadline == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Format deadline harus YYYY-MM-DD.')),
      );
      return;
    }
    try {
      await _classroom.createTask(
        lecturerId: widget.user.id,
        classId: selectedClass,
        title: title.text.trim(),
        description: description.text.trim(),
        deadline: DateTime(parsedDeadline.year, parsedDeadline.month, parsedDeadline.day, 23, 59, 59),
        priority: priority,
      );
      await _load();
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Tugas berhasil dibagikan kepada anggota kelas.'),
          ),
        );
    } catch (e) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
    }
  }

  Future<void> _changeStatus(StudyTask task, TaskStatus status) async {
    try {
      await _classroom.updateTaskStatus(
        studentId: widget.user.id,
        taskId: task.id,
        status: status,
      );
      await _load();
      if (mounted) setState(() {});
    } catch (e) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final role = widget.user.role;

    // Dashboard mahasiswa menggunakan tata letak sidebar seperti referensi.
    if (role == UserRole.mahasiswa) {
      return Scaffold(
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : Row(
                children: [
                  _studentSidebar(),
                  Expanded(
                    child: Container(
                      color: _cream,
                      child: Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(30, 24, 30, 18),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        _studentPageTitle(),
                                        style: const TextStyle(
                                          fontSize: 28,
                                          fontWeight: FontWeight.w700,
                                          color: _text,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        _tab == 0
                                            ? 'Selamat datang, ${widget.user.name}.'
                                            : _studentPageSubtitle(),
                                        style: const TextStyle(
                                          color: _muted,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                _refreshButton(),
                                const SizedBox(width: 8),
                                if (_tab == 0 || _tab == 1)
                                  FilledButton.icon(
                                    onPressed: _joinClass,
                                    icon: const Icon(
                                      Icons.group_add_outlined,
                                      size: 18,
                                    ),
                                    label: const Text('Gabung Kelas'),
                                    style: FilledButton.styleFrom(
                                      backgroundColor: _blue,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 18,
                                        vertical: 14,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(9),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(30, 4, 30, 24),
                              child: _studentTabContent(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
      );
    }

    // Tampilan admin dan dosen tetap menggunakan navigasi sebelumnya.
    final titles = role == UserRole.admin
        ? ['Ringkasan', 'Pengguna', 'Tugas']
        : ['Dashboard', 'Tugas Perkuliahan', 'Mata Kuliah & Kelas'];

    return Scaffold(
      appBar: AppBar(
        title: Text('StudyPlan • ${widget.user.name}'),
        actions: [
          _refreshButton(),
          IconButton(
            tooltip: 'Keluar',
            onPressed: _logout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Row(
              children: [
                if (MediaQuery.sizeOf(context).width > 700)
                  NavigationRail(
                    selectedIndex: _tab,
                    onDestinationSelected: (v) => setState(() => _tab = v),
                    labelType: NavigationRailLabelType.all,
                    destinations: titles
                        .map(
                          (t) => NavigationRailDestination(
                            icon: _navIcon(t),
                            label: Text(t),
                          ),
                        )
                        .toList(),
                  ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(22),
                    child: role == UserRole.admin
                        ? AdminPanel(
                            tab: _tab,
                            snapshot: _adminSnapshot,
                            error: _adminError,
                            onRefresh: () => _load(notify: true),
                          )
                        : role == UserRole.dosen
                        ? (_tab == 0
                              ? _lecturerDashboard()
                              : _tab == 1
                              ? _lecturerAssignmentsView()
                              : _lecturerClassesView())
                        : _tasksView(_tasks, role),
                  ),
                ),
              ],
            ),
      floatingActionButton: role == UserRole.dosen && _tab == 1
          ? FloatingActionButton.extended(
              onPressed: _addTask,
              icon: const Icon(Icons.add),
              label: const Text('Tambah tugas'),
            )
          : null,
      bottomNavigationBar: MediaQuery.sizeOf(context).width <= 700
          ? NavigationBar(
              selectedIndex: _tab,
              onDestinationSelected: (v) => setState(() => _tab = v),
              destinations: titles
                  .map(
                    (t) => NavigationDestination(icon: _navIcon(t), label: t),
                  )
                  .toList(),
            )
          : null,
    );
  }

  Widget _studentSidebar() {
    const items = [
      (label: 'Dashboard', icon: Icons.dashboard_outlined),
      (label: 'Tugas Saya', icon: Icons.assignment_outlined),
      (label: 'Kalender', icon: Icons.calendar_month_outlined),
      (label: 'Notifikasi', icon: Icons.notifications_none),
      (label: 'Mata Kuliah Saya', icon: Icons.menu_book_outlined),
      (label: 'Profil', icon: Icons.person_outline),
    ];

    return Container(
      width: 212,
      color: _navy,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(10, 30, 10, 26),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'StudyPlan',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'Ruang Belajar',
                  style: TextStyle(color: _muted, fontSize: 12),
                ),
              ],
            ),
          ),
          for (var i = 0; i < items.length; i++)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              child: Material(
                color: _tab == i ? _blue : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
                child: InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => setState(() => _tab = i),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        Icon(items[i].icon, size: 18, color: Colors.white),
                        const SizedBox(width: 10),
                        Text(
                          items[i].label,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 12, 10, 24),
            child: TextButton.icon(
              onPressed: _logout,
              icon: const Icon(
                Icons.logout,
                color: Color(0xFFFCA5A5),
                size: 17,
              ),
              label: const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Keluar',
                  style: TextStyle(color: Color(0xFFFCA5A5)),
                ),
              ),
              style: TextButton.styleFrom(alignment: Alignment.centerLeft),
            ),
          ),
        ],
      ),
    );
  }

  String _studentPageTitle() {
    const titles = [
      'Dashboard',
      'Tugas Saya',
      'Kalender',
      'Notifikasi',
      'Mata Kuliah Saya',
      'Profil',
    ];
    return titles[_tab.clamp(0, titles.length - 1).toInt()];
  }

  String _studentPageSubtitle() {
    const subtitles = [
      'Ringkasan aktivitas dan tugas perkuliahan.',
      'Kelola dan perbarui progres tugas kuliah.',
      'Atur jadwal belajar dan pantau deadline berdasarkan tanggal.',
      'Pengingat deadline dan informasi penting aktivitas belajarmu.',
      'Daftar kelas yang kamu ikuti dan bergabung dengan kode kelas.',
      'Informasi akun mahasiswa.',
    ];
    return subtitles[_tab.clamp(0, subtitles.length - 1).toInt()];
  }

  Widget _studentTabContent() {
    switch (_tab) {
      case 1:
        return _studentTaskList();
      case 2:
        return _studentCalendarList();
      case 3:
        return _studentNotifications();
      case 4:
        return _studentCourses();
      case 5:
        return _studentProfile();
      default:
        return _studentDashboard();
    }
  }

  Widget _studentDashboard() {
    final total = _tasks.length;
    final belum = _tasks.where((t) => t.status == TaskStatus.belum).length;
    final berjalan = _tasks
        .where((t) => t.status == TaskStatus.dikerjakan)
        .length;
    final selesai = _tasks.where((t) => t.status == TaskStatus.selesai).length;
    final upcoming =
        _tasks.where((t) => t.status != TaskStatus.selesai).toList()
          ..sort((a, b) {
            final da = DateTime.tryParse(a.deadline) ?? DateTime(9999);
            final db = DateTime.tryParse(b.deadline) ?? DateTime(9999);
            return da.compareTo(db);
          });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final width = (constraints.maxWidth - 54) / 4;
            return Wrap(
              spacing: 18,
              runSpacing: 14,
              children: [
                _studentStat('Total Tugas', total, width),
                _studentStat('Belum', belum, width),
                _studentStat('Sementara', berjalan, width),
                _studentStat('Selesai', selesai, width),
              ],
            );
          },
        ),
        const SizedBox(height: 28),
        const Text(
          'Tugas Mendatang',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: _text,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Tugas yang memiliki deadline paling dekat.',
          style: TextStyle(fontSize: 13, color: _muted),
        ),
        const SizedBox(height: 14),
        Expanded(
          child: upcoming.isEmpty
              ? const Center(
                  child: Text(
                    'Belum ada tugas mendatang.',
                    style: TextStyle(color: _muted),
                  ),
                )
              : ListView.builder(
                  itemCount: upcoming.length > 5 ? 5 : upcoming.length,
                  itemBuilder: (context, index) =>
                      _studentTaskCard(upcoming[index]),
                ),
        ),
      ],
    );
  }

  Widget _studentStat(String label, int value, double width) {
    return SizedBox(
      width: width > 170 ? width : 170,
      height: 105,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 17, 18, 14),
        decoration: BoxDecoration(
          color: _surface,
          border: Border.all(color: const Color(0xFF344155)),
          borderRadius: BorderRadius.circular(11),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(color: _muted, fontSize: 13)),
            Text(
              '$value',
              style: const TextStyle(
                color: _text,
                fontSize: 27,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _studentTaskList() {
    final visibleTasks = _tasks.where((task) {
      final query = _taskSearchQuery.toLowerCase();
      final matchesText =
          task.title.toLowerCase().contains(query) ||
          task.course.toLowerCase().contains(query) ||
          task.description.toLowerCase().contains(query);
      final matchesPriority =
          _priorityFilter == null || task.priority == _priorityFilter;
      return matchesText && matchesPriority;
    }).toList()..sort((a, b) => a.deadline.compareTo(b.deadline));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Kanban Board',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 10,
          children: [
            SizedBox(
              width: 300,
              child: TextField(
                controller: _taskSearch,
                decoration: const InputDecoration(
                  hintText: 'Cari tugas atau mata kuliah...',
                  prefixIcon: Icon(Icons.search),
                  filled: true,
                  fillColor: _surfaceAlt,
                ),
                onChanged: (value) => setState(() => _taskSearchQuery = value),
              ),
            ),
            SizedBox(
              width: 190,
              child: DropdownButtonFormField<TaskPriority?>(
                value: _priorityFilter,
                decoration: const InputDecoration(
                  labelText: 'Prioritas',
                  filled: true,
                  fillColor: _surfaceAlt,
                ),
                items: [
                  const DropdownMenuItem<TaskPriority?>(
                    value: null,
                    child: Text('Semua Prioritas'),
                  ),
                  ...TaskPriority.values.map(
                    (priority) => DropdownMenuItem<TaskPriority?>(
                      value: priority,
                      child: Text(priority.label),
                    ),
                  ),
                ],
                onChanged: (value) => setState(() => _priorityFilter = value),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Expanded(
          child: visibleTasks.isEmpty
              ? const Center(child: Text('Tidak ada tugas yang cocok.'))
              : _studentKanbanBoard(visibleTasks),
        ),
      ],
    );
  }

  Widget _studentKanbanBoard(List<StudyTask> source) {
    final statuses = [
      TaskStatus.belum,
      TaskStatus.dikerjakan,
      TaskStatus.selesai,
    ];

    final columns = statuses.map((status) {
      final items = source.where((task) => task.status == status).toList();
      return Container(
        constraints: const BoxConstraints(minHeight: 220),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFF1C3555),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    status.label,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: _text,
                    ),
                  ),
                ),
                CircleAvatar(
                  radius: 13,
                  backgroundColor: _surface,
                  child: Text('${items.length}'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (items.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  'Belum ada tugas',
                  style: TextStyle(color: _muted, fontSize: 12),
                ),
              ),
            ...items.map(_studentTaskCard),
          ],
        ),
      );
    }).toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 760) {
          return SingleChildScrollView(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: List.generate(
                columns.length,
                (index) => Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: index == columns.length - 1 ? 0 : 12,
                    ),
                    child: columns[index],
                  ),
                ),
              ),
            ),
          );
        }
        return ListView(
          children: [
            for (final column in columns) ...[
              column,
              const SizedBox(height: 12),
            ],
          ],
        );
      },
    );
  }

  DateTime _dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  String _formatCalendarDate(DateTime date) {
    const months = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  String _monthName(int month) {
    const months = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];
    return months[month - 1];
  }

  Widget _studentCalendarList() {
    final firstDay = DateTime(
      _visibleCalendarMonth.year,
      _visibleCalendarMonth.month,
      1,
    );
    // Kalender dimulai dari hari Minggu.
    final leadingDays = firstDay.weekday % 7;
    final daysInMonth = DateTime(
      _visibleCalendarMonth.year,
      _visibleCalendarMonth.month + 1,
      0,
    ).day;
    final cells = ((leadingDays + daysInMonth + 6) ~/ 7) * 7;
    final selectedTasks = _tasks.where((task) {
      final deadline = DateTime.tryParse(task.deadline);
      return deadline != null &&
          _dateOnly(deadline) == _dateOnly(_selectedCalendarDate);
    }).toList()..sort((a, b) => a.deadline.compareTo(b.deadline));

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 620;
        return ListView(
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: _surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFF344155)),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Kalender Belajar',
                              style: TextStyle(
                                color: _text,
                                fontSize: 19,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '${_monthName(_visibleCalendarMonth.month)} ${_visibleCalendarMonth.year}',
                              style: const TextStyle(
                                color: _muted,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Bulan sebelumnya',
                        onPressed: () => setState(() {
                          _visibleCalendarMonth = DateTime(
                            _visibleCalendarMonth.year,
                            _visibleCalendarMonth.month - 1,
                          );
                          _selectedCalendarDate = _visibleCalendarMonth;
                        }),
                        icon: const Icon(Icons.chevron_left),
                      ),
                      IconButton(
                        tooltip: 'Bulan berikutnya',
                        onPressed: () => setState(() {
                          _visibleCalendarMonth = DateTime(
                            _visibleCalendarMonth.year,
                            _visibleCalendarMonth.month + 1,
                          );
                          _selectedCalendarDate = _visibleCalendarMonth;
                        }),
                        icon: const Icon(Icons.chevron_right),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: ['Min', 'Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab']
                        .map(
                          (day) => Expanded(
                            child: Center(
                              child: Text(
                                day,
                                style: TextStyle(
                                  color: _muted,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 8),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: cells,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 7,
                      mainAxisSpacing: compact ? 3 : 7,
                      crossAxisSpacing: compact ? 3 : 7,
                      childAspectRatio: compact ? 0.88 : 1.15,
                    ),
                    itemBuilder: (context, index) {
                      final day = index - leadingDays + 1;
                      if (day < 1 || day > daysInMonth) {
                        return const SizedBox.shrink();
                      }
                      final date = DateTime(
                        _visibleCalendarMonth.year,
                        _visibleCalendarMonth.month,
                        day,
                      );
                      final hasTasks = _tasks.any((task) {
                        final deadline = DateTime.tryParse(task.deadline);
                        return deadline != null && _dateOnly(deadline) == date;
                      });
                      final isSelected =
                          _dateOnly(_selectedCalendarDate) == date;
                      final isToday = _dateOnly(DateTime.now()) == date;
                      return InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: () =>
                            setState(() => _selectedCalendarDate = date),
                        child: Container(
                          decoration: BoxDecoration(
                            color: isSelected
                                ? _blue
                                : isToday
                                ? const Color(0xFF1C3555)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(10),
                            border: isToday && !isSelected
                                ? Border.all(
                                    color: _blue.withValues(alpha: 0.35),
                                  )
                                : null,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                '$day',
                                style: TextStyle(
                                  color: isSelected ? Colors.white : _text,
                                  fontWeight: isSelected || isToday
                                      ? FontWeight.w800
                                      : FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Container(
                                width: 5,
                                height: 5,
                                decoration: BoxDecoration(
                                  color: hasTasks
                                      ? (isSelected ? Colors.white : _blue)
                                      : Colors.transparent,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  const Row(
                    children: [
                      Icon(Icons.circle, size: 8, color: _blue),
                      SizedBox(width: 6),
                      Text(
                        'Ada deadline tugas',
                        style: TextStyle(color: _muted, fontSize: 12),
                      ),
                      SizedBox(width: 16),
                      Icon(Icons.circle, size: 8, color: Color(0xFF1C3555)),
                      SizedBox(width: 6),
                      Text(
                        'Hari ini',
                        style: TextStyle(color: _muted, fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Agenda ${_formatCalendarDate(_selectedCalendarDate)}',
                    style: const TextStyle(
                      color: _text,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  '${selectedTasks.length} tugas',
                  style: const TextStyle(color: _muted, fontSize: 12),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (selectedTasks.isEmpty)
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: _surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFF344155)),
                ),
                child: const Column(
                  children: [
                    Icon(
                      Icons.event_available_outlined,
                      size: 34,
                      color: _muted,
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Tidak ada agenda pada tanggal ini.',
                      style: TextStyle(color: _muted),
                    ),
                  ],
                ),
              )
            else
              for (final task in selectedTasks) _calendarTaskCard(task),
          ],
        );
      },
    );
  }

  Widget _calendarTaskCard(StudyTask task) {
    final isDone = task.status == TaskStatus.selesai;
    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF344155)),
      ),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 48,
            decoration: BoxDecoration(
              color: isDone ? const Color(0xFF3B9560) : _blue,
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task.title,
                  style: const TextStyle(
                    color: _text,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  task.course,
                  style: const TextStyle(color: _muted, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            task.status.label,
            style: TextStyle(
              color: isDone ? const Color(0xFF27834A) : _blue,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _studentNotifications() {
    final now = _dateOnly(DateTime.now());

    final notifications =
        <
          ({
            StudyTask task,
            String title,
            String message,
            IconData icon,
            Color color,
            int order,
          })
        >[];

    for (final task in _tasks) {
      final deadline = DateTime.tryParse(task.deadline);
      if (deadline == null) continue;

      final due = _dateOnly(deadline);

      if (task.status == TaskStatus.selesai) {
        notifications.add((
          task: task,
          title: 'Tugas selesai',
          message: '${task.title} telah ditandai selesai.',
          icon: Icons.check_circle_outline,
          color: const Color(0xFF27834A),
          order: 3,
        ));
      } else if (due.isBefore(now)) {
        notifications.add((
          task: task,
          title: 'Deadline terlewat',
          message:
              '${task.title} melewati tenggat ${_formatCalendarDate(due)}.',
          icon: Icons.warning_amber_rounded,
          color: _red,
          order: 0,
        ));
      } else if (due == now) {
        notifications.add((
          task: task,
          title: 'Deadline hari ini',
          message: '${task.title} harus dikumpulkan hari ini.',
          icon: Icons.alarm,
          color: const Color(0xFFB7791F),
          order: 1,
        ));
      } else {
        notifications.add((
          task: task,
          title: 'Tugas mendatang',
          message: '${task.title} • tenggat ${_formatCalendarDate(due)}.',
          icon: Icons.event_note_outlined,
          color: _blue,
          order: 2,
        ));
      }
    }

    notifications.sort((a, b) {
      final byType = a.order.compareTo(b.order);
      if (byType != 0) return byType;
      return a.task.deadline.compareTo(b.task.deadline);
    });

    return ListView(
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: const Color(0xFF1C3555),
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Row(
            children: [
              Icon(Icons.notifications_active_outlined, color: _blue, size: 28),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Pusat Notifikasi',
                      style: TextStyle(
                        color: _text,
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Pengingat dan informasi penting aktivitas belajarmu.',
                      style: TextStyle(
                        color: _muted,
                        fontSize: 12,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 18),

        // Notifikasi dari server
        for (final item in _serverNotifications)
          Container(
            margin: const EdgeInsets.only(bottom: 9),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: _surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFF344155)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.notifications_active_outlined, color: _blue),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item['title']?.toString() ?? 'Notifikasi',
                        style: const TextStyle(
                          color: _text,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item['message']?.toString() ?? '',
                        style: const TextStyle(color: _muted, fontSize: 12),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        item['created_at']?.toString() ?? '',
                        style: const TextStyle(color: _muted, fontSize: 10),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

        // Pesan jika belum ada notifikasi
        if (notifications.isEmpty && _serverNotifications.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 48),
            child: Column(
              children: [
                Icon(Icons.notifications_off_outlined, size: 42, color: _muted),
                SizedBox(height: 10),
                Text('Belum ada notifikasi.', style: TextStyle(color: _muted)),
                SizedBox(height: 4),
                Text(
                  'Informasi tugas akan muncul di sini.',
                  style: TextStyle(color: _muted, fontSize: 12),
                ),
              ],
            ),
          ),

        // Notifikasi berdasarkan deadline dan status tugas
        if (notifications.isNotEmpty) ...[
          Text(
            '${notifications.length} informasi untuk diperhatikan',
            style: const TextStyle(color: _text, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),

          for (final item in notifications)
            Container(
              margin: const EdgeInsets.only(bottom: 9),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: _surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF344155)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: item.color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Icon(item.icon, color: item.color, size: 21),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.title,
                          style: const TextStyle(
                            color: _text,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item.message,
                          style: const TextStyle(
                            color: _muted,
                            fontSize: 12,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          item.task.course,
                          style: const TextStyle(
                            color: _blue,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ],
    );
  }

  Future<void> _createClass() async {
    final course = TextEditingController();
    final className = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Buat mata kuliah dan kelas'),
        content: SizedBox(
          width: 420,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: course,
                decoration: const InputDecoration(
                  labelText: 'Nama mata kuliah',
                  hintText: 'Contoh: Pemrograman Web',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: className,
                decoration: const InputDecoration(
                  labelText: 'Nama kelas',
                  hintText: 'Contoh: TI-2A',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Buat kelas'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    if (course.text.trim().isEmpty || className.text.trim().isEmpty) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Nama mata kuliah dan kelas wajib diisi.'),
          ),
        );
      return;
    }
    try {
      await _classroom.createClass(
        lecturerId: widget.user.id,
        courseName: course.text.trim(),
        className: className.text.trim(),
      );
      await _load();
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Kelas berhasil dibuat. Kode kelas sudah tersedia.'),
          ),
        );
    } catch (e) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
    }
  }

  Future<void> _joinClass() async {
    final code = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Gabung ke kelas'),
        content: SizedBox(
          width: 400,
          child: TextField(
            controller: code,
            textCapitalization: TextCapitalization.characters,
            decoration: const InputDecoration(
              labelText: 'Kode kelas',
              hintText: 'Contoh: WEB2A26',
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Gabung'),
          ),
        ],
      ),
    );
    if (ok != true || code.text.trim().isEmpty) return;
    try {
      await _classroom.joinClass(
        studentId: widget.user.id,
        classCode: code.text.trim(),
      );
      await _load();
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Berhasil bergabung ke kelas.')),
        );
    } catch (e) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
    }
  }

  Future<void> _showClassMembers(Map<String, dynamic> classroom) async {
    Future<List<Map<String, dynamic>>> fetchMembers() =>
        _classroom.fetchClassMembers(
          lecturerId: widget.user.id,
          classId: classroom['id'].toString(),
        );

    try {
      var members = await fetchMembers();
      if (!mounted) return;
      var refreshing = false;
      String? refreshError;
      await showDialog<void>(
        context: context,
        builder: (ctx) => StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            Future<void> refreshMembers() async {
              if (refreshing || !dialogContext.mounted) return;
              setDialogState(() {
                refreshing = true;
                refreshError = null;
              });
              try {
                final updated = await fetchMembers();
                if (!dialogContext.mounted) return;
                setDialogState(() => members = updated);
                // Jumlah mahasiswa di halaman kelas ikut diperbarui.
                await _load();
              } catch (e) {
                if (dialogContext.mounted) {
                  setDialogState(() => refreshError =
                      'Gagal memperbarui daftar: ${e.toString().replaceFirst('Exception: ', '')}');
                }
              } finally {
                if (dialogContext.mounted) {
                  setDialogState(() => refreshing = false);
                }
              }
            }

            return AlertDialog(
              title: Text('Mahasiswa • ${classroom['class_name']}'),
              content: SizedBox(
                width: 520,
                height: 400,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (refreshError != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(refreshError!, style: const TextStyle(color: _red)),
                      ),
                    Expanded(
                      child: members.isEmpty
                          ? const Center(
                              child: Text('Belum ada mahasiswa yang bergabung.'),
                            )
                          : ListView.builder(
                              itemCount: members.length,
                              itemBuilder: (_, index) {
                                final member = members[index];
                                return ListTile(
                                  leading: const CircleAvatar(
                                    child: Icon(Icons.person_outline),
                                  ),
                                  title: Text(member['name']?.toString() ?? '-'),
                                  subtitle: Text(
                                    '${member['identity_number'] ?? '-'} • ${member['prodi'] ?? '-'}',
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton.icon(
                  onPressed: refreshing ? null : refreshMembers,
                  icon: _refreshIcon(refreshing),
                  label: const Text('Refresh'),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Tutup'),
                ),
              ],
            );
          },
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
      }
    }
  }

  Widget _studentCourses() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Expanded(
              child: Text(
                'Kelas yang kamu ikuti',
                style: TextStyle(
                  color: _text,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            FilledButton.icon(
              onPressed: _joinClass,
              icon: const Icon(Icons.add),
              label: const Text('Gabung kelas'),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Expanded(
          child: _classes.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.menu_book_outlined, size: 44, color: _muted),
                      SizedBox(height: 10),
                      Text(
                        'Belum ada mata kuliah yang diikuti.',
                        style: TextStyle(color: _muted),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Masukkan kode kelas dari dosen untuk bergabung.',
                        style: TextStyle(color: _muted, fontSize: 12),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  itemCount: _classes.length,
                  itemBuilder: (context, index) {
                    final c = _classes[index];
                    return Card(
                      child: ListTile(
                        leading: const CircleAvatar(
                          child: Icon(Icons.menu_book_outlined),
                        ),
                        title: Text('${c['course_name']}'),
                        subtitle: Text(
                          'Kelas ${c['class_name']} • Dosen: ${c['lecturer_name']}\n${c['member_count']} mahasiswa terdaftar',
                        ),
                        isThreeLine: true,
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _lecturerDashboard() {
    final totalClasses = _classes.length;
    final totalTasks = _tasks.length;

    final upcomingTasks = [..._tasks]
      ..sort((a, b) {
        final dateA = DateTime.tryParse(a.deadline) ?? DateTime(9999);
        final dateB = DateTime.tryParse(b.deadline) ?? DateTime(9999);
        return dateA.compareTo(dateB);
      });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Dashboard Dosen',
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.bold,
            color: _text,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Ringkasan aktivitas perkuliahan dan pengelolaan kelas Anda.',
          style: TextStyle(color: _muted),
        ),
        const SizedBox(height: 22),

        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth >= 850
                ? 4
                : constraints.maxWidth >= 450
                ? 2
                : 1;

            final spacing = 12.0;
            final cardWidth =
                (constraints.maxWidth - (spacing * (columns - 1))) / columns;

            return Wrap(
              spacing: spacing,
              runSpacing: spacing,
              children: [
                SizedBox(
                  width: cardWidth,
                  child: _stat(
                    'Mata Kuliah & Kelas',
                    '$totalClasses',
                    Icons.menu_book_outlined,
                  ),
                ),
                SizedBox(
                  width: cardWidth,
                  child: _stat(
                    'Total Tugas',
                    '$totalTasks',
                    Icons.assignment_outlined,
                  ),
                ),
                SizedBox(
                  width: cardWidth,
                  child: _stat(
                    'Tugas Prioritas Tinggi',
                    '${_tasks.where((t) => t.priority == TaskPriority.tinggi).length}',
                    Icons.priority_high,
                  ),
                ),
                SizedBox(
                  width: cardWidth,
                  child: _stat(
                    'Tugas Mendatang',
                    '${_tasks.where((t) {
                      final deadline = DateTime.tryParse(t.deadline);
                      return deadline != null && deadline.isAfter(DateTime.now());
                    }).length}',
                    Icons.calendar_today_outlined,
                  ),
                ),
              ],
            );
          },
        ),

        const SizedBox(height: 28),

        const Text(
          'Aktivitas Tugas Terbaru',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: _text,
          ),
        ),
        const SizedBox(height: 12),

        Expanded(
          child: upcomingTasks.isEmpty
              ? const Center(
                  child: Text(
                    'Belum ada tugas perkuliahan.',
                    style: TextStyle(color: _muted),
                  ),
                )
              : ListView.builder(
                  itemCount: upcomingTasks.length > 5
                      ? 5
                      : upcomingTasks.length,
                  itemBuilder: (context, index) {
                    final task = upcomingTasks[index];

                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        leading: const CircleAvatar(
                          child: Icon(Icons.assignment_outlined),
                        ),
                        title: Text(
                          task.title,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          '${task.course} • Deadline: ${task.deadline}',
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => _taskInfo(task),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _lecturerAssignmentsView() {
    final tasks = [..._tasks]
      ..sort((a, b) => a.deadline.compareTo(b.deadline));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Tugas Perkuliahan',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        const Text(
          'Kelola tugas dan pantau pengumpulan dari mahasiswa.',
          style: TextStyle(color: _muted),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: tasks.isEmpty
              ? const Center(
                  child: Text(
                    'Belum ada tugas. Tekan Tambah tugas untuk memulai.',
                    style: TextStyle(color: _muted),
                  ),
                )
              : ListView.builder(
                  itemCount: tasks.length,
                  itemBuilder: (context, index) {
                    final task = tasks[index];

                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        leading: const CircleAvatar(
                          child: Icon(Icons.assignment_outlined),
                        ),
                        title: Text(
                          task.title,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(
                          '${task.course}\nDeadline: ${task.deadline} • Prioritas: ${task.priority.label}',
                        ),
                        isThreeLine: true,
                        onTap: () => _taskInfo(task),
                        trailing: IconButton(
                          tooltip: 'Lihat pengumpulan',
                          icon: const Icon(Icons.people_outline),
                          onPressed: () => _showTaskSubmissions(task),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _lecturerClassesView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Expanded(
              child: Text(
                'Mata Kuliah & Kelas',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
            ),
            FilledButton.icon(
              onPressed: _createClass,
              icon: const Icon(Icons.add),
              label: const Text('Buat kelas'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        const Text(
          'Buat kelas dan bagikan kode kepada mahasiswa agar mereka dapat bergabung.',
          style: TextStyle(color: _muted),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: _classes.isEmpty
              ? const Center(
                  child: Text(
                    'Belum ada kelas. Buat mata kuliah dan kelas pertama.',
                    style: TextStyle(color: _muted),
                  ),
                )
              : ListView.builder(
                  itemCount: _classes.length,
                  itemBuilder: (context, index) {
                    final c = _classes[index];
                    return Card(
                      child: ListTile(
                        leading: const CircleAvatar(
                          child: Icon(Icons.class_outlined),
                        ),
                        title: Text(
                          '${c['course_name']} • ${c['class_name']}',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(
                          'Kode kelas: ${c['class_code']}\n${c['member_count']} mahasiswa bergabung',
                        ),
                        isThreeLine: true,
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: 'Lihat mahasiswa',
                              icon: const Icon(Icons.people_outline),
                              onPressed: () => _showClassMembers(c),
                            ),
                            IconButton(
                              tooltip: 'Salin kode kelas',
                              icon: const Icon(Icons.copy),
                              onPressed: () async {
                                await Clipboard.setData(
                                  ClipboardData(
                                    text: c['class_code'].toString(),
                                  ),
                                );
                                if (mounted)
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Kode kelas berhasil disalin.',
                                      ),
                                    ),
                                  );
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _studentProfile() {
    return Align(
      alignment: Alignment.topLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Card(
          color: _surface,
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircleAvatar(
                  radius: 34,
                  child: Icon(Icons.school_outlined, size: 34),
                ),
                const SizedBox(height: 14),
                Text(
                  widget.user.name,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 18),
                _profileLine('Username / NIM', widget.user.username),
                _profileLine('Program studi', widget.user.prodi ?? '-'),
                _profileLine('Peran', widget.user.role.label),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _profileLine(String label, String value) {
    return ListTile(
      dense: true,
      title: Text(label, style: const TextStyle(color: _muted)),
      subtitle: Text(value, style: const TextStyle(color: _text)),
    );
  }

  Widget _studentTaskCard(StudyTask task) {
    final color = task.isSubmitted
        ? const Color(0xFF16A36A)
        : task.status == TaskStatus.dikerjakan
        ? const Color(0xFFD97706)
        : const Color(0xFF64748B);
    return Card(
      color: _surface,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        side: const BorderSide(color: Color(0xFF344155)),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: color.withOpacity(.12),
                  child: Icon(Icons.assignment_outlined, color: color, size: 20),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(task.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 4),
                      Text(task.course, style: const TextStyle(color: _muted, fontSize: 12)),
                      Text('Deadline: ${task.deadline}', style: const TextStyle(color: _muted, fontSize: 12)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 5,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Chip(
                  label: Text(task.isSubmitted ? 'Dikumpulkan' : task.status.label),
                  visualDensity: VisualDensity.compact,
                  backgroundColor: color.withOpacity(.12),
                  side: BorderSide.none,
                ),
                if (!task.isSubmitted && task.canSubmit)
                  PopupMenuButton<TaskStatus>(
                    tooltip: 'Ubah progres',
                    onSelected: (status) => _changeStatus(task, status),
                    itemBuilder: (_) => [TaskStatus.belum, TaskStatus.dikerjakan]
                        .map((status) => PopupMenuItem(value: status, child: Text(status.label)))
                        .toList(),
                    icon: const Icon(Icons.more_vert),
                  ),
                if (task.grade != null) Chip(label: Text('Nilai: ${task.grade}')),
              ],
            ),
            if (task.attachmentName != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text('File: ${task.attachmentName}', maxLines: 2, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: _muted, fontSize: 12)),
              ),
            if (!task.canSubmit && !task.isSubmitted)
              const Padding(
                padding: EdgeInsets.only(top: 5),
                child: Text('Deadline telah lewat', style: TextStyle(color: Colors.orange)),
              ),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: task.canSubmit || task.isSubmitted ? () => _submitTask(task) : null,
              icon: Icon(task.isSubmitted ? Icons.visibility_outlined : Icons.upload_file),
              label: Text(task.isSubmitted ? 'Lihat pengumpulan' : 'Upload Tugas'),
            ),
          ],
        ),
      ),
    );
  }

  Icon _navIcon(String title) => Icon(
    title == 'Pengguna'
        ? Icons.people_outline
        : title.contains('Kanban')
        ? Icons.view_kanban
        : Icons.dashboard_outlined,
  );

  Widget _tasksView(List<StudyTask> tasks, UserRole role) {
    final completed = tasks.where((t) => t.status == TaskStatus.selesai).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          role == UserRole.admin
              ? 'Panel Admin'
              : role == UserRole.dosen
              ? 'Dashboard Dosen'
              : 'Dashboard Mahasiswa',
          style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 6),
        Text(
          role == UserRole.admin
              ? 'Kelola akun dan pantau tugas di StudyPlan.'
              : role == UserRole.dosen
              ? 'Buat dan pantau tugas perkuliahan.'
              : 'Lihat tugas kuliah dan perbarui progres pengerjaan.',
        ),
        const SizedBox(height: 18),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _stat('Total tugas', '${tasks.length}', Icons.assignment),
            _stat(
              'Belum dikerjakan',
              '${tasks.where((t) => t.status == TaskStatus.belum).length}',
              Icons.pending_actions,
            ),
            _stat(
              'Sedang dikerjakan',
              '${tasks.where((t) => t.status == TaskStatus.dikerjakan).length}',
              Icons.timelapse,
            ),
            _stat('Selesai', '$completed', Icons.task_alt),
          ],
        ),
        const SizedBox(height: 22),
        const Text(
          'Daftar tugas',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        Expanded(
          child: tasks.isEmpty
              ? const Center(child: Text('Belum ada tugas.'))
              : ListView.builder(
                  itemCount: tasks.length,
                  itemBuilder: (_, i) {
                    final task = tasks[i];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        isThreeLine: true,
                        leading: CircleAvatar(
                          backgroundColor: task.priority == TaskPriority.tinggi
                              ? Colors.red.shade100
                              : task.priority == TaskPriority.sedang
                              ? Colors.orange.shade100
                              : Colors.green.shade100,
                          child: const Icon(Icons.assignment_outlined),
                        ),
                        title: Text(
                          task.title,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          '${task.course} • Deadline: ${task.deadline}\n${task.status.label} • Prioritas ${task.priority.label}',
                        ),
                        trailing: role == UserRole.mahasiswa
                            ? PopupMenuButton<TaskStatus>(
                                tooltip: 'Ubah status',
                                onSelected: (s) => _changeStatus(task, s),
                                itemBuilder: (_) => TaskStatus.values
                                    .map(
                                      (s) => PopupMenuItem(
                                        value: s,
                                        child: Text(s.label),
                                      ),
                                    )
                                    .toList(),
                              )
                            : const Icon(Icons.chevron_right),
                        onTap: role == UserRole.mahasiswa
                            ? null
                            : () => _taskInfo(task),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _stat(String label, String value, IconData icon) {
    return SizedBox(
      width: 180,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(icon, color: _blue, size: 28),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(label),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _taskInfo(StudyTask task) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(task.title),
        content: Text(
          'Mata kuliah/kelas: ${task.course}\nDosen: ${task.lecturer}\nDeadline: ${task.deadline}\nPrioritas: ${task.priority.label}\n\n${task.description}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Tutup'),
          ),
          if (widget.user.role == UserRole.dosen)
            FilledButton.icon(
              onPressed: () {
                Navigator.pop(dialogContext);
                _showTaskSubmissions(task);
              },
              icon: const Icon(Icons.people_outline),
              label: const Text('Lihat pengumpulan'),
            ),
        ],
      ),
    );
  }

  Future<void> _downloadAssignmentFile(StudyTask task, String studentId, String name) async {
    final bytes = await _classroom.downloadSubmission(
      taskId: task.id,
      studentId: studentId,
    );
    await FilePicker.platform.saveFile(
      dialogTitle: 'Simpan file tugas',
      fileName: name,
      bytes: bytes,
    );
  }

  Future<void> _submitTask(StudyTask task) async {
    if (widget.user.role != UserRole.mahasiswa) return;
    final ok = await showDialog<bool>(
      barrierDismissible: false,
      context: context,
      builder: (_) => TaskSubmissionDialog(
        task: task,
        onSubmit: (draft) => _classroom.submitTask(
          studentId: widget.user.id,
          taskId: task.id,
          submissionText: draft.text,
          fileBytes: draft.bytes,
          fileName: draft.name,
          removeFile: draft.removeExisting,
        ),
        onDownload: () => _downloadAssignmentFile(
          task,
          widget.user.id,
          task.attachmentName ?? 'tugas',
        ),
      ),
    );
    if (ok != true || !mounted) return;
    await _load();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tugas berhasil dikumpulkan.')),
      );
    }
  }

  Future<void> _showTaskSubmissions(StudyTask task) async {
    try {
      var submissions = await _classroom.fetchSubmissions(
        lecturerId: widget.user.id,
        taskId: task.id,
      );
      if (!mounted) return;
      var busy = false;
      String? refreshError;

      await showDialog<void>(
        context: context,
        builder: (ctx) => StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            Future<void> reloadSubmissions() async {
              final updated = await _classroom.fetchSubmissions(
                lecturerId: widget.user.id,
                taskId: task.id,
              );
              if (dialogContext.mounted) {
                setDialogState(() => submissions = updated);
              }
            }

            Future<void> runUpdate(Future<void> Function() action) async {
              if (busy || !dialogContext.mounted) return;
              setDialogState(() {
                busy = true;
                refreshError = null;
              });
              try {
                await action();
              } catch (e) {
                if (dialogContext.mounted) {
                  setDialogState(() => refreshError =
                      'Gagal memperbarui pengumpulan: ${e.toString().replaceFirst('Exception: ', '')}');
                }
              } finally {
                if (dialogContext.mounted) {
                  setDialogState(() => busy = false);
                }
              }
            }

            return AlertDialog(
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Pengumpulan • ${task.title}'),
                  if (refreshError != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        refreshError!,
                        style: const TextStyle(fontSize: 13, color: _red),
                      ),
                    ),
                ],
              ),
              content: SizedBox(
                width: 620,
                height: 420,
                child: submissions.isEmpty
                    ? const Center(child: Text('Belum ada mahasiswa yang bergabung di kelas ini.'))
                    : ListView.separated(
                        itemCount: submissions.length,
                        separatorBuilder: (_, _) => const Divider(),
                        itemBuilder: (context, index) {
                          final item = submissions[index];
                          final text = item['submission_text']?.toString() ?? '';
                          final file = item['attachment_name']?.toString() ?? '';
                          final submitted = item['is_submitted'] == true ||
                              item['is_submitted'].toString() == '1';
                          final studentId = item['student_id'].toString();
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item['name']?.toString() ?? 'Mahasiswa',
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                                Text('Status: ${submitted ? 'Sudah dikumpulkan' : 'Belum mengumpulkan'}'),
                                if (item['submitted_at'] != null)
                                  Text('Dikirim: ${item['submitted_at']}'),
                                if (text.isNotEmpty) ...[
                                  const SizedBox(height: 6),
                                  const Text('Jawaban / tautan:'),
                                  SelectableText(text),
                                  TextButton.icon(
                                    onPressed: () async {
                                      await Clipboard.setData(ClipboardData(text: text));
                                      if (mounted) ScaffoldMessenger.of(this.context).showSnackBar(
                                        const SnackBar(content: Text('Jawaban/tautan disalin.')),
                                      );
                                    },
                                    icon: const Icon(Icons.copy),
                                    label: const Text('Salin'),
                                  ),
                                ],
                                if (file.isNotEmpty) Text('File: $file'),
                                Text('Nilai: ${item['grade'] ?? '-'}'),
                                if (item['feedback']?.toString().isNotEmpty == true)
                                  Text('Catatan: ${item['feedback']}'),
                                const SizedBox(height: 8),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 6,
                                  children: [
                                    if (file.isNotEmpty)
                                      OutlinedButton.icon(
                                        onPressed: () async {
                                          try {
                                            await _downloadAssignmentFile(task, studentId, file);
                                          } catch (e) {
                                            if (mounted) ScaffoldMessenger.of(this.context).showSnackBar(
                                              SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
                                            );
                                          }
                                        },
                                        icon: const Icon(Icons.download),
                                        label: const Text('Unduh file'),
                                      ),
                                    FilledButton.icon(
                                      onPressed: !submitted || busy
                                          ? null
                                          : () => runUpdate(() async {
                                                final changed = await _gradeStudent(task, item);
                                                if (changed && dialogContext.mounted) {
                                                  await reloadSubmissions();
                                                }
                                              }),
                                      icon: const Icon(Icons.grade_outlined),
                                      label: const Text('Beri nilai'),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
              actions: [
                TextButton.icon(
                  onPressed: busy ? null : () => runUpdate(reloadSubmissions),
                  icon: _refreshIcon(busy),
                  label: const Text('Refresh'),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Tutup'),
                ),
              ],
            );
          },
        ),
      );
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    }
  }

  Future<bool> _gradeStudent(
    StudyTask task,
    Map<String, dynamic> student,
  ) async {
    final gradeController = TextEditingController(
      text: student['grade']?.toString() ?? '',
    );
    final feedbackController = TextEditingController(
      text: student['feedback']?.toString() ?? '',
    );
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Nilai • ${student['name']}'),
        content: SizedBox(
          width: 420,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: gradeController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(labelText: 'Nilai (0–100)'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: feedbackController,
                minLines: 2,
                maxLines: 4,
                decoration: const InputDecoration(labelText: 'Catatan dosen'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Simpan nilai'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return false;
    final grade = double.tryParse(
      gradeController.text.trim().replaceAll(',', '.'),
    );
    if (grade == null || !grade.isFinite || grade < 0 || grade > 100) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Nilai harus antara 0 sampai 100.')),
        );
      return false;
    }
    try {
      await _classroom.gradeSubmission(
        lecturerId: widget.user.id,
        taskId: task.id,
        studentId: student['student_id'].toString(),
        grade: grade,
        feedback: feedbackController.text.trim(),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Nilai berhasil disimpan.')),
        );
      }
      return true;
    } catch (e) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
      return false;
    }
  }
}
