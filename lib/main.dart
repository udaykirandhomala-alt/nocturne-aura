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
        iconTheme: const IconThemeData(color: IndigoCalmTheme.textPrimary),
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

// -------------------- 1. LOBBY SCREEN --------------------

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
                const SizedBox(width: 6),
                IconButton(
                  tooltip: 'Controls',
                  icon: const Icon(Icons.tune_rounded, color: IndigoCalmTheme.textPrimary),
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen())),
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
            const Text('Demo UI • Live backend & calling planned in Phase 2–4', style: TextStyle(color: IndigoCalmTheme.textSecondary, fontSize: 11)),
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

// -------------------- 2. INDIGO CALM CONTROL HUB (SETTINGS) --------------------

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _anonymousDefault = true;
  bool _showOnline = true;
  bool _showLastSeen = true;
  bool _msgAlerts = true;
  bool _friendAlerts = true;
  bool _callAlerts = true;
  String _language = 'English';
  final List<String> _blockedUsers = ['Stranger #214'];

  void _infoDialog(String title, String body) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: IndigoCalmTheme.surfaceCharcoal,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(title, style: const TextStyle(color: IndigoCalmTheme.textPrimary, fontSize: 18)),
        content: Text(body, style: const TextStyle(color: IndigoCalmTheme.textSecondary, fontSize: 14, height: 1.4)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Got it', style: TextStyle(color: IndigoCalmTheme.textPrimary))),
        ],
      ),
    );
  }

  void _confirmAction(String title, String message, String confirmLabel, VoidCallback onConfirm) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: IndigoCalmTheme.surfaceCharcoal,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(title, style: const TextStyle(color: IndigoCalmTheme.textPrimary, fontSize: 18)),
        content: Text(message, style: const TextStyle(color: IndigoCalmTheme.textSecondary, fontSize: 14)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel', style: TextStyle(color: IndigoCalmTheme.textSecondary))),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              onConfirm();
            },
            child: Text(confirmLabel, style: const TextStyle(color: IndigoCalmTheme.actionDanger)),
          ),
        ],
      ),
    );
  }

  void _showBlockedUsers() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: IndigoCalmTheme.surfaceCharcoal,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Blocked Users', style: TextStyle(color: IndigoCalmTheme.textPrimary, fontSize: 18)),
        content: _blockedUsers.isEmpty
            ? const Text('No one is blocked.', style: TextStyle(color: IndigoCalmTheme.textSecondary))
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: _blockedUsers
                    .map(
                      (u) => Row(
                        children: [
                          Expanded(child: Text(u, style: const TextStyle(color: IndigoCalmTheme.textPrimary))),
                          TextButton(
                            onPressed: () {
                              setState(() => _blockedUsers.remove(u));
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(SnackBar(backgroundColor: IndigoCalmTheme.surfacePill, content: Text('Unblocked $u.')));
                            },
                            child: const Text('Unblock', style: TextStyle(color: IndigoCalmTheme.statusOnline)),
                          ),
                        ],
                      ),
                    )
                    .toList(),
              ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close', style: TextStyle(color: IndigoCalmTheme.textPrimary))),
        ],
      ),
    );
  }

  Widget _bentoToggle({
    required IconData icon,
    required String label,
    required bool active,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
          decoration: BoxDecoration(
            color: active ? IndigoCalmTheme.bubbleSent.withValues(alpha: 0.78) : IndigoCalmTheme.surfaceCharcoal.withValues(alpha: 0.85),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: active ? Colors.white.withValues(alpha: 0.18) : Colors.white.withValues(alpha: 0.06),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, size: 20, color: active ? IndigoCalmTheme.textPrimary : IndigoCalmTheme.textSecondary),
                  const Spacer(),
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: active ? IndigoCalmTheme.statusOnline : Colors.white.withValues(alpha: 0.18),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(label, style: TextStyle(color: active ? IndigoCalmTheme.textPrimary : IndigoCalmTheme.textSecondary, fontSize: 13, fontWeight: FontWeight.w500)),
              Text(active ? 'On' : 'Off', style: const TextStyle(color: IndigoCalmTheme.textSecondary, fontSize: 11)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _pillAction({
    required IconData icon,
    required String label,
    required String value,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
        decoration: BoxDecoration(
          color: IndigoCalmTheme.surfaceCharcoal.withValues(alpha: 0.88),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
        ),
        child: Row(
          children: [
            Icon(icon, size: 19, color: IndigoCalmTheme.textSecondary),
            const SizedBox(width: 12),
            Text(label, style: const TextStyle(color: IndigoCalmTheme.textPrimary, fontSize: 14, fontWeight: FontWeight.w500)),
            const Spacer(),
            Text(value, style: const TextStyle(color: IndigoCalmTheme.textSecondary, fontSize: 12)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AmbientScaffold(
      glowAlignment: Alignment.topCenter,
      resizeToAvoidBottomInset: false,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new, size: 18, color: IndigoCalmTheme.textPrimary),
                  onPressed: () => Navigator.pop(context),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                    color: IndigoCalmTheme.surfaceCharcoal.withValues(alpha: 0.8),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
                  ),
                  child: const Text('Indigo Calm', style: TextStyle(color: IndigoCalmTheme.textSecondary, fontSize: 11)),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
              children: [
                // Profile Hero
                Center(
                  child: GestureDetector(
                    onTap: () => _infoDialog('Identity & Profile', 'Profile editing, unique username/ID, and photo upload will sync with your account backend in Phase 1–2.'),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(3),
                          decoration: const BoxDecoration(shape: BoxShape.circle, gradient: IndigoCalmTheme.prismGradient),
                          child: CircleAvatar(
                            radius: 36,
                            backgroundColor: IndigoCalmTheme.bgObsidian,
                            child: Icon(_anonymousDefault ? Icons.masks_outlined : Icons.person_outline, size: 32, color: IndigoCalmTheme.textPrimary),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _anonymousDefault ? 'Anonymous Mode' : 'Public Profile',
                          style: const TextStyle(color: IndigoCalmTheme.textPrimary, fontSize: 21, fontWeight: FontWeight.w500),
                        ),
                        const SizedBox(height: 3),
                        const Text('Tap avatar to edit identity', style: TextStyle(color: IndigoCalmTheme.textSecondary, fontSize: 12)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 26),
                // Bento Quick Toggles
                Row(
                  children: [
                    _bentoToggle(icon: Icons.visibility_off_outlined, label: 'Anonymous', active: _anonymousDefault, onTap: () => setState(() => _anonymousDefault = !_anonymousDefault)),
                    const SizedBox(width: 10),
                    _bentoToggle(icon: Icons.circle_outlined, label: 'Online', active: _showOnline, onTap: () => setState(() => _showOnline = !_showOnline)),
                    const SizedBox(width: 10),
                    _bentoToggle(icon: Icons.schedule_outlined, label: 'Last Seen', active: _showLastSeen, onTap: () => setState(() => _showLastSeen = !_showLastSeen)),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _bentoToggle(icon: Icons.chat_bubble_outline, label: 'Messages', active: _msgAlerts, onTap: () => setState(() => _msgAlerts = !_msgAlerts)),
                    const SizedBox(width: 10),
                    _bentoToggle(icon: Icons.person_add_alt_1_outlined, label: 'Friends', active: _friendAlerts, onTap: () => setState(() => _friendAlerts = !_friendAlerts)),
                    const SizedBox(width: 10),
                    _bentoToggle(icon: Icons.call_outlined, label: 'Calls', active: _callAlerts, onTap: () => setState(() => _callAlerts = !_callAlerts)),
                  ],
                ),
                const SizedBox(height: 24),
                // Capsule Preferences
                _pillAction(
                  icon: Icons.timer_outlined,
                  label: 'Message Expiry',
                  value: '48h / 60s',
                  onTap: () => _infoDialog(
                    'Global Message Expiry',
                    'Applies to all chats: unseen messages expire 48 hours after sending; seen messages expire 60 seconds after first view.\n\nScreenshots, copying, and external recordings cannot be completely prevented.',
                  ),
                ),
                _pillAction(
                  icon: Icons.block_outlined,
                  label: 'Blocked Users',
                  value: '${_blockedUsers.length}',
                  onTap: _showBlockedUsers,
                ),
                _pillAction(
                  icon: Icons.language,
                  label: 'Language',
                  value: _language,
                  onTap: () => setState(() => _language = _language == 'English' ? 'Telugu' : 'English'),
                ),
                _pillAction(
                  icon: Icons.security_outlined,
                  label: 'Security & Recovery',
                  value: 'Protected',
                  onTap: () => _infoDialog('Security & Recovery', 'Manage account recovery, active sessions, and security alerts once backend authentication is enabled.'),
                ),
                _pillAction(
                  icon: Icons.policy_outlined,
                  label: 'Community Guidelines',
                  value: 'Neutral',
                  onTap: () => _infoDialog(
                    'Community Guidelines',
                    'Maya Connect stays politically neutral. Respectful political discussion and debate are welcome, while harassment, threats, hate speech, impersonation, deceptive election info, and spam are not allowed.',
                  ),
                ),
                const SizedBox(height: 16),
                // Footer action capsules
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => _confirmAction(
                          'Log Out?',
                          'You can sign back in anytime with your account credentials.',
                          'Log Out',
                          () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(backgroundColor: IndigoCalmTheme.surfacePill, content: Text('Logged out (demo mode).'))),
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: IndigoCalmTheme.textPrimary,
                          side: BorderSide(color: Colors.white.withValues(alpha: 0.12)),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                        ),
                        child: const Text('Log Out', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => _confirmAction(
                          'Delete Account?',
                          'This will schedule deletion of your account and associated data.',
                          'Delete',
                          () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(backgroundColor: IndigoCalmTheme.surfacePill, content: Text('Account deletion requested (demo mode).'))),
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: IndigoCalmTheme.actionDanger,
                          side: BorderSide(color: IndigoCalmTheme.actionDanger.withValues(alpha: 0.45)),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                        ),
                        child: const Text('Delete Account', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// -------------------- 3. RANDOM CHAT SCREEN --------------------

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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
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
                    constraints: const BoxConstraints(maxWidth: 280),
                    decoration: BoxDecoration(color: m.isSent ? IndigoCalmTheme.bubbleSent : IndigoCalmTheme.surfaceCharcoal, borderRadius: BorderRadius.circular(18)),
                    child: Column(
                      crossAxisAlignment: m.isSent ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                      children: [
                        Text(m.text, style: const TextStyle(color: IndigoCalmTheme.textPrimary, fontSize: 15)),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.timer_outlined, size: 11, color: IndigoCalmTheme.textSecondary),
                            const SizedBox(width: 3),
                            Text(m.expiryLabel(now), style: const TextStyle(color: IndigoCalmTheme.textSecondary, fontSize: 10)),
                            if (m.isSent) ...[
                              const SizedBox(width: 6),
                              Text(label, style: TextStyle(color: m.status == DeliveryState.seen ? IndigoCalmTheme.statusOnline : IndigoCalmTheme.textSecondary, fontSize: 10)),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          GestureDetector(
            onTap: _nextPerson,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(color: IndigoCalmTheme.surfaceCharcoal, borderRadius: BorderRadius.circular(999)),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [Icon(Icons.skip_next_rounded, size: 16), SizedBox(width: 4), Text('Next Person', style: TextStyle(fontSize: 12))],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(color: IndigoCalmTheme.surfaceCharcoal.withValues(alpha: 0.92), borderRadius: BorderRadius.circular(999), border: Border.all(color: Colors.white.withValues(alpha: 0.08))),
              child: Row(
                children: [
                  const Icon(Icons.add, color: IndigoCalmTheme.textSecondary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      onTap: _scrollDown,
                      onSubmitted: (_) => _send(),
                      decoration: const InputDecoration(hintText: 'Message...', hintStyle: TextStyle(color: IndigoCalmTheme.textSecondary), border: InputBorder.none, isDense: true),
                    ),
                  ),
                  GestureDetector(
                    onTap: _send,
                    child: Container(padding: const EdgeInsets.all(8), decoration: const BoxDecoration(color: IndigoCalmTheme.bubbleSent, shape: BoxShape.circle), child: const Icon(Icons.send_rounded, size: 18)),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// -------------------- 4. VOICE & VIDEO CALL SCREENS --------------------

class VoiceCallScreen extends StatefulWidget {
  final RandomProfile profile;
  final String sessionId;
  const VoiceCallScreen({super.key, required this.profile, required this.sessionId});
  @override
  State<VoiceCallScreen> createState() => _VoiceCallScreenState();
}

class _VoiceCallScreenState extends State<VoiceCallScreen> {
  late RandomProfile _profile;
  late String _sessionId;
  Timer? _timer;
  int _seconds = 0;
  bool _muted = false;
  bool _speaker = false;

  @override
  void initState() {
    super.initState();
    _profile = widget.profile;
    _sessionId = widget.sessionId;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => setState(() => _seconds++));
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final time = '${(_seconds ~/ 60).toString().padLeft(2, '0')}:${(_seconds % 60).toString().padLeft(2, '0')}';
    return AmbientScaffold(
      glowAlignment: Alignment.center,
      resizeToAvoidBottomInset: false,
      child: Column(
        children: [
          const SizedBox(height: 24),
          Text('Voice Call • $_sessionId', style: const TextStyle(color: IndigoCalmTheme.textSecondary, fontSize: 13)),
          const Spacer(),
          Container(
            padding: const EdgeInsets.all(4),
            decoration: const BoxDecoration(shape: BoxShape.circle, gradient: IndigoCalmTheme.prismGradient),
            child: CircleAvatar(radius: 68, backgroundColor: IndigoCalmTheme.surfaceCharcoal, child: Text(_profile.name[0], style: const TextStyle(fontSize: 48, color: IndigoCalmTheme.textPrimary))),
          ),
          const SizedBox(height: 24),
          Text(_profile.name, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w500, color: IndigoCalmTheme.textPrimary)),
          const SizedBox(height: 4),
          Text('${_profile.country} • $time', style: const TextStyle(fontSize: 14, color: IndigoCalmTheme.textSecondary)),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.only(bottom: 28),
            child: CallControlDock(
              muted: _muted,
              speakerOn: _speaker,
              onToggleMute: () => setState(() => _muted = !_muted),
              onToggleSpeaker: () => setState(() => _speaker = !_speaker),
              onNext: () => setState(() { _profile = _pickRandomProfile(_profile.name); _sessionId = _generateSessionId(); _seconds = 0; }),
              onSwitchVideo: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => VideoCallScreen(profile: _profile, sessionId: _sessionId))),
              onEndCall: () => Navigator.pop(context),
            ),
          ),
        ],
      ),
    );
  }
}

class VideoCallScreen extends StatefulWidget {
  final RandomProfile profile;
  final String sessionId;
  const VideoCallScreen({super.key, required this.profile, required this.sessionId});
  @override
  State<VideoCallScreen> createState() => _VideoCallScreenState();
}

class _VideoCallScreenState extends State<VideoCallScreen> {
  late RandomProfile _profile;
  late String _sessionId;
  bool _muted = false;
  bool _cameraOff = false;

  @override
  void initState() {
    super.initState();
    _profile = widget.profile;
    _sessionId = widget.sessionId;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: IndigoCalmTheme.bgObsidian,
      resizeToAvoidBottomInset: false,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Container(
            decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF1A1448), Color(0xFF0A0C16), Color(0xFF050509)])),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircleAvatar(radius: 56, backgroundColor: IndigoCalmTheme.surfacePill, child: Text(_profile.name[0], style: const TextStyle(fontSize: 40, color: IndigoCalmTheme.textPrimary))),
                  const SizedBox(height: 12),
                  Text('${_profile.name} • $_sessionId', style: const TextStyle(color: IndigoCalmTheme.textSecondary, fontSize: 13)),
                ],
              ),
            ),
          ),
          SafeArea(
            child: Align(
              alignment: Alignment.topRight,
              child: Container(
                margin: const EdgeInsets.only(top: 16, right: 16),
                width: 96,
                height: 136,
                decoration: BoxDecoration(color: IndigoCalmTheme.surfaceCharcoal, borderRadius: BorderRadius.circular(18), border: Border.all(color: Colors.white.withValues(alpha: 0.14))),
                child: Icon(_cameraOff ? Icons.videocam_off_outlined : Icons.person_outline, color: IndigoCalmTheme.textSecondary, size: 32),
              ),
            ),
          ),
          SafeArea(
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 28),
                child: CallControlDock(
                  muted: _muted,
                  speakerOn: !_cameraOff,
                  isVideo: true,
                  onToggleMute: () => setState(() => _muted = !_muted),
                  onToggleSpeaker: () => setState(() => _cameraOff = !_cameraOff),
                  onNext: () => setState(() { _profile = _pickRandomProfile(_profile.name); _sessionId = _generateSessionId(); }),
                  onSwitchVideo: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => VoiceCallScreen(profile: _profile, sessionId: _sessionId))),
                  onEndCall: () => Navigator.pop(context),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class CallControlDock extends StatelessWidget {
  final bool muted;
  final bool speakerOn;
  final bool isVideo;
  final VoidCallback onToggleMute;
  final VoidCallback onToggleSpeaker;
  final VoidCallback onNext;
  final VoidCallback onSwitchVideo;
  final VoidCallback onEndCall;

  const CallControlDock({
    super.key,
    required this.muted,
    required this.speakerOn,
    this.isVideo = false,
    required this.onToggleMute,
    required this.onToggleSpeaker,
    required this.onNext,
    required this.onSwitchVideo,
    required this.onEndCall,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(color: IndigoCalmTheme.surfaceCharcoal.withValues(alpha: 0.82), borderRadius: BorderRadius.circular(999), border: Border.all(color: Colors.white.withValues(alpha: 0.08))),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(onPressed: onToggleMute, icon: Icon(muted ? Icons.mic_off : Icons.mic_none)),
              IconButton(onPressed: onToggleSpeaker, icon: Icon(isVideo ? (speakerOn ? Icons.videocam_outlined : Icons.videocam_off_outlined) : (speakerOn ? Icons.volume_up : Icons.volume_up_outlined))),
              IconButton(onPressed: onSwitchVideo, icon: Icon(isVideo ? Icons.call_outlined : Icons.videocam_outlined)),
              IconButton(onPressed: onNext, icon: const Icon(Icons.skip_next_rounded)),
              const SizedBox(width: 6),
              Container(
                decoration: const BoxDecoration(color: IndigoCalmTheme.actionDanger, shape: BoxShape.circle),
                child: IconButton(onPressed: onEndCall, icon: const Icon(Icons.call_end, color: Colors.white)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
