import 'package:flutter/material.dart';
import '../../troubleshooting_module.dart';
import '../../interpretation_screen.dart';
import '../settings/settings_dialog.dart';

// ─────────────────────────────────────────────
// COLORS (same as app theme)
// ─────────────────────────────────────────────
const kBgDark      = Color(0xFF0D1A0D);
const kBgPanel     = Color(0xFF141F10);
const kBgCard      = Color(0xFF1A2A18);
const kBorderColor = Color(0xFF3A5C30);
const kAccentGreen = Color(0xFF4CAF50);
const kAccentAmber = Color(0xFFFFB300);
const kTextPrimary = Color(0xFFD4E8C2);
const kTextSecondary = Color(0xFF8BAA78);
const kGridLine    = Color(0xFF0D2A0D);

// ─────────────────────────────────────────────
// MAIN MENU SCREEN
// ─────────────────────────────────────────────
class MainMenuScreen extends StatefulWidget {
  const MainMenuScreen({super.key});

  @override
  State<MainMenuScreen> createState() => _MainMenuScreenState();
}

class _MainMenuScreenState extends State<MainMenuScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _fadeCtrl;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..forward();
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _fadeCtrl.dispose();
    super.dispose();
  }

  void _onTroubleshooting() {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const TroubleshootingScreen(),
        transitionsBuilder: (_, anim, __, child) =>
            FadeTransition(opacity: anim, child: child),
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );
  }

  void _onInterpretation() {
    // TODO: navigate to Interpretation Mode
    // ScaffoldMessenger.of(context).showSnackBar(
    //   const SnackBar(
    //     content: Text('Interpretation Mode — coming soon',
    //         style: TextStyle(fontFamily: 'monospace', fontSize: 12)),
    //     backgroundColor: Color(0xFF1A2A18),
    //     duration: Duration(seconds: 2),
    //   ),
    // );

    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const InterpretationScreen(),
        transitionsBuilder: (_, anim, __, child) =>
            FadeTransition(opacity: anim, child: child),
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );
  }

  void _onSettings() {
     GestureDetector(
          onTap: () => showSettingsDialog(context),
          child: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: kBgCard,
              border: Border.all(color: kBorderColor, width: 0.5),
              borderRadius: BorderRadius.circular(4),
            ),
            child: const Icon(Icons.settings, color: kTextSecondary, size: 16),
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBgDark,
      body: Stack(
        children: [
          // Grid background
          CustomPaint(
            size: MediaQuery.of(context).size,
            painter: _GridPainter(),
          ),

          SafeArea(
            child: Column(
              children: [
                // ── Top bar ──
                _buildTopBar(),

                // ── Center content ──
                Expanded(
                  child: FadeTransition(
                    opacity: _fadeAnim,
                    child: SlideTransition(
                      position: _slideAnim,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // App logo / radar icon
                          _buildRadarIcon(),
                          const SizedBox(height: 12),

                          // App name
                          Text(
                            'RADARSKILL',
                            style: TextStyle(
                              color: kAccentGreen,
                              fontSize: 26,
                              fontFamily: 'monospace',
                              fontWeight: FontWeight.bold,
                              letterSpacing: 8,
                              shadows: [
                                Shadow(
                                  color: kAccentGreen.withOpacity(0.5),
                                  blurRadius: 16,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'AIRBORNE WEATHER RADAR SIMULATOR',
                            style: TextStyle(
                              color: kAccentAmber,
                              fontSize: 8,
                              fontFamily: 'monospace',
                              letterSpacing: 2.5,
                              shadows: [
                                Shadow(
                                  color: kAccentAmber.withOpacity(0.4),
                                  blurRadius: 8,
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 48),

                          // ── Mode buttons ──
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 32),
                            child: Column(
                              children: [
                                _buildModeButton(
                                  label: 'TROUBLESHOOTING MODE',
                                  icon: Icons.radar,
                                  onTap: _onTroubleshooting,
                                  primary: true,
                                ),
                                const SizedBox(height: 16),
                                _buildModeButton(
                                  label: 'INTERPRETATION MODE',
                                  icon: Icons.wb_cloudy_outlined,
                                  onTap: _onInterpretation,
                                  primary: false,
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 48),

                          // ── Version / build tag ──
                          Text(
                            '◈  BSAET THESIS PROJECT  ◈',
                            style: TextStyle(
                              color: kTextSecondary.withOpacity(0.4),
                              fontSize: 9,
                              fontFamily: 'monospace',
                              letterSpacing: 2,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'v1.0.0',
                            style: TextStyle(
                              color: kBorderColor,
                              fontSize: 9,
                              fontFamily: 'monospace',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Corner decorations
          ..._buildCorners(MediaQuery.of(context).size),
        ],
      ),
    );
  }

  // ── TOP BAR ──────────────────────────────────
  Widget _buildTopBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: const BoxDecoration(
        color: kBgPanel,
        border: Border(bottom: BorderSide(color: kBorderColor, width: 0.5)),
      ),
      child: Row(
        children: [
          Text(
            'SELECT MODE',
            style: TextStyle(
              color: kTextSecondary,
              fontFamily: 'monospace',
              fontSize: 11,
              letterSpacing: 2,
            ),
          ),
          const Spacer(),
          GestureDetector(
            onTap: _onSettings,
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: kBgCard,
                border: Border.all(color: kBorderColor, width: 0.5),
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Icon(
                Icons.settings,
                color: kTextSecondary,
                size: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── RADAR ICON ───────────────────────────────
  Widget _buildRadarIcon() {
    return SizedBox(
      width: 72,
      height: 72,
      child: CustomPaint(painter: _RadarIconPainter()),
    );
  }

  // ── MODE BUTTON ──────────────────────────────
  Widget _buildModeButton({
    required String label,
    required IconData icon,
    required VoidCallback onTap,
    required bool primary,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
        decoration: BoxDecoration(
          color: primary ? kAccentGreen.withOpacity(0.08) : kBgCard,
          border: Border.all(
            color: primary ? kAccentGreen : kBorderColor,
            width: primary ? 1.0 : 0.5,
          ),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: primary ? kAccentGreen : kTextSecondary,
              size: 18,
            ),
            const SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                color: primary ? kAccentGreen : kTextSecondary,
                fontFamily: 'monospace',
                fontSize: 13,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
                shadows: primary
                    ? [Shadow(color: kAccentGreen.withOpacity(0.4), blurRadius: 8)]
                    : null,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── CORNER DECORATIONS ───────────────────────
  List<Widget> _buildCorners(Size size) {
    const s = 20.0;
    const c = kBorderColor;
    const t = 1.2;
    return [
      Positioned(top: 0,          left: 0,          child: _Corner(size: s, color: c, thickness: t, flipH: false, flipV: false)),
      Positioned(top: 0,          right: 0,         child: _Corner(size: s, color: c, thickness: t, flipH: true,  flipV: false)),
      Positioned(bottom: 0,       left: 0,          child: _Corner(size: s, color: c, thickness: t, flipH: false, flipV: true)),
      Positioned(bottom: 0,       right: 0,         child: _Corner(size: s, color: c, thickness: t, flipH: true,  flipV: true)),
    ];
  }
}

// ─────────────────────────────────────────────
// RADAR ICON PAINTER
// ─────────────────────────────────────────────
class _RadarIconPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = size.width / 2;

    // BG circle
    canvas.drawCircle(Offset(cx, cy), r,
        Paint()..color = const Color(0xFF060F06));

    // Rings
    for (int i = 1; i <= 3; i++) {
      canvas.drawCircle(
        Offset(cx, cy), r * i / 3,
        Paint()
          ..color = const Color(0xFF1A4D1A)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.6,
      );
    }

    // Sweep line
    canvas.drawLine(
      Offset(cx, cy),
      Offset(cx, cy - r),
      Paint()
        ..color = kAccentGreen
        ..strokeWidth = 1.5
        ..strokeCap = StrokeCap.round,
    );

    // Blip
    canvas.drawCircle(
      Offset(cx + r * 0.35, cy - r * 0.4),
      3.5,
      Paint()
        ..color = kAccentGreen
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
    );
    canvas.drawCircle(
      Offset(cx + r * 0.35, cy - r * 0.4),
      1.8,
      Paint()..color = Colors.white,
    );

    // Border
    canvas.drawCircle(
      Offset(cx, cy), r,
      Paint()
        ..color = kBorderColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(_) => false;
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
// CORNER WIDGET
// ─────────────────────────────────────────────
class _Corner extends StatelessWidget {
  final double size;
  final Color color;
  final double thickness;
  final bool flipH, flipV;

  const _Corner({
    required this.size,
    required this.color,
    required this.thickness,
    required this.flipH,
    required this.flipV,
  });

  @override
  Widget build(BuildContext context) {
    return Transform.scale(
      scaleX: flipH ? -1 : 1,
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
    final p = Paint()
      ..color = color
      ..strokeWidth = thickness
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.square;
    canvas.drawLine(Offset(0, size.height), const Offset(0, 0), p);
    canvas.drawLine(const Offset(0, 0), Offset(size.width, 0), p);
  }

  @override
  bool shouldRepaint(_) => false;
}