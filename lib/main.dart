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
          centerTitle: true,
          elevation: 0,
          scrolledUnderElevation: 0,
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: seed,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF020617),
        textTheme: GoogleFonts.interTextTheme(ThemeData.dark().textTheme),
        appBarTheme: const AppBarTheme(
          centerTitle: true,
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
      ts is num
          ? DateTime.fromMillisecondsSinceEpoch(ts.toInt())
          : DateTime.now(),
    );
  }
}

/* ----------------------------- HOME (PÁGINA PRINCIPAL) ----------------------------- */
class HomePage extends StatelessWidget {
  final VoidCallback onToggleTheme;
  const HomePage({super.key, required this.onToggleTheme});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final titleColor = isDark ? Colors.white : Colors.black87;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isDark
                ? [
              const Color(0xFF1E293B),
              const Color(0xFF0F172A),
              const Color(0xFF020617)
            ]
                : [const Color(0xFFFFFFFF), const Color(0xFFF1F5F9)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: Theme.of(context)
                                .colorScheme
                                .primary
                                .withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.merge_type_rounded,
                            size: 22,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'Aria Assistant',
                          style: TextStyle(
                            color: titleColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 22,
                          ),
                        ),
                      ],
                    ),
                    IconButton(
                      tooltip: 'Ajustes / Tema',
                      onPressed: onToggleTheme,
                      icon: Icon(Icons.settings,
                          color: titleColor.withOpacity(0.7)),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final w = constraints.maxWidth;

                    // 2 columnas en móviles, 3 en pantallas anchas
                    final cols = w < 900 ? 2 : 3;

                    // Relación más cuadrada para evitar 1x4
                    final ratio = w < 600 ? 1.05 : 1.2;

                    final List<Widget> cards = [
                      _FeatureCard(
                        icon: Icons.chat_bubble_rounded,
                        title: 'Chat IA',
                        subtitle: 'Pregúntame lo que quieras',
                        colors: const [Color(0xFF8B5CF6), Color(0xFF6366F1)],
                        onTap: () {
                          Navigator.of(context).push(MaterialPageRoute(
                            builder: (_) =>
                                ChatPage(onToggleTheme: onToggleTheme),
                          ));
                        },
                      ),
                      _FeatureCard(
                        icon: Icons.checklist_rtl_rounded,
                        title: 'Tareas',
                        subtitle: 'Gestiona tus pendientes',
                        colors: const [Color(0xFF3B82F6), Color(0xFF2563EB)],
                        onTap: null,
                      ),
                      _FeatureCard(
                        icon: Icons.card_giftcard_rounded,
                        title: 'GiftTrack',
                        subtitle: 'Control de regalos y eventos',
                        colors: const [Color(0xFFEC4899), Color(0xFFDB2777)],
                        onTap: null,
                      ),
                      _FeatureCard(
                        icon: Icons.account_balance_wallet_rounded,
                        title: 'Lunari',
                        subtitle: 'Planifica tus finanzas',
                        colors: const [Color(0xFF10B981), Color(0xFF059669)],
                        onTap: null,
                      ),
                    ];

                    return Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1000),
                        child: GridView.builder(
                          padding:
                          const EdgeInsets.fromLTRB(16, 16, 16, 24),
                          gridDelegate:
                          SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: cols,
                            crossAxisSpacing: 16,
                            mainAxisSpacing: 16,
                            childAspectRatio: ratio,
                          ),
                          itemCount: cards.length,
                          itemBuilder: (context, i) {
                            return _AnimatedFeatureCard(
                                index: i, child: cards[i]);
                          },
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --- WIDGET DE ANIMACIÓN DE ENTRADA ---
class _AnimatedFeatureCard extends StatefulWidget {
  final int index;
  final Widget child;
  const _AnimatedFeatureCard(
      {super.key, required this.index, required this.child});
  @override
  State<_AnimatedFeatureCard> createState() => _AnimatedFeatureCardState();
}

class _AnimatedFeatureCardState extends State<_AnimatedFeatureCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _opacityAnimation;
  late Animation<Offset> _slideAnimation;
  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 500));
    final curve =
    CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic);
    _opacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(curve);
    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.5), end: Offset.zero)
            .animate(curve);
    Future.delayed(Duration(milliseconds: 100 * widget.index), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacityAnimation,
      child: SlideTransition(position: _slideAnimation, child: widget.child),
    );
  }
}

// --- TARJETA SIMPLIFICADA (SIN 3D) ---
class _FeatureCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final List<Color> colors;
  final VoidCallback? onTap;

  const _FeatureCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.colors,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return ClipRRect(
      borderRadius: BorderRadius.circular(36),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Opacity(
          opacity: enabled ? 1.0 : 0.8,
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  colors.first.withOpacity(0.7),
                  colors.last.withOpacity(0.6)
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(36),
              border: Border.all(
                color: Colors.white.withOpacity(enabled ? 0.3 : 0.15),
                width: 1.5,
              ),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(36),
                onTap: enabled
                    ? onTap
                    : () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text('Próximamente...'),
                        duration: Duration(seconds: 1)),
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.white.withOpacity(0.25),
                              Colors.white.withOpacity(0.1)
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          shape: BoxShape.circle,
                          border: Border.all(
                              color: Colors.white.withOpacity(0.4), width: 1),
                        ),
                        child: Icon(icon, color: Colors.white, size: 36),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        ' ', // separador de accesibilidad
                        style: TextStyle(fontSize: 0),
                      ),
                      Text(
                        title,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 22,
                          color: Colors.white,
                          shadows: [
                            Shadow(
                                color: Colors.black38,
                                blurRadius: 5,
                                offset: Offset(0, 1))
                          ],
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        subtitle,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 15,
                          color: Colors.white.withOpacity(0.85),
                          height: 1.2,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/* --------------------------------- CHAT -------------------------------- */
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
  late AnimationController _fabController;
  late AnimationController _appBarController;

  // Usar Render en producción
  final String baseUrl = 'https://aria-assistant-api.onrender.com';

  String? _sessionId;
  final String _systemPrompt =
      'Eres un asistente útil, conciso y proactivo. Llama al usuario por su nombre si te lo dice.';

  @override
  void initState() {
    super.initState();
    _fabController =
        AnimationController(duration: const Duration(milliseconds: 300), vsync: this);
    _appBarController =
        AnimationController(duration: const Duration(milliseconds: 400), vsync: this);
    _bootstrap();
  }

  @override
  void dispose() {
    _fabController.dispose();
    _appBarController.dispose();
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
      final r =
      await http.get(Uri.parse('$baseUrl/sessions/$_sessionId/messages'));
      if (r.statusCode != 200) return;
      final list = (jsonDecode(r.body) as List)
          .map((e) => ChatMessage.fromJson(e as Map<String, dynamic>))
          .where((m) => m.role != 'system')
          .toList();
      setState(() {
        _messages
          ..clear()
          ..addAll(list);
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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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
        setState(() =>
            _messages.add(ChatMessage('assistant', reply, DateTime.now())));
      } else {
        setState(() => _messages.add(ChatMessage(
            'assistant', 'Error ${r.statusCode}: ${r.body}', DateTime.now())));
      }
    } catch (e) {
      setState(() => _messages.add(
          ChatMessage('assistant', 'Error de conexión: $e', DateTime.now())));
    }
    if (mounted) {
      _loading = false;
      setState(() {});
      _jumpToBottom();
    }
    _saveDraftSessionTitle(); // opcional, por si quieres autogenerar título luego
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

  // placeholder (por si más adelante renombras sesiones automáticamente)
  void _saveDraftSessionTitle() {}

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      // APPBAR NUEVO (logo + overflow, sin solaparse)
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: SlideTransition(
          position: _appBarController.drive(
            Tween(begin: const Offset(0, -1), end: Offset.zero)
                .chain(CurveTween(curve: Curves.easeOutBack)),
          ),
          child: AppBar(
            elevation: 0,
            backgroundColor: cs.surface.withOpacity(0.95),
            titleSpacing: 8,
            title: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: cs.primary.withOpacity(0.12),
                    shape: BoxShape.circle,
                  ),
                  child:
                  Icon(Icons.merge_type_rounded, size: 20, color: cs.primary),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Aria Assistant',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
            ),
            actions: [
              IconButton(
                tooltip: 'Cambiar tema',
                onPressed: widget.onToggleTheme,
                icon: const Icon(Icons.brightness_6),
              ),
              PopupMenuButton<String>(
                tooltip: 'Más',
                onSelected: (value) {
                  switch (value) {
                    case 'sessions':
                      _openSessions();
                      break;
                    case 'new':
                      _newChat();
                      break;
                    case 'reload':
                      _loadHistory();
                      break;
                  }
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(
                    value: 'sessions',
                    child: ListTile(
                      leading: Icon(Icons.forum_outlined),
                      title: Text('Sesiones'),
                      dense: true,
                    ),
                  ),
                  PopupMenuItem(
                    value: 'new',
                    child: ListTile(
                      leading: Icon(Icons.add_comment_outlined),
                      title: Text('Nueva conversación'),
                      dense: true,
                    ),
                  ),
                  PopupMenuItem(
                    value: 'reload',
                    child: ListTile(
                      leading: Icon(Icons.refresh),
                      title: Text('Recargar historial'),
                      dense: true,
                    ),
                  ),
                ],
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
                ? [
              const Color(0xFF0F0F23),
              const Color(0xFF1A1A2E).withOpacity(0.8),
              const Color(0xFF16213E).withOpacity(0.6)
            ]
                : [
              const Color(0xFFF8FAFC),
              const Color(0xFFE2E8F0).withOpacity(0.3),
              const Color(0xFFCBD5E1).withOpacity(0.2)
            ],
          ),
        ),
        child: Column(
          children: [
            Expanded(
              child: _messages.isEmpty
                  ? const _EmptyState()
                  : ListView.builder(
                controller: _scroll,
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                itemCount: _messages.length + (_loading ? 1 : 0),
                itemBuilder: (_, i) {
                  if (_loading && i == _messages.length) {
                    return const TypingBubble();
                  }
                  final m = _messages[i];
                  final isUser = m.role == 'user';
                  return AnimatedContainer(
                    duration:
                    Duration(milliseconds: 300 + (i * 50)),
                    curve: Curves.easeOutBack,
                    child: MessageBubble(
                      text: m.text,
                      isUser: isUser,
                      ts: m.ts,
                      userColor: cs.primary,
                    ),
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
      floatingActionButton: _messages.isNotEmpty
          ? ScaleTransition(
        scale: _fabController,
        child: FloatingActionButton.small(
          onPressed: () {
            _scroll.animateTo(
              _scroll.position.maxScrollExtent,
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeOutCubic,
            );
          },
          child: const Icon(Icons.keyboard_arrow_down),
        ),
      )
          : null,
    );
  }
}

/* --------------------------- COMPONENTES MODERNOS ------------------------ */

class _ModernIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;
  final String tooltip;
  const _ModernIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    required this.tooltip,
  });
  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 2),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onPressed,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color:
                Theme.of(context).colorScheme.primary.withOpacity(0.08),
              ),
              child: Icon(icon, size: 20),
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({super.key});
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [cs.primary.withOpacity(0.1), cs.primary.withOpacity(0.05)],
              ),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Icon(
              Icons.psychology_outlined,
              size: 64,
              color: cs.primary.withOpacity(0.7),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            '¡Hola! Soy tu asistente IA',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: cs.onSurface.withOpacity(0.9),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Pregúntame lo que quieras y te ayudaré\ncon información, tareas o simplemente charlemos',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: cs.onSurface.withOpacity(0.6),
              height: 1.5,
            ),
          ),
        ],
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
    final maxW = MediaQuery.of(context).size.width * 0.85;
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final bubble = Container(
      constraints: BoxConstraints(maxWidth: maxW),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        gradient: isUser
            ? LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [userColor.withOpacity(0.9), userColor.withOpacity(0.7)],
        )
            : LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [
            cs.surfaceVariant.withOpacity(0.9),
            cs.surfaceVariant.withOpacity(0.7)
          ]
              : [
            Colors.white.withOpacity(0.9),
            Colors.white.withOpacity(0.7)
          ],
        ),
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(20),
          topRight: const Radius.circular(20),
          bottomLeft: Radius.circular(isUser ? 20 : 4),
          bottomRight: Radius.circular(isUser ? 4 : 20),
        ),
        boxShadow: [
          BoxShadow(
              color: cs.shadow.withOpacity(0.1),
              blurRadius: 16,
              offset: const Offset(0, 4)),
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
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Icon(Icons.schedule,
                  size: 12,
                  color: (isUser ? Colors.white : cs.onSurface)
                      .withOpacity(0.6)),
              const SizedBox(width: 4),
              Text(
                time,
                style: TextStyle(
                  fontSize: 12,
                  color: (isUser ? Colors.white : cs.onSurface)
                      .withOpacity(0.6),
                ),
              ),
            ],
          ),
        ],
      ),
    );

    final avatar = isUser
        ? const CircleAvatar(
      radius: 16,
      backgroundImage:
      NetworkImage('https://avatar.iran.liara.run/public/boy'),
      backgroundColor: Colors.transparent,
    )
        : Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [
          cs.secondary.withOpacity(0.8),
          cs.secondary.withOpacity(0.6)
        ]),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
              color: cs.shadow.withOpacity(0.2),
              blurRadius: 8,
              offset: const Offset(0, 2))
        ],
      ),
      child: const Center(
        child: Text('AI',
            style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.white)),
      ),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment:
        isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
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
  late final AnimationController _c =
  AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))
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
      builder: (context, child) {
        final value = ((_c.value + (i * 0.2)) % 1.0);
        return Transform.scale(
          scale: 0.5 +
              (0.5 * (1 - (value - 0.5).abs() * 2).clamp(0.0, 1.0)),
          child: Container(
            width: 8,
            height: 8,
            margin: const EdgeInsets.symmetric(horizontal: 3),
            decoration: BoxDecoration(
              color: cs.primary.withOpacity(0.7),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        );
      },
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [
                cs.secondary.withOpacity(0.8),
                cs.secondary.withOpacity(0.6)
              ]),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Center(
              child: Text('AI',
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.white)),
            ),
          ),
          const SizedBox(width: 12),
          Container(
            padding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isDark
                    ? [
                  cs.surfaceVariant.withOpacity(0.9),
                  cs.surfaceVariant.withOpacity(0.7)
                ]
                    : [
                  Colors.white.withOpacity(0.9),
                  Colors.white.withOpacity(0.7)
                ],
              ),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
                bottomRight: Radius.circular(20),
                bottomLeft: Radius.circular(4),
              ),
              boxShadow: [
                BoxShadow(
                    color: cs.shadow.withOpacity(0.1),
                    blurRadius: 16,
                    offset: const Offset(0, 4))
              ],
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              dot(0),
              dot(1),
              dot(2),
            ]),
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
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: isDark
              ? [cs.surface.withOpacity(0.9), cs.surface.withOpacity(0.95)]
              : [Colors.white.withOpacity(0.9), Colors.white.withOpacity(0.95)],
        ),
        boxShadow: [
          BoxShadow(
              color: cs.shadow.withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, -4))
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: LinearGradient(
                    colors: isDark
                        ? [
                      cs.surfaceVariant.withOpacity(0.8),
                      cs.surfaceVariant.withOpacity(0.6)
                    ]
                        : [const Color(0xFFF1F5F9), const Color(0xFFE2E8F0)],
                  ),
                  border: Border.all(
                    color: _hasText
                        ? cs.primary.withOpacity(0.3)
                        : Colors.transparent,
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                        color: cs.shadow.withOpacity(0.05),
                        blurRadius: 8,
                        offset: const Offset(0, 2))
                  ],
                ),
                child: TextField(
                  controller: widget.controller,
                  minLines: 1,
                  maxLines: 4,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => widget.onSend(),
                  decoration: InputDecoration(
                    hintText: 'Escribe tu mensaje...',
                    hintStyle: TextStyle(
                        color: cs.onSurface.withOpacity(0.5), fontSize: 16),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 16),
                    border: InputBorder.none,
                    suffixIcon: _hasText
                        ? IconButton(
                      onPressed: () {
                        widget.controller.clear();
                        setState(() => _hasText = false);
                      },
                      icon: Icon(Icons.close,
                          size: 18,
                          color: cs.onSurface.withOpacity(0.5)),
                    )
                        : null,
                  ),
                  style: const TextStyle(fontSize: 16),
                ),
              ),
            ),
            const SizedBox(width: 12),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeInOut,
              child: Container(
                height: 48,
                width: 48,
                decoration: BoxDecoration(
                  gradient: widget.sending || !_hasText
                      ? LinearGradient(colors: [
                    cs.primary.withOpacity(0.3),
                    cs.primary.withOpacity(0.2)
                  ])
                      : LinearGradient(
                      colors: [cs.primary, cs.primary.withOpacity(0.8)]),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: widget.sending || !_hasText
                      ? []
                      : [
                    BoxShadow(
                        color: cs.primary.withOpacity(0.3),
                        blurRadius: 12,
                        offset: const Offset(0, 4))
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap:
                    widget.sending || !_hasText ? null : widget.onSend,
                    borderRadius: BorderRadius.circular(24),
                    child: Center(
                      child: widget.sending
                          ? SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white.withOpacity(0.8)),
                        ),
                      )
                          : Icon(Icons.send_rounded,
                          color: _hasText
                              ? Colors.white
                              : Colors.white.withOpacity(0.5),
                          size: 20),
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

/* ------------------------- PANTALLA DE SESIONES ------------------------- */
class SessionsPage extends StatefulWidget {
  final String baseUrl;
  final String? currentId;
  final void Function(String id) onPick;
  const SessionsPage({
    super.key,
    required this.baseUrl,
    this.currentId,
    required this.onPick,
  });
  @override
  State<SessionsPage> createState() => _SessionsPageState();
}

class _SessionsPageState extends State<SessionsPage>
    with TickerProviderStateMixin {
  late Future<List<Map<String, dynamic>>> _future;
  late AnimationController _listController;

  @override
  void initState() {
    super.initState();
    _future = _fetch();
    _listController = AnimationController(
        duration: const Duration(milliseconds: 600), vsync: this)
      ..forward();
  }

  @override
  void dispose() {
    _listController.dispose();
    super.dispose();
  }

  Future<List<Map<String, dynamic>>> _fetch() async {
    try {
      final r = await http.get(Uri.parse('${widget.baseUrl}/sessions'));
      if (r.statusCode != 200) return [];
      return (jsonDecode(r.body) as List).cast<Map<String, dynamic>>();
    } catch (_) {
      return [];
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: AppBar(
          backgroundColor: cs.surface.withOpacity(0.95),
          elevation: 0,
          leading: IconButton(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.arrow_back_ios_new_rounded)),
          title: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                      colors: [cs.secondary.withOpacity(0.2), cs.secondary.withOpacity(0.1)]),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.forum, color: cs.secondary, size: 20),
              ),
              const SizedBox(width: 12),
              const Text('Conversaciones',
                  style: TextStyle(fontWeight: FontWeight.w600)),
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
                ? [
              const Color(0xFF0F0F23),
              const Color(0xFF1A1A2E).withOpacity(0.8),
              const Color(0xFF16213E).withOpacity(0.6)
            ]
                : [
              const Color(0xFFF8FAFC),
              const Color(0xFFE2E8F0).withOpacity(0.3),
              const Color(0xFFCBD5E1).withOpacity(0.2)
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: FutureBuilder<List<Map<String, dynamic>>>(
            future: _future,
            builder: (context, snap) {
              if (!snap.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final items = snap.data!;
              if (items.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(colors: [
                            cs.primary.withOpacity(0.1),
                            cs.primary.withOpacity(0.05)
                          ]),
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: Icon(Icons.chat_bubble_outline,
                            size: 48, color: cs.primary.withOpacity(0.7)),
                      ),
                      const SizedBox(height: 20),
                      Text('No hay conversaciones',
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: cs.onSurface.withOpacity(0.7))),
                      const SizedBox(height: 8),
                      Text('Inicia una nueva conversación para comenzar',
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              color: cs.onSurface.withOpacity(0.5))),
                    ],
                  ),
                );
              }
              return ListView.builder(
                padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                itemCount: items.length,
                itemBuilder: (_, i) {
                  final s = items[i];
                  final isCurrent = s['id'] == widget.currentId;
                  final title = (s['title'] as String?)?.trim().isEmpty == true
                      ? 'Conversación'
                      : s['title'] as String;
                  final date = DateTime.fromMillisecondsSinceEpoch(
                      (s['createdAt'] as num).toInt());
                  return SlideTransition(
                    position: _listController.drive(
                      Tween(begin: const Offset(1.0, 0.0), end: Offset.zero)
                          .chain(CurveTween(
                        curve: Interval(
                          (i * 0.1).clamp(0.0, 1.0),
                          ((i * 0.1) + 0.3).clamp(0.0, 1.0),
                          curve: Curves.easeOutCubic,
                        ),
                      )),
                    ),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        gradient: isCurrent
                            ? LinearGradient(colors: [
                          cs.primary.withOpacity(0.15),
                          cs.primary.withOpacity(0.05)
                        ])
                            : LinearGradient(
                          colors: isDark
                              ? [
                            cs.surfaceVariant.withOpacity(0.6),
                            cs.surfaceVariant.withOpacity(0.3)
                          ]
                              : [
                            Colors.white.withOpacity(0.8),
                            Colors.white.withOpacity(0.4)
                          ],
                        ),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                            color: isCurrent
                                ? cs.primary.withOpacity(0.3)
                                : cs.outline.withOpacity(0.1),
                            width: isCurrent ? 1.5 : 1),
                        boxShadow: [
                          BoxShadow(
                              color: cs.shadow
                                  .withOpacity(isCurrent ? 0.15 : 0.05),
                              blurRadius: isCurrent ? 12 : 8,
                              offset: const Offset(0, 2))
                        ],
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () => widget.onPick(s['id'] as String),
                          borderRadius: BorderRadius.circular(16),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    gradient: isCurrent
                                        ? LinearGradient(colors: [
                                      cs.primary.withOpacity(0.2),
                                      cs.primary.withOpacity(0.1)
                                    ])
                                        : LinearGradient(colors: [
                                      cs.secondary.withOpacity(0.2),
                                      cs.secondary.withOpacity(0.1)
                                    ]),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(
                                      isCurrent
                                          ? Icons.check_circle
                                          : Icons.chat_bubble_outline,
                                      color: isCurrent
                                          ? cs.primary
                                          : cs.secondary,
                                      size: 20),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        title,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium
                                            ?.copyWith(
                                          fontWeight: isCurrent
                                              ? FontWeight.w600
                                              : FontWeight.w500,
                                          color: isCurrent
                                              ? cs.primary
                                              : cs.onSurface,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          Icon(Icons.access_time,
                                              size: 14,
                                              color: cs.onSurface
                                                  .withOpacity(0.5)),
                                          const SizedBox(width: 4),
                                          Text(
                                            _formatDate(date),
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodySmall
                                                ?.copyWith(
                                                color: cs.onSurface
                                                    .withOpacity(0.6)),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                Icon(Icons.arrow_forward_ios,
                                    size: 16,
                                    color: cs.onSurface.withOpacity(0.3)),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);
    if (difference.inDays == 0) {
      return 'Hoy ${TimeOfDay.fromDateTime(date).format(context)}';
    } else if (difference.inDays == 1) {
      return 'Ayer';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} días';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }
}
