import 'dart:async';
import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';

void main() => runApp(const MayaConnectApp());

class IndigoCalmTheme {
  static const Color bgObsidian = Color(0xFF050509);
  static const Color glowIndigo = Color(0xFF1A1448);
  static const Color glowPurple = Color(0xFF120E30);
  static const Color surfaceCharcoal = Color(0xFF15161E);
  static const Color surfacePill = Color(0xFF202230);
  static const Color bubbleSent = Color(0xFF282068);
  static const Color textPrimary = Color(0xFFF1F3F5);
  static const Color textSecondary = Color(0xFF9296A8);
  static const Color statusOnline = Color(0xFF34C759);
  static const Color actionDanger = Color(0xFFD93848);

  static const SweepGradient prismGradient = SweepGradient(
    colors: [
      Color(0xFF6366F1),
      Color(0xFF4285F4),
      Color(0xFF34A853),
      Color(0xFFFBBC05),
      Color(0xFFEA4335),
      Color(0xFF6366F1),
    ],
  );
}

enum MatchMode { chat, voice, video }
enum IdentityMode { anonymous, profile }
enum DeliveryState { sending, delivered, seen }

class RandomProfile {
  final String name;
  final String country;
  final String tag;
  const RandomProfile(this.name, this.country, this.tag);
}

const List<RandomProfile> _sampleProfiles = [
  RandomProfile('Stranger #408', 'India', 'Music & Travel'),
  RandomProfile('Alex', 'Canada', 'Late night chat'),
  RandomProfile('Kira', 'Japan', 'Gaming & Anime'),
  RandomProfile('Rohan', 'India', 'Tech & Movies'),
  RandomProfile('Elena', 'Germany', 'Books & Coffee'),
  RandomProfile('Sam', 'UK', 'Just talking'),
];

RandomProfile _pickRandomProfile([String? exclude]) {
  final pool = _sampleProfiles.where((p) => p.name != exclude).toList();
  return pool[Random().nextInt(pool.length)];
}

String _generateSessionId() {
  const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  final rng = Random();
  return 'MC-${List.generate(6, (_) => chars[rng.nextInt(chars.length)]).join()}';
}

void _dismissKeyboard() => FocusManager.instance.primaryFocus?.unfocus();

class MayaConnectApp extends StatelessWidget {
  const MayaConnectApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Maya Connect',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: IndigoCalmTheme.bgObsidian,
        colorScheme: const ColorScheme.dark(
          surface: IndigoCalmTheme.surfaceCharcoal,
          primary: IndigoCalmTheme.bubbleSent,
        ),
      ),
      home: const MatchLobbyScreen(),
    );
  }
}

class AmbientScaffold extends StatelessWidget {
  final Widget child;
  final Alignment glowAlignment;
  final bool resizeToAvoidBottomInset;

  const AmbientScaffold({
    super.key,
    required this.child,
    this.glowAlignment = Alignment.bottomCenter,
    this.resizeToAvoidBottomInset = true,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: IndigoCalmTheme.bgObsidian,
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
      body: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: glowAlignment,
                  radius: 1.2,
                  colors: [
                    IndigoCalmTheme.glowIndigo.withValues(alpha: 0.72),
                    IndigoCalmTheme.glowPurple.withValues(alpha: 0.35),
                    IndigoCalmTheme.bgObsidian,
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: SizedBox(width: double.infinity, height: double.infinity, child: child),
          ),
        ],
      ),
    );
  }
}

class MatchLobbyScreen extends StatefulWidget {
  const MatchLobbyScreen({super.key});
  @override
  State<MatchLobbyScreen> createState() => _MatchLobbyScreenState();
}

class _MatchLobbyScreenState extends State<MatchLobbyScreen> {
  MatchMode _selectedMode = MatchMode.chat;
  IdentityMode _identityMode = IdentityMode.anonymous;
  bool _searching = false;
  Timer? _searchTimer;

  void _startMatching() {
    _dismissKeyboard();
    setState(() => _searching = true);
    _searchTimer?.cancel();
    _searchTimer = Timer(const Duration(milliseconds: 1400), () {
      if (!mounted) return;
      final profile = _pickRandomProfile();
      final sessionId = _generateSessionId();
      setState(() => _searching = false);

      final Widget page = _selectedMode == MatchMode.chat
          ? ChatScreen(profile: profile, sessionId: sessionId)
          : _selectedMode == MatchMode.voice
              ? VoiceCallScreen(profile: profile, sessionId: sessionId)
              : VideoCallScreen(profile: profile, sessionId: sessionId);
      Navigator.push(context, MaterialPageRoute(builder: (_) => page));
    });
  }

  void _cancelMatching() {
    _searchTimer?.cancel();
    setState(() => _searching = false);
  }

  @override
  void dispose() {
    _searchTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final modeLabel = _selectedMode.name[0].toUpperCase() + _selectedMode.name.substring(1);
    return AmbientScaffold(
      resizeToAvoidBottomInset: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Column(
          children: [
            Row(
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Maya Connect', style: TextStyle(color: IndigoCalmTheme.textPrimary, fontSize: 20, fontWeight: FontWeight.w600)),
                    Text('From Strangers to Friends', style: TextStyle(color: IndigoCalmTheme.textSecondary, fontSize: 11)),
                  ],
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: IndigoCalmTheme.surfaceCharcoal,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.timer_outlined, size: 13, color: IndigoCalmTheme.textSecondary),
                      SizedBox(width: 4),
                      Text('48h / 60s', style: TextStyle(color: IndigoCalmTheme.textSecondary, fontSize: 11)),
                    ],
                  ),
                ),
              ],
            ),
            const Spacer(),
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              padding: EdgeInsets.all(_searching ? 6 : 3),
              decoration: const BoxDecoration(shape: BoxShape.circle, gradient: IndigoCalmTheme.prismGradient),
              child: CircleAvatar(
                radius: _searching ? 62 : 54,
                backgroundColor: IndigoCalmTheme.bgObsidian,
                child: _searching
                    ? const SizedBox(width: 30, height: 30, child: CircularProgressIndicator(strokeWidth: 2.5, color: IndigoCalmTheme.textPrimary))
                    : Icon(_identityMode == IdentityMode.anonymous ? Icons.masks_outlined : Icons.public_rounded, size: 46, color: IndigoCalmTheme.textPrimary),
              ),
            ),
            const SizedBox(height: 24),
            Text(_searching ? 'Finding someone online...' : 'Meet someone new', style: const TextStyle(color: IndigoCalmTheme.textPrimary, fontSize: 26, fontWeight: FontWeight.w500)),
            const SizedBox(height: 8),
            Text(
              _searching ? 'Pairing via ${_selectedMode.name} as ${_identityMode.name}' : 'Choose your identity and start a protected session',
              textAlign: TextAlign.center,
              style: const TextStyle(color: IndigoCalmTheme.textSecondary, fontSize: 14),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(color: IndigoCalmTheme.surfaceCharcoal, borderRadius: BorderRadius.circular(999)),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _ModeTab(label: 'Anonymous', icon: Icons.visibility_off_outlined, selected: _identityMode == IdentityMode.anonymous, onTap: () => setState(() => _identityMode = IdentityMode.anonymous)),
                  _ModeTab(label: 'Profile', icon: Icons.person_outline, selected: _identityMode == IdentityMode.profile, onTap: () => setState(() => _identityMode = IdentityMode.profile)),
                ],
              ),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(color: IndigoCalmTheme.surfaceCharcoal, borderRadius: BorderRadius.circular(999)),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _ModeTab(label: 'Chat', icon: Icons.chat_bubble_outline, selected: _selectedMode == MatchMode.chat, onTap: () => setState(() => _selectedMode = MatchMode.chat)),
                  _ModeTab(label: 'Voice', icon: Icons.call_outlined, selected: _selectedMode == MatchMode.voice, onTap: () => setState(() => _selectedMode = MatchMode.voice)),
                  _ModeTab(label: 'Video', icon: Icons.videocam_outlined, selected: _selectedMode == MatchMode.video, onTap: () => setState(() => _selectedMode = MatchMode.video)),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                onPressed: _searching ? _cancelMatching : _startMatching,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _searching ? IndigoCalmTheme.actionDanger : IndigoCalmTheme.bubbleSent,
                  foregroundColor: IndigoCalmTheme.textPrimary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                  elevation: 0,
                ),
                child: Text(_searching ? 'Cancel Search' : 'Start Random $modeLabel', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
              ),
            ),
            const SizedBox(height: 10),
            const Text('Demo UI • Voice/video & live backend planned in Phase 2–4', style: TextStyle(color: IndigoCalmTheme.textSecondary, fontSize: 11)),
          ],
        ),
      ),
    );
  }
}

class _ModeTab extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;
  const _ModeTab({required this.label, required this.icon, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(color: selected ? IndigoCalmTheme.surfacePill : Colors.transparent, borderRadius: BorderRadius.circular(999)),
        child: Row(
          children: [
            Icon(icon, size: 16, color: selected ? IndigoCalmTheme.textPrimary : IndigoCalmTheme.textSecondary),
            const SizedBox(width: 6),
            Text(label, style: TextStyle(color: selected ? IndigoCalmTheme.textPrimary : IndigoCalmTheme.textSecondary, fontSize: 13, fontWeight: selected ? FontWeight.w600 : FontWeight.w400)),
          ],
        ),
      ),
    );
  }
}

class ChatMessage {
  final String text;
  final bool isSent;
  final DateTime sentAt;
  DeliveryState status;
  DateTime? firstSeenAt;

  ChatMessage({required this.text, required this.isSent, required this.sentAt, this.status = DeliveryState.sending, this.firstSeenAt});

  bool isExpired(DateTime now) => firstSeenAt != null ? now.difference(firstSeenAt!).inSeconds >= 60 : now.difference(sentAt).inHours >= 48;

  String expiryLabel(DateTime now) {
    if (firstSeenAt != null) return '${(60 - now.difference(firstSeenAt!).inSeconds).clamp(0, 60)}s';
    return '${(48 - now.difference(sentAt).inHours).clamp(0, 48)}h';
  }
}

class ChatScreen extends StatefulWidget {
  final RandomProfile profile;
  final String sessionId;
  const ChatScreen({super.key, required this.profile, required this.sessionId});
  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _controller = TextEditingController();
  final _scroll = ScrollController();
  late RandomProfile _profile;
  late String _sessionId;
  late List<ChatMessage> _messages;
  bool _friendSent = false;
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _profile = widget.profile;
    _sessionId = widget.sessionId;
    _resetMessages();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      final now = DateTime.now();
      setState(() => _messages.removeWhere((m) => m.isExpired(now)));
    });
  }

  void _resetMessages() {
    final now = DateTime.now();
    _messages = [ChatMessage(text: 'Session $_sessionId • Connected with ${_profile.name} (${_profile.country}).', isSent: false, sentAt: now, status: DeliveryState.seen, firstSeenAt: now)];
  }

  void _scrollDown() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) _scroll.animateTo(_scroll.position.maxScrollExtent, duration: const Duration(milliseconds: 220), curve: Curves.easeOut);
    });
  }

  void _send() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    final msg = ChatMessage(text: text, isSent: true, sentAt: DateTime.now());
    setState(() {
      _messages.add(msg);
      _controller.clear();
    });
    _scrollDown();
    Future.delayed(const Duration(milliseconds: 600), () {
      if (mounted) setState(() => msg.status = DeliveryState.delivered);
    });
    Future.delayed(const Duration(milliseconds: 2400), () {
      if (mounted) {
        setState(() {
          msg.status = DeliveryState.seen;
          msg.firstSeenAt ??= DateTime.now();
        });
      }
    });
  }

  void _nextPerson() {
    _dismissKeyboard();
    setState(() {
      _profile = _pickRandomProfile(_profile.name);
      _sessionId = _generateSessionId();
      _friendSent = false;
      _resetMessages();
    });
    _scrollDown();
  }

  void _openCall(Widget page) {
    _dismissKeyboard();
    Future.delayed(const Duration(milliseconds: 80), () {
      if (mounted) Navigator.push(context, MaterialPageRoute(builder: (_) => page));
    });
  }

  void _safetyDialog(String action) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: IndigoCalmTheme.surfaceCharcoal,
        title: Text('$action ${_profile.name}?', style: const TextStyle(color: IndigoCalmTheme.textPrimary)),
        content: Text(
          action == 'Block' ? 'They will no longer be able to match or message you.' : 'Moderation will review this report under community guidelines.',
          style: const TextStyle(color: IndigoCalmTheme.textSecondary, fontSize: 14),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel', style: TextStyle(color: IndigoCalmTheme.textSecondary))),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(backgroundColor: IndigoCalmTheme.surfacePill, content: Text('${action}ed ${_profile.name}.')));
              _nextPerson();
            },
            child: Text(action, style: const TextStyle(color: IndigoCalmTheme.actionDanger)),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    return AmbientScaffold(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
            child: Row(
              children: [
                IconButton(icon: const Icon(Icons.arrow_back_ios_new, size: 18), onPressed: () { _dismissKeyboard(); Navigator.pop(context); }),
                CircleAvatar(radius: 18, backgroundColor: IndigoCalmTheme.surfacePill, child: Text(_profile.name[0], style: const TextStyle(color: IndigoCalmTheme.textPrimary))),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_profile.name, overflow: TextOverflow.ellipsis, style: const TextStyle(color: IndigoCalmTheme.textPrimary, fontSize: 15, fontWeight: FontWeight.w600)),
                      Text('${_profile.country} • ${_profile.tag}', overflow: TextOverflow.ellipsis, style: const TextStyle(color: IndigoCalmTheme.textSecondary, fontSize: 11)),
                    ],
                  ),
                ),
                IconButton(
                  icon: Icon(_friendSent ? Icons.how_to_reg : Icons.person_add_alt_1_outlined, color: _friendSent ? IndigoCalmTheme.statusOnline : IndigoCalmTheme.textPrimary),
                  onPressed: () => setState(() => _friendSent = true),
                ),
                IconButton(icon: const Icon(Icons.call_outlined), onPressed: () => _openCall(VoiceCallScreen(profile: _profile, sessionId: _sessionId))),
                PopupMenuButton<String>(
                  color: IndigoCalmTheme.surfaceCharcoal,
                  onSelected: (v) {
                    if (v == 'video') _openCall(VideoCallScreen(profile: _profile, sessionId: _sessionId));
                    if (v == 'block') _safetyDialog('Block');
                    if (v == 'report') _safetyDialog('Report');
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'video', child: Text('Video Call')),
                    PopupMenuItem(value: 'block', child: Text('Block User')),
                    PopupMenuItem(value: 'report', child: Text('Report User')),
                  ],
                ),
              ],
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            color: IndigoCalmTheme.surfaceCharcoal.withValues(alpha: 0.7),
            child: const Text('Unseen expire in 48h • Seen expire in 60s • Screenshots cannot be fully prevented', textAlign: TextAlign.center, style: TextStyle(color: IndigoCalmTheme.textSecondary, fontSize: 10.5)),
          ),
          Expanded(
            child: ListView.builder(
              controller: _scroll,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              itemCount: _messages.length,
              itemBuilder: (_, i) {
                final m = _messages[i];
                final label = m.status == DeliveryState.sending ? 'Sending' : m.status == DeliveryState.delivered ? 'Delivered' : 'Seen';
                return Align(
                  alignment: m.isSent ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    padding: const EdgeInsets.fromLTRB(14, 10, 14, 7),
                    constraints: const BoxConstrain: ElevatedButton(
                onPressed: _searching ? _cancelMatching : _startMatching,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _searching ? IndigoCalmTheme.actionDanger : IndigoCalmTheme.bubbleSent,
                  foregroundColor: IndigoCalmTheme.textPrimary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                  elevation: 0,
                ),
                child: Text(_searching ? 'Cancel Search' : 'Start Random $modeLabel', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
              ),
            ),
            const SizedBox(height: 10),
            const Text('Demo UI • Voice/video & live backend planned in Phase 2–4', style: TextStyle(color: IndigoCalmTheme.textSecondary, fontSize: 11)),
          ],
        ),
      ),
    );
  }
}

class _ModeTab extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;
  const _ModeTab({required this.label, required this.icon, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(color: selected ? IndigoCalmTheme.surfacePill : Colors.transparent, borderRadius: BorderRadius.circular(999)),
        child: Row(
          children: [
            Icon(icon, size: 16, color: selected ? IndigoCalmTheme.textPrimary : IndigoCalmTheme.textSecondary),
            const SizedBox(width: 6),
            Text(label, style: TextStyle(color: selected ? IndigoCalmTheme.textPrimary : IndigoCalmTheme.textSecondary, fontSize: 13, fontWeight: selected ? FontWeight.w600 : FontWeight.w400)),
          ],
        ),
      ),
    );
  }
}

class ChatMessage {
  final String text;
  final bool isSent;
  final DateTime sentAt;
  DeliveryState status;
  DateTime? firstSeenAt;

  ChatMessage({required this.text, required this.isSent, required this.sentAt, this.status = DeliveryState.sending, this.firstSeenAt});

  bool isExpired(DateTime now) => firstSeenAt != null ? now.difference(firstSeenAt!).inSeconds >= 60 : now.difference(sentAt).inHours >= 48;

  String expiryLabel(DateTime now) {
    if (firstSeenAt != null) return '${(60 - now.difference(firstSeenAt!).inSeconds).clamp(0, 60)}s';
    return '${(48 - now.difference(sentAt).inHours).clamp(0, 48)}h';
  }
}

class ChatScreen extends StatefulWidget {
  final RandomProfile profile;
  final String sessionId;
  const ChatScreen({super.key, required this.profile, required this.sessionId});
  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _controller = TextEditingController();
  final _scroll = ScrollController();
  late RandomProfile _profile;
  late String _sessionId;
  late List<ChatMessage> _messages;
  bool _friendSent = false;
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _profile = widget.profile;
    _sessionId = widget.sessionId;
    _resetMessages();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      final now = DateTime.now();
      setState(() => _messages.removeWhere((m) => m.isExpired(now)));
    });
  }

  void _resetMessages() {
    final now = DateTime.now();
    _messages = [ChatMessage(text: 'Session $_sessionId • Connected with ${_profile.name} (${_profile.country}).', isSent: false, sentAt: now, status: DeliveryState.seen, firstSeenAt: now)];
  }

  void _scrollDown() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) _scroll.animateTo(_scroll.position.maxScrollExtent, duration: const Duration(milliseconds: 220), curve: Curves.easeOut);
    });
  }

  void _send() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    final msg = ChatMessage(text: text, isSent: true, sentAt: DateTime.now());
    setState(() {
      _messages.add(msg);
      _controller.clear();
    });
    _scrollDown();
    Future.delayed(const Duration(milliseconds: 600), () {
      if (mounted) setState(() => msg.status = DeliveryState.delivered);
    });
    Future.delayed(const Duration(milliseconds: 2400), () {
      if (mounted) {
        setState(() {
          msg.status = DeliveryState.seen;
          msg.firstSeenAt ??= DateTime.now();
        });
      }
    });
  }

  void _nextPerson() {
    _dismissKeyboard();
    setState(() {
      _profile = _pickRandomProfile(_profile.name);
      _sessionId = _generateSessionId();
      _friendSent = false;
      _resetMessages();
    });
    _scrollDown();
  }

  void _openCall(Widget page) {
    _dismissKeyboard();
    Future.delayed(const Duration(milliseconds: 80), () {
      if (mounted) Navigator.push(context, MaterialPageRoute(builder: (_) => page));
    });
  }

  void _safetyDialog(String action) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: IndigoCalmTheme.surfaceCharcoal,
        title: Text('$action${_profile.name}?', style: const TextStyle(color: IndigoCalmTheme.textPrimary)),
        content: Text(
          action == 'Block' ? 'They will no longer be able to match or message you.' : 'Moderation will review this report under community guidelines.',
          style: const TextStyle(color: IndigoCalmTheme.textSecondary, fontSize: 14),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel', style: TextStyle(color: IndigoCalmTheme.textSecondary))),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(backgroundColor: IndigoCalmTheme.surfacePill, content: Text('${action}ed${_profile.name}.')));
              _nextPerson();
            },
            child: Text(action, style: const TextStyle(color: IndigoCalmTheme.actionDanger)),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    return AmbientScaffold(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
            child: Row(
              children: [
                IconButton(icon: const Icon(Icons.arrow_back_ios_new, size: 18), onPressed: () { _dismissKeyboard(); Navigator.pop(context); }),
                CircleAvatar(radius: 18, backgroundColor: IndigoCalmTheme.surfacePill, child: Text(_profile.name[0], style: const TextStyle(color: IndigoCalmTheme.textPrimary))),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_profile.name, overflow: TextOverflow.ellipsis, style: const TextStyle(color: IndigoCalmTheme.textPrimary, fontSize: 15, fontWeight: FontWeight.w600)),
                      Text('${_profile.country} •${_profile.tag}', overflow: TextOverflow.ellipsis, style: const TextStyle(color: IndigoCalmTheme.textSecondary, fontSize: 11)),
                    ],
                  ),
                ),
                IconButton(
                  icon: Icon(_friendSent ? Icons.how_to_reg : Icons.person_add_alt_1_outlined, color: _friendSent ? IndigoCalmTheme.statusOnline : IndigoCalmTheme.textPrimary),
                  onPressed: () => setState(() => _friendSent = true),
                ),
                IconButton(icon: const Icon(Icons.call_outlined), onPressed: () => _openCall(VoiceCallScreen(profile: _profile, sessionId: _sessionId))),
                PopupMenuButton<String>(
                  color: IndigoCalmTheme.surfaceCharcoal,
                  onSelected: (v) {
                    if (v == 'video') _openCall(VideoCallScreen(profile: _profile, sessionId: _sessionId));
                    if (v == 'block') _safetyDialog('Block');
                    if (v == 'report') _safetyDialog('Report');
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'video', child: Text('Video Call')),
                    PopupMenuItem(value: 'block', child: Text('Block User')),
                    PopupMenuItem(value: 'report', child: Text('Report User')),
                  ],
                ),
              ],
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            color: IndigoCalmTheme.surfaceCharcoal.withValues(alpha: 0.7),
            child: const Text('Unseen expire in 48h • Seen expire in 60s • Screenshots cannot be fully prevented', textAlign: TextAlign.center, style: TextStyle(color: IndigoCalmTheme.textSecondary, fontSize: 10.5)),
          ),
          Expanded(
            child: ListView.builder(
              controller: _scroll,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              itemCount: _messages.length,
              itemBuilder: (_, i) {
                final m = _messages[i];
                final label = m.status == DeliveryState.sending ? 'Sending' : m.status == DeliveryState.delivered ? 'Delivered' : 'Seen';
                return Align(
                  alignment: m.isSent ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    padding: const EdgeInsets.fromLTRB(14, 10, 14, 7),
                    constraints: const BoxConstraints(mius.circular(999),
                border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _ModeTab(
                    label: 'Anonymous',
                    icon: Icons.visibility_off_outlined,
                    selected: _identityMode == IdentityMode.anonymous,
                    onTap: () => setState(() => _identityMode = IdentityMode.anonymous),
                  ),
                  _ModeTab(
                    label: 'Profile',
                    icon: Icons.person_outline,
                    selected: _identityMode == IdentityMode.profile,
                    onTap: () => setState(() => _identityMode = IdentityMode.profile),
                  ),
                ],
              ),
            ),
            const Spacer(),
            // Mode selector pill
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: IndigoCalmTheme.surfaceCharcoal,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _ModeTab(
                    label: 'Chat',
                    icon: Icons.chat_bubble_outline,
                    selected: _selectedMode == MatchMode.chat,
                    onTap: () => setState(() => _selectedMode = MatchMode.chat),
                  ),
                  _ModeTab(
                    label: 'Voice',
                    icon: Icons.call_outlined,
                    selected: _selectedMode == MatchMode.voice,
                    onTap: () => setState(() => _selectedMode = MatchMode.voice),
                  ),
                  _ModeTab(
                    label: 'Video',
                    icon: Icons.videocam_outlined,
                    selected: _selectedMode == MatchMode.video,
                    onTap: () => setState(() => _selectedMode = MatchMode.video),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // Start / Cancel button
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                onPressed: _searching ? _cancelMatching : _startMatching,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _searching
                      ? IndigoCalmTheme.actionDanger
                      : IndigoCalmTheme.bubbleSent,
                  foregroundColor: IndigoCalmTheme.textPrimary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(999),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  _searching
                      ? 'Cancel Search'
                      : 'Start Random ${_selectedMode.name[0].toUpperCase()}${_selectedMode.name.substring(1)}',
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                ),
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Demo UI • Voice/video & live backend planned in Phase 2–4',
              textAlign: TextAlign.center,
              style: TextStyle(color: IndigoCalmTheme.textSecondary, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}

class _ModeTab extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _ModeTab({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? IndigoCalmTheme.surfacePill : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 16,
              color: selected ? IndigoCalmTheme.textPrimary : IndigoCalmTheme.textSecondary,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: selected ? IndigoCalmTheme.textPrimary : IndigoCalmTheme.textSecondary,
                fontSize: 13,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// -------------------- 2. RANDOM CHAT SCREEN --------------------

class ChatMessage {
  final String id;
  final String text;
  final bool isSent;
  final DateTime sentAt;
  DeliveryState status;
  DateTime? firstSeenAt;

  ChatMessage({
    required this.id,
    required this.text,
    required this.isSent,
    required this.sentAt,
    this.status = DeliveryState.sending,
    this.firstSeenAt,
  });

  bool isExpired(DateTime now) {
    if (firstSeenAt != null) {
      return now.difference(firstSeenAt!).inSeconds >= 60;
    }
    return now.difference(sentAt).inHours >= 48;
  }

  String expiryLabel(DateTime now) {
    if (firstSeenAt != null) {
      final left = (60 - now.difference(firstSeenAt!).inSeconds).clamp(0, 60);
      return '${left}s';
    }
    final hoursLeft = (48 - now.difference(sentAt).inHours).clamp(0, 48);
    return '${hoursLeft}h';
  }
}

class ChatScreen extends StatefulWidget {
  final RandomProfile profile;
  final String sessionId;
  final IdentityMode identityMode;

  const ChatScreen({
    super.key,
    required this.profile,
    required this.sessionId,
    required this.identityMode,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  late RandomProfile _profile;
  late String _sessionId;
  late List<ChatMessage> _messages;
  bool _friendRequestSent = false;
  Timer? _expiryTicker;

  @override
  void initState() {
    super.initState();
    _profile = widget.profile;
    _sessionId = widget.sessionId;
    _initSessionMessages();

    _expiryTicker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      final now = DateTime.now();
      setState(() {
        _messages.removeWhere((m) => m.isExpired(now));
      });
    });
  }

  void _initSessionMessages() {
    final now = DateTime.now();
    _messages = [
      ChatMessage(
        id: 'sys-${now.millisecondsSinceEpoch}',
        text: 'Session $_sessionId • Connected with ${_profile.name} (${_profile.country}).',
        isSent: false,
        sentAt: now,
        status: DeliveryState.seen,
        firstSeenAt: now,
      ),
    ];
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _sendMessage() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    final now = DateTime.now();
    final msg = ChatMessage(
      id: 'm-${now.microsecondsSinceEpoch}',
      text: text,
      isSent: true,
      sentAt: now,
      status: DeliveryState.sending,
    );

    setState(() {
      _messages.add(msg);
      _controller.clear();
    });
    _scrollToBottom();

    // Simulate delivery -> seen transitions (48h -> 60s expiry rule)
    Future.delayed(const Duration(milliseconds: 600), () {
      if (!mounted) return;
      setState(() => msg.status = DeliveryState.delivered);
    });
    Future.delayed(const Duration(milliseconds: 2400), () {
      if (!mounted) return;
      setState(() {
        msg.status = DeliveryState.seen;
        msg.firstSeenAt ??= DateTime.now();
      });
    });
  }

  void _nextRandomPerson() {
    _dismissKeyboard();
    setState(() {
      _profile = _pickRandomProfile(_profile.name);
      _sessionId = _generateSessionId();
      _friendRequestSent = false;
      _initSessionMessages();
    });
    _scrollToBottom();
  }

  void _openCall(Widget screen) {
    _dismissKeyboard();
    Future.delayed(const Duration(milliseconds: 80), () {
      if (!mounted) return;
      Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
    });
  }

  void _showSafetyDialog(String action) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: IndigoCalmTheme.surfaceCharcoal,
        title: Text('$action ${_profile.name}?', style: const TextStyle(color: IndigoCalmTheme.textPrimary)),
        content: Text(
          action == 'Block'
              ? 'They will no longer be able to match or message you.'
              : 'Our moderation team will review this report under Maya Connect community guidelines.',
          style: const TextStyle(color: IndigoCalmTheme.textSecondary, fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: IndigoCalmTheme.textSecondary)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  backgroundColor: IndigoCalmTheme.surfacePill,
                  contentrching
                      ? NocturneTheme.actionDanger
                      : NocturneTheme.bubbleSent,
                  foregroundColor: NocturneTheme.textPrimary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(999),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  _searching ? 'Cancel Search' : 'Start Random ${_selectedMode.name[0].toUpperCase()}${_selectedMode.name.substring(1)}',
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                ),
              ),
            ),
            const SizedBox(height: 
