import 'dart:math' as math;

import 'package:firebase_ai/firebase_ai.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../theme/palette.dart';

enum _Mood { idle, thinking, happy }

class AiCoachScreen extends StatefulWidget {
  const AiCoachScreen({super.key});

  @override
  State<AiCoachScreen> createState() => _AiCoachScreenState();
}

class _AiCoachScreenState extends State<AiCoachScreen> {
  static const _ideas = [
    (Icons.fitness_center_rounded, 'Plan a workout'),
    (Icons.restaurant_rounded, 'Help my diet'),
    (Icons.accessibility_new_rounded, 'Check my form'),
    (Icons.bedtime_rounded, 'Recovery tips'),
  ];

  final _input = TextEditingController();
  final List<({bool mine, String text})> _messages = [];
  bool _sending = false;
  bool _happy = false;

  late final ChatSession _chat = FirebaseAI.googleAI()
      .generativeModel(
    model: 'gemini-3.8-flash',
    systemInstruction: Content.system(
      'You are Bell, the friendly Strivora fitness coach. Give short, '
          'practical answers in plain text about training and general '
          'nutrition. You are not a doctor: for pain, injury or medical '
          'conditions, tell the user to see a professional. Never encourage '
          'extreme dieting or unsafe training.',
    ),
  )
      .startChat();

  _Mood get _mood => _sending
      ? _Mood.thinking
      : _happy
      ? _Mood.happy
      : _Mood.idle;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _send([String? idea]) async {
    final text = (idea ?? _input.text).trim();
    if (text.isEmpty || _sending) return;

    _input.clear();
    setState(() {
      _messages.add((mine: true, text: text));
      _sending = true;
    });

    String reply;
    var ok = false;
    try {
      final response = await _chat.sendMessage(Content.text(text));
      reply = response.text ?? 'No answer received. Please try again.';
      ok = response.text != null;
    } catch (e) {
      debugPrint('AI coach error: $e');
      reply = 'Could not reach the coach. Please try again.';
    }

    if (!mounted) return;
    setState(() {
      _messages.add((mine: false, text: reply));
      _sending = false;
      _happy = ok;
    });

    await Future<void>.delayed(const Duration(milliseconds: 1500));
    if (mounted) setState(() => _happy = false);
  }

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Palette.purpleTint, Palette.background, Palette.limeTint],
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            Expanded(child: _messages.isEmpty ? _welcome() : _conversation()),
            _inputBar(),
          ],
        ),
      ),
    );
  }

  Widget _welcome() {
    final name = FirebaseAuth.instance.currentUser?.displayName
        ?.trim()
        .split(' ')
        .first;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text(
              name == null || name.isEmpty ? 'Hello!' : 'Hello, $name!',
              style: Fonts.body(18, color: Palette.muted),
            ),
            const SizedBox(height: 4),
            Text('How can I help you today?', style: Fonts.display(30)),
            const SizedBox(height: 24),
            _Buddy(mood: _mood, size: 190),
            Text('Bell, your gym buddy',
                style: Fonts.body(13, color: Palette.muted)),
            const SizedBox(height: 28),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              alignment: WrapAlignment.center,
              children: [
                for (final (icon, label) in _ideas)
                  ActionChip(
                    avatar: Icon(icon, size: 18, color: Palette.lime),
                    label: Text(label, style: Fonts.body(13)),
                    backgroundColor: Palette.surfaceHigh,
                    side: const BorderSide(color: Palette.border),
                    shape: const StadiumBorder(),
                    padding: const EdgeInsets.all(10),
                    onPressed: () => _send(label),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _conversation() {
    return Column(
      children: [
        _Buddy(mood: _mood, size: 90),
        Text(_sending ? 'Bell is thinking...' : 'Bell',
            style: Fonts.body(12, color: Palette.muted)),
        const SizedBox(height: 8),
        Expanded(
          child: ListView.builder(
            reverse: true,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _messages.length,
            itemBuilder: (context, i) {
              final m = _messages[_messages.length - 1 - i];
              const round = Radius.circular(22);
              const tail = Radius.circular(6);
              return Align(
                alignment:
                m.mine ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  constraints: const BoxConstraints(maxWidth: 300),
                  decoration: BoxDecoration(
                    color: m.mine ? Palette.lime : Palette.surfaceHigh,
                    borderRadius: BorderRadius.only(
                      topLeft: round,
                      topRight: round,
                      bottomLeft: m.mine ? round : tail,
                      bottomRight: m.mine ? tail : round,
                    ),
                  ),
                  child: SelectableText(
                    m.text,
                    style: Fonts.body(14,
                        color: m.mine ? Colors.black : Colors.white),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _inputBar() {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _input,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => _send(),
              style: Fonts.body(14),
              decoration: InputDecoration(
                hintText: 'Ask Bell anything...',
                filled: true,
                fillColor: Palette.surfaceHigh,
                contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          IconButton.filled(
            tooltip: 'Send',
            onPressed: _sending ? null : _send,
            style: IconButton.styleFrom(
              backgroundColor: Palette.lime,
              foregroundColor: Colors.black,
              fixedSize: const Size(52, 52),
            ),
            icon: const Icon(Icons.arrow_upward_rounded),
          ),
        ],
      ),
    );
  }
}

/// Bell: a kettlebell buddy that floats, blinks, thinks and hops.
class _Buddy extends StatefulWidget {
  const _Buddy({required this.mood, required this.size});

  final _Mood mood;
  final double size;

  @override
  State<_Buddy> createState() => _BuddyState();
}

class _BuddyState extends State<_Buddy> with SingleTickerProviderStateMixin {
  late final AnimationController _loop = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 3),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Stay still if the phone has animations turned off.
    MediaQuery.of(context).disableAnimations ? _loop.stop() : _loop.repeat();
  }

  @override
  void dispose() {
    _loop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _loop,
      builder: (_, _) => CustomPaint(
        size: Size.square(widget.size),
        painter: _BellPainter(_loop.value, widget.mood),
      ),
    );
  }
}

class _BellPainter extends CustomPainter {
  _BellPainter(this.t, this.mood);

  final double t;
  final _Mood mood;

  @override
  void paint(Canvas canvas, Size size) {
    // Everything is drawn on a 100 x 100 grid.
    canvas.scale(size.width / 100);
    final wave = math.sin(t * math.pi * 2);
    final lift = mood == _Mood.happy
        ? -math.sin(t * math.pi * 8).abs() * 8
        : wave * 3;
    final tilt =
    mood == _Mood.thinking ? math.sin(t * math.pi * 6) * 0.12 : 0.0;

    // Floor shadow
    canvas.drawOval(
      Rect.fromCenter(
          center: const Offset(50, 95), width: 48 + lift, height: 6),
      Paint()..color = Colors.black45,
    );

    canvas.translate(50, 55 + lift);
    canvas.rotate(tilt);
    canvas.translate(-50, -55);

    Paint line(Color color, double width) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round;

    // Handle and body
    canvas.drawRRect(
      RRect.fromLTRBR(31, 10, 69, 48, const Radius.circular(17)),
      line(Palette.purple, 8),
    );
    canvas.drawCircle(const Offset(50, 60), 29, Paint()..color = Palette.lime);
    // Sweatband
    canvas.drawLine(
        const Offset(27, 44), const Offset(73, 44), line(Palette.coral, 6));

    // Eyes
    const ink = Palette.background;
    for (final x in [40.0, 60.0]) {
      if (mood == _Mood.happy) {
        canvas.drawArc(Rect.fromLTWH(x - 5, 55, 10, 10), math.pi, math.pi,
            false, line(ink, 3));
      } else {
        final blink = t > 0.93 && t < 0.97;
        final lookUp = mood == _Mood.thinking ? -3.0 : 0.0;
        canvas.drawOval(
          Rect.fromCenter(
              center: Offset(x, 58 + lookUp),
              width: 8,
              height: blink ? 1.5 : 8),
          Paint()..color = ink,
        );
      }
    }

    // Mouth
    if (mood == _Mood.thinking) {
      canvas.drawCircle(const Offset(50, 72), 2.5, Paint()..color = ink);
    } else {
      canvas.drawArc(
          const Rect.fromLTWH(42, 63, 16, 12), 0.3, 2.5, false, line(ink, 3));
    }
  }

  @override
  bool shouldRepaint(_BellPainter old) => old.t != t || old.mood != mood;
}