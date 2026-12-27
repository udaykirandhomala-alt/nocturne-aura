import 'dart:async';
import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';

void main() {
  runApp(const NocturneAuraApp());
}

class NocturneTheme {
  static const Color bgObsidian = Color(0xFF050507);
  static const Color glowIndigo = Color(0xFF0F1A3D);
  static const Color surfaceCharcoal = Color(0xFF16171B);
  static const Color surfacePill = Color(0xFF20222A);
  static const Color bubbleSent = Color(0xFF1E2D5E);
  static const Color textPrimary = Color(0xFFF1F3F5);
  static const Color textSecondary = Color(0xFF8E929F);
  static const Color statusOnline = Color(0xFF34C759);
  static const Color actionDanger = Color(0xFFD93848);

  static const SweepGradient prismGradient = SweepGradient(
    colors: [
      Color(0xFF4285F4),
      Color(0xFF34A853),
      Color(0xFFFBBC05),
      Color(0xFFEA4335),
      Color(0xFF4285F4),
    ],
  );
}

enum MatchMode { chat, voice, video }

class RandomProfile {
  final String name;
  final String tag;
  final String country;

  const RandomProfile(this.name, this.tag, this.country);
}

const List<RandomProfile> _sampleProfiles = [
  RandomProfile('Stranger #408', 'Music & Travel', 'India'),
  RandomProfile('Alex', 'Late night chat', 'Canada'),
  RandomProfile('Kira', 'Gaming & Anime', 'Japan'),
  RandomProfile('Rohan', 'Tech & Movies', 'India'),
  RandomProfile('Elena', 'Books & Coffee', 'Germany'),
  RandomProfile('Sam', 'Just talking', 'UK'),
];

RandomProfile _pickRandomProfile([String? excludeName]) {
  final rng = Random();
  final pool = _sampleProfiles.where((p) => p.name != excludeName).toList();
  return pool[rng.nextInt(pool.length)];
}

class NocturneAuraApp extends StatelessWidget {
  const NocturneAuraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Nocturne Aura',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: NocturneTheme.bgObsidian,
        colorScheme: const ColorScheme.dark(
          surface: NocturneTheme.surfaceCharcoal,
          primary: NocturneTheme.bubbleSent,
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
      backgroundColor: NocturneTheme.bgObsidian,
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
      body: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: glowAlignment,
                  radius: 1.15,
                  colors: [
                    NocturneTheme.glowIndigo.withValues(alpha: 0.65),
                    NocturneTheme.bgObsidian,
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: SizedBox(
              width: double.infinity,
              height: double.infinity,
              child: child,
            ),
          ),
        ],
      ),
    );
  }
}

void _dismissKeyboard() {
  FocusManager.instance.primaryFocus?.unfocus();
}

// -------------------- 1. MATCH LOBBY SCREEN --------------------

class MatchLobbyScreen extends StatefulWidget {
  const MatchLobbyScreen({super.key});

  @override
  State<MatchLobbyScreen> createState() => _MatchLobbyScreenState();
}

class _MatchLobbyScreenState extends State<MatchLobbyScreen> {
  MatchMode _selectedMode = MatchMode.chat;
  bool _searching = false;
  Timer? _searchTimer;

  void _startMatching() {
    _dismissKeyboard();
    setState(() => _searching = true);

    _searchTimer?.cancel();
    _searchTimer = Timer(const Duration(milliseconds: 1400), () {
      if (!mounted) return;
      final profile = _pickRandomProfile();
      setState(() => _searching = false);

      Widget destination;
      switch (_selectedMode) {
        case MatchMode.chat:
          destination = ChatScreen(profile: profile);
          break;
        case MatchMode.voice:
          destination = VoiceCallScreen(profile: profile);
          break;
        case MatchMode.video:
          destination = VideoCallScreen(profile: profile);
          break;
      }

      Navigator.push(context, MaterialPageRoute(builder: (_) => destination));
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
    return AmbientScaffold(
      glowAlignment: Alignment.bottomCenter,
      resizeToAvoidBottomInset: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Column(
          children: [
            // Top bar
            Row(
              children: [
                const Text(
                  'Nocturne',
                  style: TextStyle(
                    color: NocturneTheme.textPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.4,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: NocturneTheme.surfaceCharcoal,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.circle, size: 8, color: NocturneTheme.statusOnline),
                      SizedBox(width: 6),
                      Text(
                        'Online Match',
                        style: TextStyle(color: NocturneTheme.textSecondary, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Spacer(),
            // Center prism orb
            AnimatedContainer(
              duration: const Duration(milliseconds: 350),
              padding: EdgeInsets.all(_searching ? 6 : 3),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: NocturneTheme.prismGradient,
              ),
              child: CircleAvatar(
                radius: _searching ? 62 : 54,
                backgroundColor: NocturneTheme.bgObsidian,
                child: _searching
                    ? const SizedBox(
                        width: 32,
                        height: 32,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: NocturneTheme.textPrimary,
                        ),
                      )
                    : const Icon(
                        Icons.public_rounded,
                        size: 46,
                        color: NocturneTheme.textPrimary,
                      ),
              ),
            ),
            const SizedBox(height: 28),
            Text(
              _searching ? 'Finding someone online...' : 'Meet someone new',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: NocturneTheme.textPrimary,
                fontSize: 26,
                fontWeight: FontWeight.w500,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _searching
                  ? 'Connecting you via ${_selectedMode.name}'
                  : 'Pick a mode and jump into a random conversation',
              textAlign: TextAlign.center,
              style: const TextStyle(color: NocturneTheme.textSecondary, fontSize: 14),
            ),
            const Spacer(),
            // Mode selector pill
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: NocturneTheme.surfaceCharcoal,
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
            const SizedBox(height: 20),
            // Start / Cancel button
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                onPressed: _searching ? _cancelMatching : _startMatching,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _searching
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
