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
    _headerAnimation =
        CurvedAnimation(parent: _headerController, curve: Curves.easeOutCubic);
    _cardsAnimation =
        CurvedAnimation(parent: _cardsController, curve: Curves.easeOutCubic);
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
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const SizedBox(height: 30),

              // Orbe + botón Chat IA
              FadeTransition(
                opacity: _headerAnimation,
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Orbe central
                        Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                cs.primary.withOpacity(0.9),
                                cs.secondary.withOpacity(0.7)
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: cs.primary.withOpacity(0.4),
                                blurRadius: 20,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: const Icon(Icons.psychology,
                              size: 50, color: Colors.white),
                        ),
                        const SizedBox(width: 16),

                        // Botón flotante Chat IA
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: cs.primary,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(30)),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 20, vertical: 14),
                          ),
                          onPressed: () {
                            Navigator.of(context).push(MaterialPageRoute(
                                builder: (_) =>
                                    ChatPage(onToggleTheme: widget.onToggleTheme)));
                          },
                          icon: const Icon(Icons.chat_bubble, color: Colors.white),
                          label: const Text("Chat IA",
                              style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Text(
                      "¡Hola! Soy Aria",
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800, letterSpacing: -0.5),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Tu asistente personal siempre disponible",
                      style: TextStyle(
                          fontSize: 14, color: cs.onSurface.withOpacity(0.6)),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 40),

              // Tarjetas de funciones
              FadeTransition(
                opacity: _cardsAnimation,
                child: GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  crossAxisSpacing: 20,
                  mainAxisSpacing: 20,
                  childAspectRatio: 0.9,
                  children: [
                    _buildCard(
                        context,
                        Icons.task_alt,
                        "Tareas",
                        "Organiza tu día a día",
                        cs,
                        enabled: false),
                    _buildCard(
                        context,
                        Icons.account_balance_wallet,
                        "Lunari",
                        "Gestiona tus finanzas",
                        cs,
                        enabled: false),
                    _buildCard(
                        context,
                        Icons.child_care,
                        "Modo Niños",
                        "Espacio seguro",
                        cs,
                        enabled: false,
                        extra: "👶"),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCard(BuildContext context, IconData icon, String title,
      String subtitle, ColorScheme cs,
      {bool enabled = true, String extra = ""}) {
    return GestureDetector(
      onTap: enabled
          ? () {}
          : () {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text('$title estará disponible próximamente'),
                duration: const Duration(seconds: 2),
              ));
            },
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: enabled
                ? [cs.primary.withOpacity(0.8), cs.secondary.withOpacity(0.8)]
                : [cs.surfaceVariant, cs.surfaceVariant],
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: cs.shadow.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 40, color: enabled ? Colors.white : cs.onSurface),
            const SizedBox(height: 12),
            Text(
              "$extra $title",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: enabled ? Colors.white : cs.onSurface,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 14,
                color: enabled
                    ? Colors.white.withOpacity(0.9)
                    : cs.onSurface.withOpacity(0.7),
              ),
              textAlign: TextAlign.center,
            ),
            if (!enabled) ...[
              const SizedBox(height: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  "Próximamente",
                  style: TextStyle(
                      fontSize: 12,
                      color: Colors.white,
                      fontWeight: FontWeight.w600),
                ),
              ),
            ]
          ],
        ),
      ),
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
