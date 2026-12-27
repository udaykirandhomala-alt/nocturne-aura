import 'dart:async';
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
      home: const ChatScreen(),
    );
  }
}

class AmbientScaffold extends StatelessWidget {
  final Widget child;
  final Alignment glowAlignment;

  const AmbientScaffold({
    super.key,
    required this.child,
    this.glowAlignment = Alignment.bottomCenter,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NocturneTheme.bgObsidian,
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
          SafeArea(child: child),
        ],
      ),
    );
  }
}

class ChatMessage {
  final String text;
  final bool isSent;
  const ChatMessage(this.text, {required this.isSent});
}

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final List<ChatMessage> _messages = [
    const ChatMessage('Hey! Are you free for a call in 5?', isSent: false),
    const ChatMessage('Hey Maya! Yes, free right now.', isSent: true),
    const ChatMessage('Wanted to sync on the plans for tonight.', isSent: false),
  ];

  void _sendMessage() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _messages.add(ChatMessage(text, isSent: true));
      _controller.clear();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AmbientScaffold(
      child: Column(
        children: [
          // Top bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                Stack(
                  children: [
                    const CircleAvatar(
                      radius: 20,
                      backgroundColor: NocturneTheme.surfacePill,
                      child: Text('M', style: TextStyle(color: NocturneTheme.textPrimary, fontWeight: FontWeight.w600)),
                    ),
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        width: 11,
                        height: 11,
                        decoration: BoxDecoration(
                          color: NocturneTheme.statusOnline,
                          shape: BoxShape.circle,
                          border: Border.all(color: NocturneTheme.bgObsidian, width: 2),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 12),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Maya', style: TextStyle(color: NocturneTheme.textPrimary, fontSize: 16, fontWeight: FontWeight.w600)),
                    Text('Online', style: TextStyle(color: NocturneTheme.statusOnline, fontSize: 12)),
                  ],
                ),
                const Spacer(),
                IconButton(
                  tooltip: 'Voice Call',
                  icon: const Icon(Icons.call_outlined, color: NocturneTheme.textPrimary),
                  onPressed: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const VoiceCallScreen()));
                  },
                ),
                IconButton(
                  tooltip: 'Video Call',
                  icon: const Icon(Icons.videocam_outlined, color: NocturneTheme.textPrimary),
                  onPressed: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const VideoCallScreen()));
                  },
                ),
              ],
            ),
          ),
          Divider(color: Colors.white.withValues(alpha: 0.06), height: 1),
          // Messages
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                return Align(
                  alignment: msg.isSent ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    constraints: const BoxConstraints(maxWidth: 280),
                    decoration: BoxDecoration(
                      color: msg.isSent ? NocturneTheme.bubbleSent : NocturneTheme.surfaceCharcoal,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Text(
                      msg.text,
                      style: const TextStyle(color: NocturneTheme.textPrimary, fontSize: 15),
                    ),
                  ),
                );
              },
            ),
          ),
          // Pill mode switcher
          Container(
            padding: const EdgeInsets.all(3),
            margin: const EdgeInsets.only(bottom: 8),
            decoration: BoxDecoration(
              color: NocturneTheme.surfaceCharcoal,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  decoration: BoxDecoration(
                    color: NocturneTheme.surfacePill,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: const Text('Chat', style: TextStyle(color: NocturneTheme.textPrimary, fontSize: 12, fontWeight: FontWeight.w500)),
                ),
                GestureDetector(
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const VoiceCallScreen())),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    child: Text('Call', style: TextStyle(color: NocturneTheme.textSecondary, fontSize: 12)),
                  ),
                ),
              ],
            ),
          ),
          // Bottom pill input bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: NocturneTheme.surfaceCharcoal.withValues(alpha: 0.92),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.add, color: NocturneTheme.textSecondary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      onSubmitted: (_) => _sendMessage(),
                      style: const TextStyle(color: NocturneTheme.textPrimary),
                      decoration: const InputDecoration(
                        hintText: 'Message...',
                        hintStyle: TextStyle(color: NocturneTheme.textSecondary),
                        border: InputBorder.none,
                        isDense: true,
                      ),
                    ),
                  ),
                  const Icon(Icons.mic_none, color: NocturneTheme.textSecondary),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: _sendMessage,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                        color: NocturneTheme.bubbleSent,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.send_rounded, size: 18, color: NocturneTheme.textPrimary),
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
}

class VoiceCallScreen extends StatefulWidget {
  const VoiceCallScreen({super.key});

  @override
  State<VoiceCallScreen> createState() => _VoiceCallScreenState();
}

class _VoiceCallScreenState extends State<VoiceCallScreen> {
  Timer? _timer;
  int _seconds = 0;
  bool _muted = false;
  bool _speaker = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => _seconds++);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _formatTime(int totalSeconds) {
    final m = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final s = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    return AmbientScaffold(
      glowAlignment: Alignment.center,
      child: Column(
        children: [
          const SizedBox(height: 24),
          const Text('Voice Call', style: TextStyle(color: NocturneTheme.textSecondary, fontSize: 14)),
          const Spacer(),
          Container(
            padding: const EdgeInsets.all(4),
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: NocturneTheme.prismGradient,
            ),
            child: const CircleAvatar(
              radius: 68,
              backgroundColor: NocturneTheme.surfaceCharcoal,
              child: Text('M', style: TextStyle(fontSize: 48, color: NocturneTheme.textPrimary, fontWeight: FontWeight.w500)),
            ),
          ),
          const SizedBox(height: 24),
          const Text('Maya', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w500, color: NocturneTheme.textPrimary)),
          const SizedBox(height: 6),
          Text(_formatTime(_seconds), style: const TextStyle(fontSize: 14, color: NocturneTheme.textSecondary)),
          const Spacer(),
          CallControlDock(
            muted: _muted,
            speakerOn: _speaker,
            onToggleMute: () => setState(() => _muted = !_muted),
            onToggleSpeaker: () => setState(() => _speaker = !_speaker),
            onSwitchVideo: () => Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const VideoCallScreen()),
            ),
            onEndCall: () => Navigator.pop(context),
          ),
          const SizedBox(height: 28),
        ],
      ),
    );
  }
}

class VideoCallScreen extends StatefulWidget {
  const VideoCallScreen({super.key});

  @override
  State<VideoCallScreen> createState() => _VideoCallScreenState();
}

class _VideoCallScreenState extends State<VideoCallScreen> {
  bool _muted = false;
  bool _cameraOff = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NocturneTheme.bgObsidian,
      body: Stack(
        children: [
          // Simulated remote video canvas
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF141B30), Color(0xFF0A0C12), Color(0xFF050507)],
                ),
              ),
              child: const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircleAvatar(
                      radius: 56,
                      backgroundColor: NocturneTheme.surfacePill,
                      child: Text('M', style: TextStyle(fontSize: 40, color: NocturneTheme.textPrimary)),
                    ),
                    SizedBox(height: 12),
                    Text('Video preview placeholder', style: TextStyle(color: NocturneTheme.textSecondary, fontSize: 13)),
                  ],
                ),
              ),
            ),
          ),
          // Top label
          const SafeArea(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(Icons.graphic_eq, color: NocturneTheme.textPrimary, size: 18),
                  SizedBox(width: 8),
                  Text('Maya  •  Live', style: TextStyle(color: NocturneTheme.textPrimary, fontSize: 15, fontWeight: FontWeight.w500)),
                ],
              ),
            ),
          ),
          // Self-view PiP
          Positioned(
            top: 56,
            right: 16,
            child: Container(
              width: 96,
              height: 136,
              decoration: BoxDecoration(
                color: NocturneTheme.surfaceCharcoal,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
              ),
              child: Center(
                child: Icon(
                  _cameraOff ? Icons.videocam_off_outlined : Icons.person_outline,
                  color: NocturneTheme.textSecondary,
                  size: 32,
                ),
              ),
            ),
          ),
          // Bottom dock
          Positioned(
            left: 0,
            right: 0,
            bottom: 32,
            child: Center(
              child: CallControlDock(
                muted: _muted,
                speakerOn: !_cameraOff,
                isVideo: true,
                onToggleMute: () => setState(() => _muted = !_muted),
                onToggleSpeaker: () => setState(() => _cameraOff = !_cameraOff),
                onSwitchVideo: () => Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const VoiceCallScreen()),
                ),
                onEndCall: () => Navigator.pop(context),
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
  final VoidCallback onSwitchVideo;
  final VoidCallback onEndCall;

  const CallControlDock({
    super.key,
    required this.muted,
    required this.speakerOn,
    this.isVideo = false,
    required this.onToggleMute,
    required this.onToggleSpeaker,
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
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          decoration: BoxDecoration(
            color: NocturneTheme.surfaceCharcoal.withValues(alpha: 0.8),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                onPressed: onToggleMute,
                icon: Icon(
                  muted ? Icons.mic_off : Icons.mic_none,
                  color: NocturneTheme.textPrimary,
                ),
              ),
              IconButton(
                onPressed: onToggleSpeaker,
                icon: Icon(
                  isVideo
                      ? (speakerOn ? Icons.videocam_outlined : Icons.videocam_off_outlined)
                      : (speakerOn ? Icons.volume_up : Icons.volume_up_outlined),
                  color: NocturneTheme.textPrimary,
                ),
              ),
              IconButton(
                onPressed: onSwitchVideo,
                icon: Icon(
                  isVideo ? Icons.call_outlined : Icons.videocam_outlined,
                  color: NocturneTheme.textPrimary,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                decoration: const BoxDecoration(
                  color: NocturneTheme.actionDanger,
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  onPressed: onEndCall,
                  icon: const Icon(Icons.call_end, color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
