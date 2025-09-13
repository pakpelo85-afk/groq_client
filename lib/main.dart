// main.dart — Aria Assistant (Versión Profesional Mejorada)

import 'dart:convert';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:google_fonts/google_fonts.dart';

void main() => runApp(const MyApp());

class MyApp extends StatefulWidget {
  const MyApp({super.key});
  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  ThemeMode _mode = ThemeMode.dark;
  void _toggleTheme() {
    setState(() {
      _mode = _mode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    });
  }

  @override
  Widget build(BuildContext context) {
    const seed = Color(0xFF6366F1);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Aria Assistant',
      themeMode: _mode,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: seed,
        brightness: Brightness.light,
        scaffoldBackgroundColor: const Color(0xFFF1F5F9),
        textTheme: GoogleFonts.interTextTheme(ThemeData.light().textTheme),
        appBarTheme: const AppBarTheme(
          centerTitle: false,
          elevation: 0,
          scrolledUnderElevation: 0,
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: seed,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0B1220),
        textTheme: GoogleFonts.interTextTheme(ThemeData.dark().textTheme),
        appBarTheme: const AppBarTheme(
          centerTitle: false,
          elevation: 0,
          scrolledUnderElevation: 0,
        ),
      ),
      home: HomePage(onToggleTheme: _toggleTheme),
    );
  }
}

/* --------------------------- MODELOS Y HELPERS --------------------------- */
class ChatMessage {
  final String role;
  final String text;
  final DateTime ts;
  ChatMessage(this.role, this.text, this.ts);

  factory ChatMessage.fromJson(Map<String, dynamic> j) {
    final role = j['role'] as String;
    final content = (j['content'] ?? j['text']).toString();
    final ts = j['ts'];
    return ChatMessage(
      role,
      content,
      ts is num ? DateTime.fromMillisecondsSinceEpoch(ts.toInt()) : DateTime.now(),
    );
  }
}

/* ----------------------------- HOME (PÁGINA PRINCIPAL MEJORADA) ----------------------------- */
class HomePage extends StatefulWidget {
  final VoidCallback onToggleTheme;
  const HomePage({super.key, required this.onToggleTheme});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with TickerProviderStateMixin {
  late AnimationController _headerController;
  late AnimationController _cardsController;
  late Animation<double> _headerAnimation;
  late Animation<double> _cardsAnimation;

  @override
  void initState() {
    super.initState();
    _headerController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _cardsController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    _headerAnimation = CurvedAnimation(
      parent: _headerController,
      curve: Curves.easeOutCubic,
    );
    _cardsAnimation = CurvedAnimation(
      parent: _cardsController,
      curve: Curves.easeOutCubic,
    );

    _startAnimations();
  }

  void _startAnimations() {
    _headerController.forward();
    Future.delayed(const Duration(milliseconds: 300), () {
      _cardsController.forward();
    });
  }

  @override
  void dispose() {
    _headerController.dispose();
    _cardsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cs = Theme.of(context).colorScheme;
    final size = MediaQuery.of(context).size;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        toolbarHeight: 80,
        flexibleSpace: ClipRRect(
          borderRadius: const BorderRadius.only(
            bottomLeft: Radius.circular(30),
            bottomRight: Radius.circular(30),
          ),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: isDark
                      ? [
                    const Color(0xFF1E293B).withOpacity(0.95),
                    const Color(0xFF334155).withOpacity(0.9)
                  ]
                      : [
                    Colors.white.withOpacity(0.95),
                    const Color(0xFFF1F5F9).withOpacity(0.9)
                  ],
                ),
                border: Border.all(
                  color: isDark
                      ? Colors.white.withOpacity(0.1)
                      : Colors.black.withOpacity(0.05),
                  width: 1,
                ),
              ),
            ),
          ),
        ),
        title: FadeTransition(
          opacity: _headerAnimation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(-0.5, 0),
              end: Offset.zero,
            ).animate(_headerAnimation),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [cs.primary.withOpacity(0.2), cs.primary.withOpacity(0.1)],
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Image.asset(
                    'assets/icon/logo_full.png',
                    height: 32,
                    errorBuilder: (_, __, ___) => Icon(
                      Icons.psychology,
                      color: cs.primary,
                      size: 32,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Aria Assistant',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 24,
                        letterSpacing: -0.5,
                      ),
                    ),
                    Text(
                      'Tu asistente IA personal',
                      style: TextStyle(
                        fontSize: 12,
                        color: cs.onSurface.withOpacity(0.6),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        actions: [
          FadeTransition(
            opacity: _headerAnimation,
            child: Container(
              margin: const EdgeInsets.only(right: 16),
              child: IconButton(
                tooltip: 'Cambiar tema',
                onPressed: widget.onToggleTheme,
                icon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: isDark
                          ? [
                        const Color(0xFF374151).withOpacity(0.6),
                        const Color(0xFF4B5563).withOpacity(0.4)
                      ]
                          : [
                        const Color(0xFFE5E7EB).withOpacity(0.8),
                        const Color(0xFFF3F4F6).withOpacity(0.6)
                      ],
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    isDark ? Icons.light_mode : Icons.dark_mode,
                    size: 20,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? [
              const Color(0xFF0F172A),
              const Color(0xFF1E293B),
              const Color(0xFF334155),
            ]
                : [
              const Color(0xFFFFFFFF),
              const Color(0xFFF8FAFC),
              const Color(0xFFE2E8F0),
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const SizedBox(height: 40),

                  // Header Hero Section
                  FadeTransition(
                    opacity: _headerAnimation,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, -0.3),
                        end: Offset.zero,
                      ).animate(_headerAnimation),
                      child: _buildHeroSection(context),
                    ),
                  ),

                  const SizedBox(height: 40),

                  // Features Grid
                  FadeTransition(
                    opacity: _cardsAnimation,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 0.3),
                        end: Offset.zero,
                      ).animate(_cardsAnimation),
                      child: _buildFeaturesGrid(context),
                    ),
                  ),

                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeroSection(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [
            const Color(0xFF1E293B).withOpacity(0.8),
            const Color(0xFF334155).withOpacity(0.6),
          ]
              : [
            Colors.white.withOpacity(0.9),
            const Color(0xFFF8FAFC).withOpacity(0.7),
          ],
        ),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(
          color: isDark
              ? Colors.white.withOpacity(0.1)
              : Colors.black.withOpacity(0.05),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: cs.shadow.withOpacity(0.1),
            blurRadius: 30,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  cs.primary.withOpacity(0.9),
                  cs.secondary.withOpacity(0.7),
                ],
              ),
              borderRadius: BorderRadius.circular(30),
              boxShadow: [
                BoxShadow(
                  color: cs.primary.withOpacity(0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: const Icon(
              Icons.psychology_outlined,
              size: 60,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            '¡Hola! Soy Aria',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w900,
              letterSpacing: -1,
              fontSize: 32,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Tu asistente de inteligencia artificial personal, listo para ayudarte con cualquier pregunta o tarea que tengas',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: cs.onSurface.withOpacity(0.7),
              fontSize: 16,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.flash_on,
                size: 16,
                color: cs.primary,
              ),
              const SizedBox(width: 8),
              Text(
                'Potenciado por IA avanzada',
                style: TextStyle(
                  color: cs.primary,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFeaturesGrid(BuildContext context) {
    final List<_FeatureCardData> features = [
      _FeatureCardData(
        icon: Icons.chat_bubble_rounded,
        title: 'Chat IA',
        subtitle: 'Conversaciones inteligentes',
        description: 'Pregúntame lo que quieras y obtén respuestas precisas',
        colors: [
          const Color(0xFF8B5CF6),
          const Color(0xFF6366F1),
          const Color(0xFF3B82F6),
        ],
        onTap: () {
          Navigator.of(context).push(
            PageRouteBuilder(
              pageBuilder: (context, animation, secondaryAnimation) =>
                  ChatPage(onToggleTheme: widget.onToggleTheme),
              transitionsBuilder: (context, animation, secondaryAnimation, child) {
                return SlideTransition(
                  position: animation.drive(
                    Tween(begin: const Offset(1.0, 0.0), end: Offset.zero)
                        .chain(CurveTween(curve: Curves.easeOutCubic)),
                  ),
                  child: child,
                );
              },
            ),
          );
        },
      ),
      _FeatureCardData(
        icon: Icons.task_alt_rounded,
        title: 'Tareas',
        subtitle: 'Gestión inteligente',
        description: 'Organiza y gestiona todas tus tareas pendientes',
        colors: [
          const Color(0xFF3B82F6),
          const Color(0xFF2563EB),
          const Color(0xFF1D4ED8),
        ],
        onTap: null,
      ),
      _FeatureCardData(
        icon: Icons.card_giftcard_rounded,
        title: 'GiftTrack',
        subtitle: 'Control de regalos',
        description: 'Lleva registro de regalos y eventos especiales',
        colors: [
          const Color(0xFFEC4899),
          const Color(0xFFDB2777),
          const Color(0xFFBE185D),
        ],
        onTap: null,
      ),
      _FeatureCardData(
        icon: Icons.account_balance_wallet_rounded,
        title: 'Lunari',
        subtitle: 'Finanzas personales',
        description: 'Planifica y gestiona tus finanzas de manera inteligente',
        colors: [
          const Color(0xFF10B981),
          const Color(0xFF059669),
          const Color(0xFF047857),
        ],
        onTap: null,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth > 600 ? 2 : 1;
        final childAspectRatio = constraints.maxWidth > 600 ? 1.1 : 0.85;

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 20,
            mainAxisSpacing: 20,
            childAspectRatio: childAspectRatio,
          ),
          itemCount: features.length,
          itemBuilder: (context, index) {
            return TweenAnimationBuilder<double>(
              duration: Duration(milliseconds: 600 + (index * 100)),
              tween: Tween(begin: 0.0, end: 1.0),
              curve: Curves.easeOutCubic,
              builder: (context, value, child) {
                return Transform.scale(
                  scale: 0.8 + (0.2 * value),
                  child: Opacity(
                    opacity: value,
                    child: _ModernFeatureCard(data: features[index]),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}

// Datos de la tarjeta mejorados
class _FeatureCardData {
  final IconData icon;
  final String title;
  final String subtitle;
  final String description;
  final List<Color> colors;
  final VoidCallback? onTap;

  _FeatureCardData({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.colors,
    required this.onTap,
  });
}

// Tarjeta moderna mejorada
class _ModernFeatureCard extends StatefulWidget {
  final _FeatureCardData data;
  const _ModernFeatureCard({super.key, required this.data});

  @override
  State<_ModernFeatureCard> createState() => _ModernFeatureCardState();
}

class _ModernFeatureCardState extends State<_ModernFeatureCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _elevationAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
    _elevationAnimation = Tween<double>(begin: 8.0, end: 20.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.data.onTap != null;
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                  color: widget.data.colors.first.withOpacity(0.3),
                  blurRadius: _elevationAnimation.value,
                  offset: Offset(0, _elevationAnimation.value / 2),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: widget.data.colors.map((c) => c.withOpacity(0.9)).toList(),
                    ),
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(
                      color: Colors.white.withOpacity(enabled ? 0.3 : 0.15),
                      width: 1.5,
                    ),
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(28),
                      onTap: enabled
                          ? widget.data.onTap
                          : () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Row(
                              children: [
                                Icon(Icons.timer, color: Colors.white, size: 20),
                                const SizedBox(width: 12),
                                const Text('Próximamente disponible'),
                              ],
                            ),
                            backgroundColor: cs.primary,
                            duration: const Duration(seconds: 2),
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                        );
                      },
                      onTapDown: (_) => _controller.forward(),
                      onTapUp: (_) => _controller.reverse(),
                      onTapCancel: () => _controller.reverse(),
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 100,
                              height: 100,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Colors.white.withOpacity(0.3),
                                    Colors.white.withOpacity(0.1),
                                  ],
                                ),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white.withOpacity(0.4),
                                  width: 2,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.1),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Icon(
                                widget.data.icon,
                                color: Colors.white,
                                size: 48,
                              ),
                            ),
                            const SizedBox(height: 20),
                            Text(
                              widget.data.title,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontWeight: FontWeight.w900,
                                fontSize: 24,
                                color: Colors.white,
                                letterSpacing: -0.5,
                                shadows: [
                                  Shadow(
                                    color: Colors.black26,
                                    blurRadius: 8,
                                    offset: Offset(0, 2),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              widget.data.subtitle,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.white.withOpacity(0.9),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              widget.data.description,
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.white.withOpacity(0.8),
                                height: 1.4,
                              ),
                            ),
                            if (!enabled) ...[
                              const SizedBox(height: 12),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.timer,
                                      size: 14,
                                      color: Colors.white.withOpacity(0.9),
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      'Próximamente',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: Colors.white.withOpacity(0.9),
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/* --------------------------------- CHAT MEJORADO -------------------------------- */
class ChatPage extends StatefulWidget {
  final VoidCallback onToggleTheme;
  const ChatPage({super.key, required this.onToggleTheme});
  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> with TickerProviderStateMixin {
  final _controller = TextEditingController();
  final _scroll = ScrollController();
  final List<ChatMessage> _messages = [];
  bool _loading = false;
  bool _showAppBarActions = false;
  late AnimationController _appBarController;

  final String baseUrl = 'https://aria-assistant-api.onrender.com';

  String? _sessionId;
  final String _systemPrompt =
      'Eres un asistente útil, conciso y proactivo. Llama al usuario por su nombre si te lo dice.';

  @override
  void initState() {
    super.initState();
    _appBarController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _bootstrap();
  }

  @override
  void dispose() {
    _appBarController.dispose();
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _bootstrap() async {
    final last = await _getLastSessionId();
    _sessionId = last ?? await _createSession('Nueva conversación');
    await _loadHistory();
    _appBarController.forward();
  }

  Future<String?> _getLastSessionId() async {
    try {
      final r = await http.get(Uri.parse('$baseUrl/sessions'));
      if (r.statusCode != 200) return null;
      final list = jsonDecode(r.body) as List;
      if (list.isEmpty) return null;
      return (list.first as Map<String, dynamic>)['id'] as String;
    } catch (_) {
      return null;
    }
  }

  Future<String?> _createSession(String title) async {
    try {
      final r = await http.post(
        Uri.parse('$baseUrl/sessions'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'title': title}),
      );
      if (r.statusCode != 200) return null;
      return (jsonDecode(r.body) as Map<String, dynamic>)['id'] as String;
    } catch (_) {
      return null;
    }
  }

  Future<void> _loadHistory() async {
    if (_sessionId == null) return;
    try {
      final r = await http.get(Uri.parse('$baseUrl/sessions/$_sessionId/messages'));
      if (r.statusCode != 200) return;
      final list = (jsonDecode(r.body) as List)
          .map((e) => ChatMessage.fromJson(e as Map<String, dynamic>))
          .where((m) => m.role != 'system')
          .toList();
      setState(() {
        _messages..clear()..addAll(list);
      });
      _jumpToBottom();
    } catch (_) {}
  }

  Future<void> _newChat() async {
    final id = await _createSession('Nueva conversación');
    if (id == null) return;
    setState(() {
      _sessionId = id;
      _messages.clear();
    });
    _showSnackBar('Nueva conversación iniciada', Icons.chat_bubble);
  }

  void _showSnackBar(String message, IconData icon) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(icon, color: Colors.white, size: 20),
            const SizedBox(width: 12),
            Text(message),
          ],
        ),
        backgroundColor: Theme.of(context).colorScheme.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  Future<void> _send() async {
    final msg = _controller.text.trim();
    if (msg.isEmpty || _loading) return;
    setState(() {
      _messages.add(ChatMessage('user', msg, DateTime.now()));
      _loading = true;
      _controller.clear();
    });
    _jumpToBottom();
    try {
      final r = await http.post(
        Uri.parse('$baseUrl/chat'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'message': msg,
          'sessionId': _sessionId,
          'system': _systemPrompt,
        }),
      );
      if (r.statusCode == 200) {
        final data = jsonDecode(r.body) as Map<String, dynamic>;
        _sessionId ??= data['sessionId'] as String?;
        final reply = (data['reply'] ?? '').toString();
        setState(() => _messages.add(ChatMessage('assistant', reply, DateTime.now())));
      } else {
        setState(() => _messages.add(
            ChatMessage('assistant', 'Error ${r.statusCode}: ${r.body}', DateTime.now())));
      }
    } catch (e) {
      setState(() => _messages
          .add(ChatMessage('assistant', 'Error de conexión: $e', DateTime.now())));
    }
    if (mounted) {
      _loading = false;
      setState(() {});
      _jumpToBottom();
    }
  }

  void _jumpToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent + 120,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  Future<void> _switchSession(String id) async {
    setState(() {
      _sessionId = id;
      _messages.clear();
    });
    await _loadHistory();
  }

  void _openSessions() {
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => SessionsPage(
          baseUrl: baseUrl,
          currentId: _sessionId,
          onPick: (id) {
            Navigator.of(context).pop();
            _switchSession(id);
          },
        ),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return SlideTransition(
            position: animation
                .drive(Tween(begin: const Offset(1.0, 0.0), end: Offset.zero)
                .chain(CurveTween(curve: Curves.easeOutCubic))),
            child: child,
          );
        },
      ),
    );
  }

  void _toggleAppBarActions() {
    setState(() {
      _showAppBarActions = !_showAppBarActions;
    });
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(80),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDark
                  ? [
                const Color(0xFF1E293B).withOpacity(0.95),
                const Color(0xFF334155).withOpacity(0.9)
              ]
                  : [
                Colors.white.withOpacity(0.95),
                const Color(0xFFF8FAFC).withOpacity(0.9)
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: cs.shadow.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            toolbarHeight: 80,
            leading: Container(
              margin: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isDark
                      ? [
                    const Color(0xFF374151).withOpacity(0.6),
                    const Color(0xFF4B5563).withOpacity(0.4)
                  ]
                      : [
                    const Color(0xFFE5E7EB).withOpacity(0.8),
                    const Color(0xFFF3F4F6).withOpacity(0.6)
                  ],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: IconButton(
                icon: const Icon(Icons.arrow_back_ios_new, size: 20),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
            titleSpacing: 0,
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [cs.primary.withOpacity(0.2), cs.primary.withOpacity(0.1)],
                    ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Image.asset(
                    'assets/icon/logo_full.png',
                    height: 24,
                    errorBuilder: (_, __, ___) => Icon(
                      Icons.psychology,
                      color: cs.primary,
                      size: 24,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Aria Assistant',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 18,
                          letterSpacing: -0.3,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        _messages.isNotEmpty
                            ? '${_messages.length} mensajes'
                            : 'Nueva conversación',
                        style: TextStyle(
                          fontSize: 12,
                          color: cs.onSurface.withOpacity(0.6),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            actions: [
              // Menu hamburguesa para las acciones
              Container(
                margin: const EdgeInsets.only(right: 12),
                child: PopupMenuButton<String>(
                  offset: const Offset(0, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: isDark
                            ? [
                          const Color(0xFF374151).withOpacity(0.6),
                          const Color(0xFF4B5563).withOpacity(0.4)
                        ]
                            : [
                          const Color(0xFFE5E7EB).withOpacity(0.8),
                          const Color(0xFFF3F4F6).withOpacity(0.6)
                        ],
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.more_vert, size: 20),
                  ),
                  onSelected: (value) {
                    switch (value) {
                      case 'theme':
                        widget.onToggleTheme();
                        break;
                      case 'sessions':
                        _openSessions();
                        break;
                      case 'reload':
                        _loadHistory();
                        break;
                      case 'new':
                        _newChat();
                        break;
                    }
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: 'new',
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: cs.primary.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(Icons.add_comment_outlined, size: 16, color: cs.primary),
                          ),
                          const SizedBox(width: 12),
                          const Text('Nueva conversación'),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'sessions',
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: cs.secondary.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(Icons.forum_outlined, size: 16, color: cs.secondary),
                          ),
                          const SizedBox(width: 12),
                          const Text('Sesiones'),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'reload',
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: Colors.orange.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(Icons.refresh, size: 16, color: Colors.orange),
                          ),
                          const SizedBox(width: 12),
                          const Text('Recargar'),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'theme',
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: Colors.purple.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              isDark ? Icons.light_mode : Icons.dark_mode,
                              size: 16,
                              color: Colors.purple,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(isDark ? 'Modo claro' : 'Modo oscuro'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isDark
                ? [const Color(0xFF0F172A), const Color(0xFF1E293B)]
                : [const Color(0xFFF8FAFC), const Color(0xFFE2E8F0)],
          ),
        ),
        child: Column(
          children: [
            if (_messages.isEmpty)
              const Expanded(child: _EmptyState())
            else
              Expanded(
                child: ListView.builder(
                  controller: _scroll,
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                  itemCount: _messages.length + (_loading ? 1 : 0),
                  itemBuilder: (_, i) {
                    if (_loading && i == _messages.length) {
                      return const TypingBubble();
                    }
                    final m = _messages[i];
                    final isUser = m.role == 'user';
                    return MessageBubble(
                      text: m.text,
                      isUser: isUser,
                      ts: m.ts,
                      userColor: cs.primary,
                    );
                  },
                ),
              ),
            _ModernInputBar(
              controller: _controller,
              sending: _loading,
              onSend: _send,
            ),
          ],
        ),
      ),
    );
  }
}

/* --------------------------- COMPONENTES MODERNOS MEJORADOS ------------------------ */
class _EmptyState extends StatelessWidget {
  const _EmptyState({super.key});
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Center(
      child: Container(
        margin: const EdgeInsets.all(32),
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? [
              const Color(0xFF1E293B).withOpacity(0.6),
              const Color(0xFF334155).withOpacity(0.4),
            ]
                : [
              Colors.white.withOpacity(0.8),
              const Color(0xFFF8FAFC).withOpacity(0.6),
            ],
          ),
          borderRadius: BorderRadius.circular(32),
          border: Border.all(
            color: isDark
                ? Colors.white.withOpacity(0.1)
                : Colors.black.withOpacity(0.05),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: cs.shadow.withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [cs.primary.withOpacity(0.2), cs.primary.withOpacity(0.1)],
                ),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Icon(
                Icons.psychology_outlined,
                size: 64,
                color: cs.primary,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              '¡Hola! Soy Aria',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Tu asistente de IA personal. Pregúntame lo que quieras y te ayudaré con información, tareas o simplemente charlemos.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: cs.onSurface.withOpacity(0.7),
                fontSize: 16,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: cs.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.flash_on,
                    size: 16,
                    color: cs.primary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Potenciado por IA avanzada',
                    style: TextStyle(
                      color: cs.primary,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class MessageBubble extends StatelessWidget {
  final String text;
  final bool isUser;
  final DateTime ts;
  final Color userColor;
  const MessageBubble({
    super.key,
    required this.text,
    required this.isUser,
    required this.ts,
    required this.userColor,
  });

  @override
  Widget build(BuildContext context) {
    final time = TimeOfDay.fromDateTime(ts).format(context);
    final maxW = MediaQuery.of(context).size.width * 0.8;
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final bubble = Container(
      constraints: BoxConstraints(maxWidth: maxW),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        gradient: isUser
            ? LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [userColor, userColor.withOpacity(0.8)],
        )
            : LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [
            cs.surfaceVariant.withOpacity(0.9),
            cs.surfaceVariant.withOpacity(0.7)
          ]
              : [Colors.white, Colors.white.withOpacity(0.9)],
        ),
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(24),
          topRight: const Radius.circular(24),
          bottomLeft: Radius.circular(isUser ? 24 : 8),
          bottomRight: Radius.circular(isUser ? 8 : 24),
        ),
        boxShadow: [
          BoxShadow(
            color: isUser
                ? userColor.withOpacity(0.3)
                : cs.shadow.withOpacity(0.1),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SelectableText(
            text,
            style: TextStyle(
              fontSize: 16,
              height: 1.4,
              color: isUser ? Colors.white : cs.onSurface,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Icon(
                Icons.schedule,
                size: 12,
                color: (isUser ? Colors.white : cs.onSurface).withOpacity(0.6),
              ),
              const SizedBox(width: 4),
              Text(
                time,
                style: TextStyle(
                  fontSize: 12,
                  color: (isUser ? Colors.white : cs.onSurface).withOpacity(0.6),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );

    final avatar = isUser
        ? Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [userColor, userColor.withOpacity(0.8)],
        ),
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white.withOpacity(0.3), width: 2),
        boxShadow: [
          BoxShadow(
            color: userColor.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: const Icon(
        Icons.person,
        size: 20,
        color: Colors.white,
      ),
    )
        : Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [cs.secondary, cs.secondary.withOpacity(0.8)],
        ),
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white.withOpacity(0.3), width: 2),
        boxShadow: [
          BoxShadow(
            color: cs.secondary.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: const Center(
        child: Text(
          'AI',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: isUser
            ? [Flexible(child: bubble), const SizedBox(width: 12), avatar]
            : [avatar, const SizedBox(width: 12), Flexible(child: bubble)],
      ),
    );
  }
}

class TypingBubble extends StatefulWidget {
  const TypingBubble({super.key});
  @override
  State<TypingBubble> createState() => _TypingBubbleState();
}

class _TypingBubbleState extends State<TypingBubble>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1200))
    ..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final dot = (int i) => AnimatedBuilder(
      animation: _c,
      builder: (_, __) {
        final value = ((_c.value + (i * 0.2)) % 1.0);
        return Transform.scale(
          scale: 0.5 + (0.5 * (1 - (value - 0.5).abs() * 2).clamp(0.0, 1.0)),
          child: Container(
            width: 8,
            height: 8,
            margin: const EdgeInsets.symmetric(horizontal: 2),
            decoration: BoxDecoration(
              color: cs.primary.withOpacity(0.8),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        );
      },
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [cs.secondary, cs.secondary.withOpacity(0.8)],
              ),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.white.withOpacity(0.3), width: 2),
              boxShadow: [
                BoxShadow(
                  color: cs.secondary.withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: const Center(
              child: Text(
                'AI',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isDark
                    ? [
                  cs.surfaceVariant.withOpacity(0.9),
                  cs.surfaceVariant.withOpacity(0.7)
                ]
                    : [Colors.white, Colors.white.withOpacity(0.9)],
              ),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(24),
                topRight: Radius.circular(24),
                bottomRight: Radius.circular(24),
                bottomLeft: Radius.circular(8),
              ),
              boxShadow: [
                BoxShadow(
                  color: cs.shadow.withOpacity(0.1),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [dot(0), dot(1), dot(2)],
            ),
          ),
        ],
      ),
    );
  }
}

class _ModernInputBar extends StatefulWidget {
  final TextEditingController controller;
  final bool sending;
  final VoidCallback onSend;

  const _ModernInputBar({
    super.key,
    required this.controller,
    required this.sending,
    required this.onSend,
  });

  @override
  State<_ModernInputBar> createState() => _ModernInputBarState();
}

class _ModernInputBarState extends State<_ModernInputBar> {
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onTextChanged);
  }

  void _onTextChanged() {
    setState(() {
      _hasText = widget.controller.text.trim().isNotEmpty;
    });
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: isDark
              ? [cs.surface.withOpacity(0.9), cs.surface]
              : [Colors.white.withOpacity(0.9), Colors.white],
        ),
        boxShadow: [
          BoxShadow(
            color: cs.shadow.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(28),
                  gradient: LinearGradient(
                    colors: isDark
                        ? [
                      cs.surfaceVariant.withOpacity(0.8),
                      cs.surfaceVariant.withOpacity(0.6)
                    ]
                        : [
                      const Color(0xFFF1F5F9),
                      const Color(0xFFE2E8F0)
                    ],
                  ),
                  border: Border.all(
                    color: _hasText
                        ? cs.primary.withOpacity(0.4)
                        : Colors.transparent,
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: cs.shadow.withOpacity(0.05),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: TextField(
                  controller: widget.controller,
                  minLines: 1,
                  maxLines: 5,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => widget.onSend(),
                  decoration: InputDecoration(
                    hintText: 'Escribe tu mensaje aquí...',
                    hintStyle: TextStyle(
                      color: cs.onSurface.withOpacity(0.5),
                      fontSize: 16,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 16,
                    ),
                    border: InputBorder.none,
                    suffixIcon: _hasText
                        ? IconButton(
                      onPressed: () {
                        widget.controller.clear();
                        setState(() => _hasText = false);
                      },
                      icon: Icon(
                        Icons.close,
                        size: 18,
                        color: cs.onSurface.withOpacity(0.5),
                      ),
                    )
                        : null,
                  ),
                  style: const TextStyle(fontSize: 16),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Container(
              height: 56,
              width: 56,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: _hasText && !widget.sending
                      ? [cs.primary, cs.primary.withOpacity(0.8)]
                      : [
                    cs.onSurface.withOpacity(0.1),
                    cs.onSurface.withOpacity(0.05)
                  ],
                ),
                shape: BoxShape.circle,
                boxShadow: _hasText && !widget.sending
                    ? [
                  BoxShadow(
                    color: cs.primary.withOpacity(0.4),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
                    : [],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(28),
                  onTap: widget.sending || !_hasText ? null : widget.onSend,
                  child: Center(
                    child: widget.sending
                        ? SizedBox(
                      height: 24,
                      width: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          _hasText ? Colors.white : cs.primary,
                        ),
                      ),
                    )
                        : Icon(
                      Icons.send_rounded,
                      color: _hasText && !widget.sending
                          ? Colors.white
                          : cs.onSurface.withOpacity(0.4),
                      size: 24,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/* ------------------------- PANTALLA DE SESIONES MEJORADA ------------------------- */
class SessionsPage extends StatefulWidget {
  final String baseUrl;
  final String? currentId;
  final void Function(String