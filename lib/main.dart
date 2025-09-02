import 'dart:io' show Platform;
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'dart:async';
import 'package:flutter/services.dart';

void main() => runApp(const KaptanChatApp());

class KaptanChatApp extends StatelessWidget {
  const KaptanChatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kaptan Chat',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color(0xFF0055A4),
        scaffoldBackgroundColor: const Color(0xFFF6F8FA),
        useMaterial3: false,
      ),
      initialRoute: '/',
      routes: {
        '/': (_) => const SplashScreen(),
        '/login': (_) => const LoginScreen(),
      },
    );
  }
}

/* =============== SPLASH (Dalga + Dönen Dümen) =============== */
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _spin, _pulse, _waveCtrl;
  late Animation<double> _scale, _fade;
  double _waveT = 0.0;

  @override
  void initState() {
    super.initState();
    _spin = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900))
      ..repeat();
    _pulse = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1200))
      ..repeat(reverse: true);
    _scale = Tween(begin: 0.92, end: 1.06)
        .animate(CurvedAnimation(parent: _pulse, curve: Curves.easeInOut));
    _fade = Tween(begin: 0.7, end: 1.0)
        .animate(CurvedAnimation(parent: _pulse, curve: Curves.easeInOut));

    _waveCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1800))
      ..addListener(() => setState(() => _waveT += 0.03))
      ..repeat();

    Future.delayed(const Duration(milliseconds: 2600), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(_slideFade(const LoginScreen()));
    });
  }

  PageRouteBuilder _slideFade(Widget page) => PageRouteBuilder(
        pageBuilder: (_, __, ___) => page,
        transitionDuration: const Duration(milliseconds: 420),
        transitionsBuilder: (_, anim, __, child) {
          final offset =
              Tween<Offset>(begin: const Offset(0, 0.06), end: Offset.zero)
                  .chain(CurveTween(curve: Curves.easeOutCubic))
                  .animate(anim);
          final fade = CurvedAnimation(parent: anim, curve: Curves.easeOut);
          return SlideTransition(
              position: offset,
              child: FadeTransition(opacity: fade, child: child));
        },
      );

  @override
  void dispose() {
    _spin.dispose();
    _pulse.dispose();
    _waveCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(children: [
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF003D82), Color(0xFF0055A4)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),
        Positioned.fill(
          child: CustomPaint(
            painter: _WavePainter(
              t: _waveT,
              color: Colors.white.withValues(alpha: 0.10),
              amp: 14,
              waveLen: 1.6,
            ),
          ),
        ),
        Positioned.fill(
          child: CustomPaint(
            painter: _WavePainter(
              t: _waveT * 0.9 + 2.0,
              color: Colors.white.withValues(alpha: 0.06),
              amp: 20,
              waveLen: 2.2,
            ),
          ),
        ),
        Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedBuilder(
                animation: _pulse,
                builder: (context, _) => Opacity(
                  opacity: _fade.value,
                  child: Transform.scale(
                    scale: _scale.value,
                    child: RotationTransition(
                      turns: _spin,
                      child: Image.asset('assets/images/dumen.png', width: 160),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              FadeTransition(
                opacity: _fade,
                child: const Text(
                  'KAPTAN CHAT',
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 2,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ]),
    );
  }
}

class _WavePainter extends CustomPainter {
  final double t;
  final Color color;
  final double amp;
  final double waveLen;
  _WavePainter(
      {required this.t,
      required this.color,
      this.amp = 12,
      this.waveLen = 2.0});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.fill
      ..color = color;
    final path = Path();
    final baseY = size.height * 0.82;

    path.moveTo(0, baseY);
    for (double x = 0; x <= size.width; x++) {
      final y =
          baseY + math.sin((x / size.width) * math.pi * 2 * waveLen + t) * amp;
      path.lineTo(x, y);
    }
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _WavePainter old) =>
      old.t != t ||
      old.color != color ||
      old.amp != amp ||
      old.waveLen != waveLen;
}

/* ====================== PLATFORM POPUP HELPER ====================== */
Future<void> _platformPopup(BuildContext context, String message,
    {String title = 'Bilgi'}) async {
  if (Platform.isIOS) {
    return showCupertinoDialog<void>(
      context: context,
      builder: (_) => CupertinoAlertDialog(
        title: Text(title),
        content: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(message),
        ),
        actions: [
          CupertinoDialogAction(
            isDefaultAction: true,
            onPressed: () => Navigator.pop(context),
            child: const Text('Tamam'),
          ),
        ],
      ),
    );
  } else {
    return showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Tamam')),
        ],
      ),
    );
  }
}

/* =============== LOGIN (Modern Kart — LOGOSUZ) =============== */
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final tcknCtrl = TextEditingController();
  final passCtrl = TextEditingController();
  bool _obscure = true;

  void _simulateLogin() async {
    if (tcknCtrl.text.trim().length != 11) {
      await _platformPopup(context, 'TC Kimlik No 11 haneli olmalı.');
      return;
    }
    if (passCtrl.text.isEmpty) {
      await _platformPopup(context, 'Lütfen şifre girin.');
      return;
    }
    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      _slideFade(const MobilDenizScreen()),
    );
  }

  PageRouteBuilder _slideFade(Widget page) => PageRouteBuilder(
        pageBuilder: (_, __, ___) => page,
        transitionDuration: const Duration(milliseconds: 360),
        transitionsBuilder: (_, anim, __, child) {
          final offset =
              Tween<Offset>(begin: const Offset(0, 0.06), end: Offset.zero)
                  .chain(CurveTween(curve: Curves.easeOutCubic))
                  .animate(anim);
          final fade = CurvedAnimation(parent: anim, curve: Curves.easeOut);
          return SlideTransition(
              position: offset,
              child: FadeTransition(opacity: fade, child: child));
        },
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0055A4),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const Text(
                  'KAPTAN CHAT',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 2,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 24),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.12),
                        blurRadius: 16,
                        offset: const Offset(0, 8),
                      )
                    ],
                  ),
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      TextField(
                        controller: tcknCtrl,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(
                              11), // max 11 karakter
                        ],
                        enableInteractiveSelection: true,
                        enableSuggestions: false,
                        autocorrect: false,
                        decoration: InputDecoration(
                          labelText: 'TC Kimlik No',
                          counterText: '',
                          prefixIcon: const Icon(Icons.badge_outlined),
                          filled: true,
                          fillColor: const Color(0xFFF6F8FA),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: passCtrl,
                        obscureText: _obscure,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _simulateLogin(),
                        enableIMEPersonalizedLearning: true,
                        decoration: InputDecoration(
                          labelText: 'Şifre',
                          prefixIcon: const Icon(Icons.lock_outline),
                          suffixIcon: IconButton(
                            icon: Icon(_obscure
                                ? Icons.visibility_off
                                : Icons.visibility),
                            onPressed: () =>
                                setState(() => _obscure = !_obscure),
                          ),
                          filled: true,
                          fillColor: const Color(0xFFF6F8FA),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.login),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF0055A4),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14)),
                            elevation: 2,
                          ),
                          onPressed: _simulateLogin,
                          label: const Text('Giriş Yap'),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Image.asset('assets/images/giris.png', width: 220),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/* ====================== MOBİLDENİZ EKRANI ===================== */
class MobilDenizScreen extends StatefulWidget {
  const MobilDenizScreen({super.key});

  @override
  State<MobilDenizScreen> createState() => _MobilDenizScreenState();
}

class _MobilDenizScreenState extends State<MobilDenizScreen> {
  @override
  void initState() {
    super.initState();
    // Status bar'ı lacivert yapıyoruz
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            _buildHeader(),
            _buildContent(),
            _buildBottomNavigation(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF1E3A8A),
            Color(0xFF2563EB),
          ],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              _buildTopNavigation(),
              const SizedBox(height: 24),
              _buildTabNavigation(),
              const SizedBox(height: 24),
              _buildAccountInfo(),
              const SizedBox(height: 16),
              _buildBalance(),
              const SizedBox(height: 24),
              _buildActionButtons(),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopNavigation() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            InkWell(
              onTap: () {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                );
              },
              child: Transform.rotate(
                angle: 3.14159, // 180 derece (radyan cinsinden)
                child: const Icon(
                  Icons.logout,
                  size: 20,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              width: 130,
              height: 40,
              child: Image.asset(
                'assets/images/DenizBank.png',
                fit: BoxFit.contain,
              ),
            ),
          ],
        ),
        Row(
          children: [
            InkWell(
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const ChatScreen(
                      userName: 'User',
                      startListening: false,
                    ),
                  ),
                );
              },
              child:
                  Image.asset('assets/images/dumen.png', width: 35, height: 35),
            ),
            const SizedBox(width: 12),
            const Icon(Icons.notifications_outlined,
                color: Colors.white, size: 20),
          ],
        ),
      ],
    );
  }

  Widget _buildTabNavigation() {
    return Row(
      children: [
        Column(
          children: [
            const Text(
              'HESAPLAR',
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 4),
            Container(
              width: 64,
              height: 2,
              color: Colors.white,
            ),
          ],
        ),
        const SizedBox(width: 32),
        const Text(
          'KARTLAR',
          style: TextStyle(
            color: Colors.white70,
            fontSize: 14,
            fontWeight: FontWeight.w400,
          ),
        ),
        const SizedBox(width: 32),
        const Text(
          'FİNANSAL ÖZET',
          style: TextStyle(
            color: Colors.white70,
            fontSize: 14,
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );
  }

  Widget _buildAccountInfo() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'User',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                '11111111 - 351 / Maltepe',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const Row(
            children: [
              Icon(Icons.keyboard_arrow_down, color: Colors.white, size: 20),
              SizedBox(width: 8),
              Icon(Icons.visibility, color: Colors.white, size: 20),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBalance() {
    return const Column(
      children: [
        Text(
          'Kullanılabilir Bakiye',
          style: TextStyle(
            color: Colors.white70,
            fontSize: 14,
          ),
        ),
        SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '0,00 TL',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(width: 8),
            Icon(Icons.keyboard_arrow_down, color: Colors.white, size: 20),
          ],
        ),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _buildActionButton(Icons.send, 'Para\nGönder'),
        _buildActionButton(Icons.credit_card, 'Fatura\nÖde'),
        _buildActionButton(Icons.qr_code, 'QR\nİşlemleri'),
        _buildActionButton(Icons.share, 'IBAN\nPaylaş'),
      ],
    );
  }

  Widget _buildActionButton(IconData icon, String label) {
    return Column(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            color: Colors.white,
            size: 24,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildContent() {
    return Expanded(
      child: Container(
        color: const Color(0xFFF9FAFB),
        child: const Center(
          child: Padding(
            padding: EdgeInsets.all(16.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: Color(0xFF1E3A8A),
                  child: Icon(
                    Icons.pause,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                SizedBox(height: 16),
                SizedBox(
                  width: 256,
                  child: Column(
                    children: [
                      Text(
                        'Bu ürüne ait herhangi bir işleminiz bulunmamaktadır.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Color(0xFF6B7280),
                          fontSize: 16,
                        ),
                      ),
                      SizedBox(height: 16),
                      Text(
                        'Hesabın Tüm Hareketlerini Görüntüle',
                        style: TextStyle(
                          color: Color(0xFF1E3A8A),
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomNavigation() {
    return Container(
      color: Colors.white,
      child: Column(
        children: [
          Container(
            height: 1,
            color: const Color(0xFFE5E7EB),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildBottomNavItem(Icons.home, 'Ana Sayfa', true),
                _buildBottomNavItem(Icons.description, 'Başvurular', false),
                _buildMenuButton(),
                _buildBottomNavItem(Icons.send, 'Para Gönder', false),
                _buildBottomNavItem(Icons.credit_card, 'Ödeme Yap', false),
              ],
            ),
          ),
          Container(
            margin: const EdgeInsets.only(top: 8, bottom: 8),
            width: 128,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[800],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNavItem(IconData icon, String label, bool isActive) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          color: isActive ? const Color(0xFF1E3A8A) : const Color(0xFF9CA3AF),
          size: 24,
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            color: isActive ? const Color(0xFF1E3A8A) : const Color(0xFF9CA3AF),
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildMenuButton() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: const BoxDecoration(
            color: Color(0xFFEF4444),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.apps,
            color: Colors.white,
            size: 20,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: const Color(0xFFEF4444),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Text(
            'MENÜ',
            style: TextStyle(
              color: Colors.white,
              fontSize: 12,
            ),
          ),
        ),
      ],
    );
  }
}

/* =============== CHAT =============== */
class ChatScreen extends StatefulWidget {
  final String userName;
  final bool startListening;
  const ChatScreen(
      {super.key, required this.userName, required this.startListening});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _Msg {
  final String text;
  final bool isUser;
  final bool isTyping; // asistan yazıyor animasyonu
  final DateTime time;

  _Msg({
    required this.text,
    required this.isUser,
    this.isTyping = false,
    DateTime? time,
  }) : time = time ?? DateTime.now();
}

class _ChatScreenState extends State<ChatScreen> with TickerProviderStateMixin {
  final List<_Msg> _messages = [];
  final _controller = TextEditingController();
  final _scroll = ScrollController();

  // ***** Zıplamayı DURDURAN mantık *****
  bool _stickToBottom = true; // sadece en alttayken yapış

  late stt.SpeechToText _speech;
  bool _isListening = false;

  bool _isSending = false;

  DateTime? _firstUserMessageTime;

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();

    // Kullanıcı en alt civarında mı? -> sadece o zaman yapış
    _scroll.addListener(() {
      if (!_scroll.hasClients) return;
      final distanceFromBottom =
          _scroll.position.maxScrollExtent - _scroll.position.pixels;
      // 48px’ten daha yakınsa “en altta” say
      _stickToBottom = distanceFromBottom <= 48.0;
    });

    if (widget.startListening) {
      Future.delayed(const Duration(milliseconds: 400), _toggleListen);
    }
  }

  void _toggleListen() async {
    if (!_isListening) {
      final available = await _speech.initialize(
        onStatus: (s) => debugPrint('speech status: $s'),
        onError: (e) => debugPrint('speech error: $e'),
      );
      if (available) {
        setState(() => _isListening = true);
        _speech.listen(
          localeId: "tr_TR",
          partialResults: true,
          listenMode: stt.ListenMode.dictation,
          onResult: (r) {
            _controller.text = r.recognizedWords;
            _controller.selection = TextSelection.fromPosition(
              TextPosition(offset: _controller.text.length),
            );
            if (r.finalResult && _controller.text.trim().isNotEmpty) {
              _send();
            }
          },
        );
      } else {
        await _platformPopup(context, 'Mikrofon başlatılamadı.');
      }
    } else {
      await _speech.stop();
      setState(() => _isListening = false);
    }
  }

  Future<void> _goFeedback() async {
    if (_isListening) {
      await _speech.stop();
      setState(() => _isListening = false);
    }

    if (!mounted) return;

    if (_firstUserMessageTime == null) {
      // Hiç mesaj yok → Home
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const MobilDenizScreen()),
      );
      return;
    }

    final duration = DateTime.now().difference(_firstUserMessageTime!);

    if (duration.inSeconds >= 15) {
      // 30 saniye geçmiş → Feedback
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const FeedbackScreen()),
      );
    } else {
      // 30 saniye dolmamış → Home
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const MobilDenizScreen()),
      );
    }
  }

  Future<void> _send() async {
    if (_isSending) return;

    final text = _controller.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _isSending = true;
      // mesajı hemen ekle
      _messages.add(_Msg(text: text, isUser: true));
    });

    _firstUserMessageTime ??= DateTime.now();

    _controller.clear();
    _maybeStickToBottom();

    // asistan typing simülasyonu
    final typingMsg = _Msg(text: '', isUser: false, isTyping: true);
    setState(() => _messages.add(typingMsg));
    _maybeStickToBottom();

    // async gönderme simülasyonu
    final response = await Future.delayed(
      const Duration(milliseconds: 1200),
      () => "Bunu duydum: $text",
    );

    if (!_isSending) {
      // iptal edildi, sadece typing balonunu sil
      setState(() {
        _messages.removeWhere((m) => m.isTyping);
      });
      return;
    }

    // gönderme başarılıysa typing balonunu değiştir
    final idx = _messages.indexOf(typingMsg);
    if (idx != -1) {
      setState(() {
        _messages.removeAt(idx);
        _messages.add(_Msg(text: response, isUser: false));
        _isSending = false;
      });
      _maybeStickToBottom();
    }
  }

  void _cancelSend() {
    setState(() {
      _isSending = false;
    });
  }

  // ***** En alttayken animasyonsuz yapış *****
  void _maybeStickToBottom() =>
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!_scroll.hasClients || !_stickToBottom) return;
        final max = _scroll.position.maxScrollExtent;
        try {
          _scroll.jumpTo(max); // animasyonsuz
        } catch (_) {
          // bazı edge durumlarda range hatası olursa 0ms'e yakın mini animasyon
          _scroll.animateTo(max,
              duration: const Duration(milliseconds: 1), curve: Curves.linear);
        }
      });

  String _hhmm(DateTime t) {
    final h = t.hour.toString().padLeft(2, '0');
    final m = t.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  @override
  Widget build(BuildContext context) {
    final bgApp = Theme.of(context).scaffoldBackgroundColor; // 0xFFF6F8FA
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF0055A4),
        automaticallyImplyLeading: false,
        toolbarHeight: 64,
        titleSpacing: 0,
        title: Row(
          children: [
            
            Padding(
              padding: const EdgeInsets.only(left: 12),
              child: Image.asset('assets/images/dumen.png',
                  height: 42, fit: BoxFit.contain),
            ),
            const Expanded(
              child: Center(
                child: Text(
                  'KAPTAN HEP YANINIZDA',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: InkWell(
                onTap: _goFeedback,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Icon(Icons.close, color: Colors.white),
                    SizedBox(height: 2),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      body: Container(
        color: bgApp,
        child: Column(children: [
          Expanded(
            child: ListView.builder(
              controller: _scroll,
              physics: const ClampingScrollPhysics(), // daha sabit his
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
              itemCount: _messages.length,
              itemBuilder: (_, i) {
                final m = _messages[i];
                if (m.isTyping) return const _TypingBubble();
                return _Bubble(msg: m, timeText: _hhmm(m.time));
              },
            ),
          ),
          // INPUT BAR (arka planla kesintisiz)
          Container(
            color: bgApp,
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
            child: SafeArea(
              top: false,
              bottom: true,
              child: Row(children: [
                IconButton(
                  icon: Icon(_isListening ? Icons.mic_none : Icons.mic,
                      color: const Color(0xFF0055A4)),
                  onPressed: _toggleListen,
                  tooltip: _isListening ? 'Dinlemeyi durdur' : 'Konuşarak yaz',
                ),
                Expanded(
                  child: TextField(
                    controller: _controller,
                    keyboardType: TextInputType.text,
                    textCapitalization: TextCapitalization.sentences,
                    enableSuggestions: true,
                    autocorrect: true,
                    minLines: 1,
                    maxLines: 5,
                    decoration: InputDecoration(
                      hintText: 'Mesaj yazın veya konuşun...',
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                    ),
                  ),
                ),
                _isSending
                    ? IconButton(
                        icon: Icon(Icons.pause_circle_filled_outlined,
                         size: MediaQuery.of(context).size.width * 0.07, // ekran genişliğinin %8’i
                            color: Color(0xFF0055A4)),
                        onPressed: _cancelSend,
                        tooltip: 'İptal Et',
                      )
                    : IconButton(
                        icon: const Icon(Icons.send_rounded,
                            color: Color(0xFF0055A4)),
                        onPressed: _send,
                        tooltip: 'Gönder',
                      ),
              ]),
            ),
          ),
        ]),
      ),
    );
  }
}

/* =============== Mesaj Balonu + Çift Tik =============== */
class _Bubble extends StatelessWidget {
  final _Msg msg;
  final String timeText;
  const _Bubble({super.key, required this.msg, required this.timeText});

  @override
  Widget build(BuildContext context) {
    final isUser = msg.isUser;
    final bg = isUser ? const Color(0xFF0055A4) : Colors.white;
    final fg = isUser ? Colors.white : const Color(0xFF111827);
    final align = isUser ? Alignment.centerRight : Alignment.centerLeft;
    final radius = isUser
        ? const BorderRadius.only(
            topLeft: Radius.circular(14),
            bottomLeft: Radius.circular(14),
            topRight: Radius.circular(14))
        : const BorderRadius.only(
            topLeft: Radius.circular(14),
            bottomRight: Radius.circular(14),
            topRight: Radius.circular(14));

    return Align(
      alignment: align,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.7,
        ),
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 6),
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: radius,
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 4,
                  offset: const Offset(0, 2))
            ],
          ),
          child: Column(
            crossAxisAlignment:
                isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(msg.text,
                  style: TextStyle(color: fg, fontSize: 15, height: 1.3)),
              const SizedBox(height: 6),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    timeText,
                    style: TextStyle(
                      color: isUser
                          ? Colors.white.withValues(alpha: 0.90)
                          : Colors.grey.shade600,
                      fontSize: 11,
                    ),
                  ),
                  if (isUser) ...[
                    const SizedBox(width: 6),
                    const Icon(Icons.done_all,
                        size: 16, color: Color(0xFF1DA1F2)), // mavi çift tik
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/* =============== Yazıyor… Üç Nokta Balonu =============== */
class _TypingBubble extends StatefulWidget {
  const _TypingBubble({super.key});
  @override
  State<_TypingBubble> createState() => _TypingBubbleState();
}

class _TypingBubbleState extends State<_TypingBubble>
    with SingleTickerProviderStateMixin {
  late AnimationController _c;
  @override
  void initState() {
    super.initState();
    _c = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900))
      ..repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bg = Colors.white;
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(14),
            bottomRight: Radius.circular(14),
            topRight: Radius.circular(14),
          ),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 4,
                offset: const Offset(0, 2))
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _Dot(controller: _c, offset: 0.0),
            const SizedBox(width: 4),
            _Dot(controller: _c, offset: 0.2),
            const SizedBox(width: 4),
            _Dot(controller: _c, offset: 0.4),
          ],
        ),
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  final AnimationController controller;
  final double offset; // faz kayması
  const _Dot({required this.controller, required this.offset});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (_, __) {
        final t = (controller.value + offset) % 1.0;
        final scale = 0.7 + (math.sin(t * math.pi * 2) + 1) * 0.15; // 0.7..1.0
        return Transform.scale(
          scale: scale,
          child: Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: Color(0xFF0055A4),
              shape: BoxShape.circle,
            ),
          ),
        );
      },
    );
  }
}

/* =============== FEEDBACK SCREEN (Platform popup + X buton) =============== */
class FeedbackScreen extends StatefulWidget {
  const FeedbackScreen({super.key});
  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  int _stars = 0;
  String _comment = '';

  Future<void> _submit() async {
    if (_stars == 0) {
      await _platformPopup(context, 'Lütfen yıldız seçin.');
      return;
    }
    // Backend’e gönderim noktası
    debugPrint('Yıldız: $_stars, Yorum: $_comment');

    await _platformPopup(context, 'Değerlendirmeniz kaydedildi!');
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const MobilDenizScreen()),
      (route) => false,
    );
  }

  void _exitWithoutFeedback() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const MobilDenizScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: const Color(0xFF0055A4),
        title: const Text(
          'Değerlendirme',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 16,
            letterSpacing: 0.5,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Çıkış',
            onPressed: _exitWithoutFeedback,
            icon: const Icon(Icons.close, color: Colors.white),
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 12,
                          offset: const Offset(0, 6))
                    ],
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'Sohbet deneyiminizi değerlendirir misiniz?',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 6,
                        children: List.generate(5, (i) {
                          final idx = i + 1;
                          final filled = idx <= _stars;
                          return IconButton(
                            iconSize: 32,
                            onPressed: () => setState(() => _stars = idx),
                            icon: Icon(filled ? Icons.star : Icons.star_border,
                                color: Colors.amber),
                          );
                        }),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        minLines: 2,
                        maxLines: 4,
                        keyboardType: TextInputType.text,
                        textCapitalization: TextCapitalization.sentences,
                        enableSuggestions: true,
                        autocorrect: true,
                        decoration: InputDecoration(
                          hintText: 'Eklemek istedikleriniz...',
                          hintStyle: TextStyle(color: Colors.grey.shade500),
                          filled: true,
                          fillColor: const Color(0xFFF6F8FA),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 10),
                        ),
                        onChanged: (v) => setState(() => _comment = v),
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF0055A4),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                          onPressed: _submit,
                          child: const Text('Gönder'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
