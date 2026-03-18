import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../../features/menu/main_menu_screen.dart';

// ─────────────────────────────────────────────
// ENTRY POINT
// ─────────────────────────────────────────────
void main() {
  runApp(const SplashApp());
}

class SplashApp extends StatelessWidget {
  const SplashApp({super.key});
  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: SplashScreen(),
    );
  }
}

// ─────────────────────────────────────────────
// COLORS
// ─────────────────────────────────────────────
const kBgDeep     = Color(0xFF020A02);
const kBgDark     = Color(0xFF060F06);
const kRadarGreen = Color(0xFF00FF41);
const kRadarDim   = Color(0xFF004D14);
const kAmber      = Color(0xFFFFB300);
const kTextGlow   = Color(0xFFB9F5C8);
const kGridLine   = Color(0xFF0D3010);
const kScanTrail  = Color(0xFF00FF41);

// ─────────────────────────────────────────────
// SPLASH SCREEN
// ─────────────────────────────────────────────
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {

  // Radar sweep
  late AnimationController _sweepCtrl;
  // Ring pulse
  late AnimationController _pulseCtrl;
  // Title reveal
  late AnimationController _titleCtrl;
  late Animation<double> _titleFade;
  late Animation<Offset> _titleSlide;
  // Subtitle reveal
  late AnimationController _subCtrl;
  late Animation<double> _subFade;
  // Bottom badge
  late AnimationController _badgeCtrl;
  late Animation<double> _badgeFade;
  // Scanline flicker
  late AnimationController _scanCtrl;
  // Blip data (angle, ring fraction, active)
  final List<_Blip> _blips = [];
  Timer? _blipTimer;

  @override
  void initState() {
    super.initState();

    // Sweep: continuous 3s rotation
    _sweepCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    )..repeat();

    // Pulse: 1.5s loop for ring glow
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    // Title: fades in at t=1.2s
    _titleCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _titleFade = CurvedAnimation(parent: _titleCtrl, curve: Curves.easeOut);
    _titleSlide = Tween<Offset>(begin: const Offset(0, 0.18), end: Offset.zero)
        .animate(CurvedAnimation(parent: _titleCtrl, curve: Curves.easeOut));
    Future.delayed(const Duration(milliseconds: 1200), () {
      if (mounted) _titleCtrl.forward();
    });

    // Subtitle: fades in at t=1.9s
    _subCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _subFade = CurvedAnimation(parent: _subCtrl, curve: Curves.easeOut);
    Future.delayed(const Duration(milliseconds: 1900), () {
      if (mounted) _subCtrl.forward();
    });

    // Badge: fades in at t=2.5s
    _badgeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _badgeFade = CurvedAnimation(parent: _badgeCtrl, curve: Curves.easeOut);
    Future.delayed(const Duration(milliseconds: 2500), () {
      if (mounted) _badgeCtrl.forward();
    });

    // ── Navigate to main screen after splash ──
    Future.delayed(const Duration(milliseconds: 4000), () {
      if (mounted) Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const MainMenuScreen()),
      );
    });

    // Scanline flicker
    _scanCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 80),
    )..repeat(reverse: true);

    // Blips: spawn on each sweep cycle
    _blips.addAll([
      _Blip(angle: 0.62, ring: 0.55),
      _Blip(angle: 1.10, ring: 0.35),
      _Blip(angle: 2.30, ring: 0.70),
      _Blip(angle: 3.80, ring: 0.45),
      _Blip(angle: 4.50, ring: 0.60),
    ]);

    _sweepCtrl.addListener(() {
      final sweepAngle = _sweepCtrl.value * 2 * pi;
      for (final blip in _blips) {
        final diff = (sweepAngle - blip.angle) % (2 * pi);
        if (diff < 0.08) {
          setState(() => blip.lit = true);
        } else if (diff > 0.3) {
          setState(() => blip.lit = false);
        }
      }
    });
  }

  @override
  void dispose() {
    _sweepCtrl.dispose();
    _pulseCtrl.dispose();
    _titleCtrl.dispose();
    _subCtrl.dispose();
    _badgeCtrl.dispose();
    _scanCtrl.dispose();
    _blipTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final radarSize = min(size.width, size.height) * 0.68;

    return Scaffold(
      backgroundColor: kBgDeep,
      body: Stack(
        children: [
          // CRT scanline overlay
          _buildScanlines(size),
          // Grid background
          CustomPaint(
            size: size,
            painter: _GridPainter(),
          ),
          // Main content
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // ── Radar circle ──
                SizedBox(
                  width: radarSize,
                  height: radarSize,
                  child: AnimatedBuilder(
                    animation: Listenable.merge([_sweepCtrl, _pulseCtrl]),
                    builder: (_, __) => CustomPaint(
                      painter: _RadarSplashPainter(
                        sweepFraction: _sweepCtrl.value,
                        pulseFraction: _pulseCtrl.value,
                        blips: _blips,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 28),

                // ── App title ──
                FadeTransition(
                  opacity: _titleFade,
                  child: SlideTransition(
                    position: _titleSlide,
                    child: Column(
                      children: [
                        // Decorative top rule
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(width: 32, height: 1, color: kRadarDim),
                            const SizedBox(width: 8),
                            Text(
                              '◈ SYSTEM ONLINE ◈',
                              style: TextStyle(
                                color: kRadarGreen.withOpacity(0.5),
                                fontSize: 9,
                                fontFamily: 'monospace',
                                letterSpacing: 3,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(width: 32, height: 1, color: kRadarDim),
                          ],
                        ),
                        const SizedBox(height: 10),
                        // App name
                        Text(
                          'RADARSKILL',
                          style: TextStyle(
                            color: kRadarGreen,
                            fontSize: 32,
                            fontFamily: 'monospace',
                            fontWeight: FontWeight.bold,
                            letterSpacing: 8,
                            shadows: [
                              Shadow(color: kRadarGreen.withOpacity(0.8), blurRadius: 18),
                              Shadow(color: kRadarGreen.withOpacity(0.4), blurRadius: 40),
                            ],
                          ),
                        ),
                        const SizedBox(height: 4),
                        // Subtitle line
                        Text(
                          'AIRBORNE WEATHER RADAR SIMULATOR',
                          style: TextStyle(
                            color: kAmber,
                            fontSize: 9,
                            fontFamily: 'monospace',
                            letterSpacing: 3,
                            shadows: [
                              Shadow(color: kAmber.withOpacity(0.5), blurRadius: 10),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // ── Sub-description ──
                FadeTransition(
                  opacity: _subFade,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 40),
                    child: Text(
                      'Interactive Learning Simulator\nfor BSAET Students',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: kTextGlow.withOpacity(0.55),
                        fontSize: 11,
                        fontFamily: 'monospace',
                        height: 1.8,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 32),

                // ── Loading bar ──
                FadeTransition(
                  opacity: _badgeFade,
                  child: _LoadingBar(sweepCtrl: _sweepCtrl),
                ),
              ],
            ),
          ),

          // Corner decorations
          _buildCornerDeco(size),

          // Version badge bottom right
          Positioned(
            bottom: 16,
            right: 16,
            child: FadeTransition(
              opacity: _badgeFade,
              child: Text(
                'v1.0.0 · BSAET',
                style: TextStyle(
                  color: kRadarDim,
                  fontSize: 9,
                  fontFamily: 'monospace',
                  letterSpacing: 1,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScanlines(Size size) {
    return AnimatedBuilder(
      animation: _scanCtrl,
      builder: (_, __) => CustomPaint(
        size: size,
        painter: _ScanlinePainter(flicker: _scanCtrl.value),
      ),
    );
  }

  Widget _buildCornerDeco(Size size) {
    const cornerSize = 20.0;
    const color = kRadarDim;
    const thickness = 1.5;
    return Stack(
      children: [
        // Top-left
        Positioned(top: 16, left: 16, child: _Corner(size: cornerSize, color: color, thickness: thickness, flip: false, flipV: false)),
        // Top-right
        Positioned(top: 16, right: 16, child: _Corner(size: cornerSize, color: color, thickness: thickness, flip: true, flipV: false)),
        // Bottom-left
        Positioned(bottom: 16, left: 16, child: _Corner(size: cornerSize, color: color, thickness: thickness, flip: false, flipV: true)),
        // Bottom-right
        Positioned(bottom: 16, right: 16, child: _Corner(size: cornerSize, color: color, thickness: thickness, flip: true, flipV: true)),
      ],
    );
  }
}

// ─────────────────────────────────────────────
// LOADING BAR WIDGET
// ─────────────────────────────────────────────
class _LoadingBar extends StatelessWidget {
  final AnimationController sweepCtrl;
  const _LoadingBar({required this.sweepCtrl});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: sweepCtrl,
      builder: (_, __) {
        return Column(
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'INITIALIZING',
                  style: TextStyle(color: kRadarGreen.withOpacity(0.5), fontSize: 9, fontFamily: 'monospace', letterSpacing: 2),
                ),
                const SizedBox(width: 6),
                Text(
                  '${(sweepCtrl.value * 100).toInt()}%',
                  style: const TextStyle(color: kRadarGreen, fontSize: 9, fontFamily: 'monospace', letterSpacing: 1),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Container(
              width: 200,
              height: 3,
              decoration: BoxDecoration(
                color: kGridLine,
                borderRadius: BorderRadius.circular(2),
              ),
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: sweepCtrl.value,
                child: Container(
                  decoration: BoxDecoration(
                    color: kRadarGreen,
                    borderRadius: BorderRadius.circular(2),
                    boxShadow: [
                      BoxShadow(color: kRadarGreen.withOpacity(0.6), blurRadius: 6),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

// ─────────────────────────────────────────────
// CORNER DECORATION WIDGET
// ─────────────────────────────────────────────
class _Corner extends StatelessWidget {
  final double size;
  final Color color;
  final double thickness;
  final bool flip, flipV;
  const _Corner({required this.size, required this.color, required this.thickness, required this.flip, required this.flipV});

  @override
  Widget build(BuildContext context) {
    return Transform.scale(
      scaleX: flip ? -1 : 1,
      scaleY: flipV ? -1 : 1,
      child: CustomPaint(
        size: Size(size, size),
        painter: _CornerPainter(color: color, thickness: thickness),
      ),
    );
  }
}

class _CornerPainter extends CustomPainter {
  final Color color;
  final double thickness;
  const _CornerPainter({required this.color, required this.thickness});

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = color..strokeWidth = thickness..style = PaintingStyle.stroke..strokeCap = StrokeCap.square;
    canvas.drawLine(Offset(0, size.height), const Offset(0, 0), p);
    canvas.drawLine(const Offset(0, 0), Offset(size.width, 0), p);
  }

  @override
  bool shouldRepaint(_) => false;
}

// ─────────────────────────────────────────────
// BLIP MODEL
// ─────────────────────────────────────────────
class _Blip {
  final double angle; // radians
  final double ring;  // 0..1 fraction of radar radius
  bool lit;
  _Blip({required this.angle, required this.ring, this.lit = false});
}

// ─────────────────────────────────────────────
// RADAR SPLASH PAINTER
// ─────────────────────────────────────────────
class _RadarSplashPainter extends CustomPainter {
  final double sweepFraction;
  final double pulseFraction;
  final List<_Blip> blips;

  _RadarSplashPainter({
    required this.sweepFraction,
    required this.pulseFraction,
    required this.blips,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = min(cx, cy);
    final sweepAngle = sweepFraction * 2 * pi - pi / 2;

    // Clip to circle
    canvas.save();
    canvas.clipPath(Path()..addOval(Rect.fromCircle(center: Offset(cx, cy), radius: r)));

    // BG
    canvas.drawCircle(Offset(cx, cy), r, Paint()..color = kBgDark);

    // Rings
    for (int i = 1; i <= 5; i++) {
      final ringR = r * i / 5;
      final pulse = i == 3 ? pulseFraction * 0.3 : 0.0;
      canvas.drawCircle(
        Offset(cx, cy),
        ringR,
        Paint()
          ..color = kRadarDim.withOpacity(0.6 + pulse)
          ..style = PaintingStyle.stroke
          ..strokeWidth = i == 3 ? 1.2 : 0.6,
      );
    }

    // Crosshair
    final crossP = Paint()..color = kRadarDim..strokeWidth = 0.5;
    canvas.drawLine(Offset(cx - r, cy), Offset(cx + r, cy), crossP);
    canvas.drawLine(Offset(cx, cy - r), Offset(cx, cy + r), crossP);

    // Diagonal cross
    canvas.drawLine(Offset(cx - r * 0.7, cy - r * 0.7), Offset(cx + r * 0.7, cy + r * 0.7), crossP);
    canvas.drawLine(Offset(cx + r * 0.7, cy - r * 0.7), Offset(cx - r * 0.7, cy + r * 0.7), crossP);

    // Sweep gradient trail
    final rect = Rect.fromCircle(center: Offset(cx, cy), radius: r);
    canvas.drawArc(
      rect,
      sweepAngle - 1.4,
      1.4,
      true,
      Paint()
        ..shader = SweepGradient(
          center: Alignment.center,
          startAngle: sweepAngle - 1.4,
          endAngle: sweepAngle,
          colors: [Colors.transparent, kRadarGreen.withOpacity(0.12), kRadarGreen.withOpacity(0.28)],
        ).createShader(rect),
    );

    // Sweep line
    canvas.drawLine(
      Offset(cx, cy),
      Offset(cx + r * cos(sweepAngle), cy + r * sin(sweepAngle)),
      Paint()
        ..color = kRadarGreen
        ..strokeWidth = 1.8
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
    );

    // Blips
    for (final blip in blips) {
      final bx = cx + r * blip.ring * cos(blip.angle - pi / 2);
      final by = cy + r * blip.ring * sin(blip.angle - pi / 2);
      if (blip.lit) {
        // bright lit blip
        canvas.drawCircle(Offset(bx, by), 4,
            Paint()..color = kRadarGreen..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4));
        canvas.drawCircle(Offset(bx, by), 2, Paint()..color = Colors.white);
      } else {
        // faded residual
        canvas.drawCircle(Offset(bx, by), 2.5,
            Paint()..color = kRadarGreen.withOpacity(0.15));
      }
    }

    canvas.restore();

    // Outer ring glow
    final glowOpacity = 0.3 + pulseFraction * 0.25;
    canvas.drawCircle(
      Offset(cx, cy),
      r,
      Paint()
        ..color = Colors.transparent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );
    canvas.drawCircle(
      Offset(cx, cy),
      r,
      Paint()
        ..color = kRadarGreen.withOpacity(glowOpacity)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    // Center dot
    canvas.drawCircle(Offset(cx, cy), 4,
        Paint()..color = kRadarGreen..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4));
    canvas.drawCircle(Offset(cx, cy), 2, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(_RadarSplashPainter old) =>
      old.sweepFraction != sweepFraction || old.pulseFraction != pulseFraction;
}

// ─────────────────────────────────────────────
// GRID BACKGROUND PAINTER
// ─────────────────────────────────────────────
class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = kGridLine..strokeWidth = 0.3;
    const spacing = 28.0;
    for (double x = 0; x < size.width; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), p);
    }
    for (double y = 0; y < size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), p);
    }
  }
  @override
  bool shouldRepaint(_) => false;
}

// ─────────────────────────────────────────────
// SCANLINE PAINTER
// ─────────────────────────────────────────────
class _ScanlinePainter extends CustomPainter {
  final double flicker;
  _ScanlinePainter({required this.flicker});

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = Colors.black.withOpacity(0.08 + flicker * 0.04);
    for (double y = 0; y < size.height; y += 3) {
      canvas.drawRect(Rect.fromLTWH(0, y, size.width, 1.2), p);
    }
  }
  @override
  bool shouldRepaint(_ScanlinePainter old) => old.flicker != flicker;
}