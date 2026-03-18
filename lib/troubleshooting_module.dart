import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../../features/settings/settings_dialog.dart';

// ─────────────────────────────────────────────
// THEME COLORS
// ─────────────────────────────────────────────
const kBgDark = Color(0xFF0D1A0D);
const kBgPanel = Color(0xFF141F10);
const kBgCard = Color(0xFF1A2A18);
const kBorderColor = Color(0xFF3A5C30);
const kAccentGreen = Color(0xFF4CAF50);
const kAccentAmber = Color(0xFFFFB300);
const kAccentRed = Color(0xFFE53935);
const kTextPrimary = Color(0xFFD4E8C2);
const kTextSecondary = Color(0xFF8BAA78);
const kRadarBg = Color(0xFF030F03);
const kRadarRing = Color(0xFF1B4D1B);
const kRadarSweep = Color(0xFF4CAF50);
const kActiveBtn = Color(0xFF2E7D32);
const kInactiveBtn = Color(0xFF1C2E1A);

// ─────────────────────────────────────────────
// DATA MODELS
// ─────────────────────────────────────────────
class FaultScenario {
  final String title;
  final String description;
  final String question;
  final List<String> choices;
  final String correctChoice;
  final String correctAction;
  final String successMessage;
  final RadarFaultType faultType;

  const FaultScenario({
    required this.title,
    required this.description,
    required this.question,
    required this.choices,
    required this.correctChoice,
    required this.correctAction,
    required this.successMessage,
    required this.faultType,
  });
}

enum RadarFaultType { weakEcho, noReturn, receiverSensitivity }

const List<FaultScenario> kScenarios = [
  FaultScenario(
    title: 'TRANSMITTER FAULT: WEAK ECHO',
    description: 'The radar display shows unusually faint returns on the PPI scope. Weather targets that should produce strong echoes appear weak or barely visible.',
    question: 'Based on the radar display, what is the most likely cause of the weak echo returns?',
    choices: [
      'A. Antenna misalignment',
      'B. Transmitter power output degraded',
      'C. Waveguide moisture ingress',
      'D. Receiver gain set too low',
    ],
    correctChoice: 'B. Transmitter power output degraded',
    correctAction: 'TEST TRANSMITTER',
    successMessage: 'Transmitter test passed.\nReturn echo strength restored.',
    faultType: RadarFaultType.weakEcho,
  ),
  FaultScenario(
    title: 'ANTENNA FAULT: NO RADAR RETURN',
    description: 'The radar display shows a completely blank PPI scope with no returns. The system appears to be running but no targets or ground clutter are detected.',
    question: 'The PPI scope is blank with no returns at all. Which component is most likely responsible?',
    choices: [
      'A. Transmitter failed',
      'B. Display unit malfunction',
      'C. Antenna feed or rotation fault',
      'D. Incorrect range setting selected',
    ],
    correctChoice: 'C. Antenna feed or rotation fault',
    correctAction: 'INSPECT ANTENNA',
    successMessage: 'Antenna alignment corrected.\nRadar returns restored.',
    faultType: RadarFaultType.noReturn,
  ),
  FaultScenario(
    title: 'RECEIVER SENSITIVITY DEGRADED',
    description: 'Returns are present on the display but appear inconsistent. Short-range targets are visible but distant weather systems are not detected at expected ranges.',
    question: 'Distant targets are missing but close targets appear. What does this pattern indicate?',
    choices: [
      'A. Transmitter output is too high',
      'B. Antenna rotation speed is incorrect',
      'C. Receiver sensitivity is degraded',
      'D. Sweep timing is off',
    ],
    correctChoice: 'C. Receiver sensitivity is degraded',
    correctAction: 'CHECK COMPONENTS',
    successMessage: 'Component check passed.\nReceiver sensitivity restored.',
    faultType: RadarFaultType.receiverSensitivity,
  ),
];

const List<String> kDiagnosticActions = [
  'TROUBLESHOOT STEPS',
  'CHECK COMPONENTS',
  'TEST TRANSMITTER',
  'CHECK WAVEGUIDE',
  'INSPECT ANTENNA',
];

const List<String> kModeButtons = [
  'OFF',
  'STBY',
  'TEST',
  'ON',
  'TILT',
  'GUARD\nNORM',
  'PWR',
  'FAULT',
];

// ─────────────────────────────────────────────
// ENTRY POINT
// ─────────────────────────────────────────────
void main() {
  runApp(const RadarSimApp());
}

class RadarSimApp extends StatelessWidget {
  const RadarSimApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Radar Sim',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: kBgDark,
      ),
      home: const TroubleshootingScreen(),
    );
  }
}

// ─────────────────────────────────────────────
// MAIN SCREEN
// ─────────────────────────────────────────────
class TroubleshootingScreen extends StatefulWidget {
  const TroubleshootingScreen({super.key});
  @override
  State<TroubleshootingScreen> createState() => _TroubleshootingScreenState();
}

class _TroubleshootingScreenState extends State<TroubleshootingScreen>
    with SingleTickerProviderStateMixin {
  late FaultScenario _scenario;
  int _timeLeft = 180;
  Timer? _timer;
  String? _selectedAction;
  String _selectedMode = 'STBY';
  bool _solved = false;
  bool _showResult = false;
  bool _isCorrect = false;
  double _sweepAngle = 0;
  Timer? _sweepTimer;
  late AnimationController _fadeController;

  // Question state
  String? _selectedChoice;
  bool _questionAnswered = false;
  bool _questionCorrect = false;

  @override
  void initState() {
    super.initState();
    _scenario = kScenarios[Random().nextInt(kScenarios.length)];
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _startTimer();
    _startSweep();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_timeLeft > 0 && !_solved) {
        setState(() => _timeLeft--);
      }
    });
  }

  void _startSweep() {
    _sweepTimer = Timer.periodic(const Duration(milliseconds: 50), (_) {
      if (!_solved) {
        setState(() => _sweepAngle = (_sweepAngle + 0.03) % (2 * pi));
      }
    });
  }

  String get _timerDisplay {
    final m = _timeLeft ~/ 60;
    final s = _timeLeft % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  void _onActionTapped(String action) {
    if (_solved) return;
    setState(() {
      _selectedAction = action;
      _isCorrect = action == _scenario.correctAction;
      _showResult = true;
      if (_isCorrect) {
        _solved = true;
        _fadeController.forward();
      }
    });
  }

  void _onFinish() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: kBgCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: const BorderSide(color: kBorderColor),
        ),
        title: const Text('RESULTS', style: TextStyle(color: kAccentAmber, fontFamily: 'monospace', fontSize: 16)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _resultRow('Status', _solved ? 'PASS' : 'FAIL'),
            _resultRow('Accuracy', _solved ? '100%' : '0%'),
            _resultRow('Time used', '${180 - _timeLeft}s'),
            _resultRow('Scenario', _scenario.title),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () { Navigator.pop(context); _resetScenario(); },
            child: const Text('NEW SCENARIO', style: TextStyle(color: kAccentGreen)),
          ),
        ],
      ),
    );
  }

  Widget _resultRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text('$label: ', style: const TextStyle(color: kTextSecondary, fontSize: 13, fontFamily: 'monospace')),
          Text(value, style: const TextStyle(color: kTextPrimary, fontSize: 13, fontFamily: 'monospace', fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  void _resetScenario() {
    setState(() {
      _scenario = kScenarios[Random().nextInt(kScenarios.length)];
      _timeLeft = 180;
      _selectedAction = null;
      _solved = false;
      _selectedMode = 'STBY';
      _selectedChoice = null;
      _questionAnswered = false;
      _questionCorrect = false;
      _showResult = false;
      _isCorrect = false;
      _fadeController.reset();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _sweepTimer?.cancel();
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBgDark,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopNav(),
            _buildHeader(),
            _buildScenarioBanner(),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildLeftPanel(),
                    const SizedBox(width: 6),
                    Expanded(child: _buildCenterPanel()),
                    const SizedBox(width: 6),
                    _buildRightPanel(),
                  ],
                ),
              ),
            ),
            _buildResultBanner(),
            _buildFinishButton(),
          ],
        ),
      ),
    );
  }

  // ── TOP NAV ──────────────────────────────────
  Widget _buildTopNav() {
    return Container(
      color: kBgDark,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      child: Row(
        children: [
          // Back button
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Row(
              children: [
                const Icon(Icons.chevron_left, color: kAccentGreen, size: 18),
                const SizedBox(width: 2),
                Text(
                  'BACK',
                  style: TextStyle(
                    color: kAccentGreen,
                    fontFamily: 'monospace',
                    fontSize: 12,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),
          // Settings gear
          GestureDetector(
            onTap: () => _showSettings(),
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: kBgCard,
                border: Border.all(color: kBorderColor, width: 0.5),
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Icon(Icons.settings, color: kTextSecondary, size: 16),
            ),
          ),
        ],
      ),
    );
  }

  void _showSettings() => showSettingsDialog(context);

  List<Widget> _buildSteps(String title) {
    final steps = [
      'Set radar mode to TEST to observe system self-check.',
      'Check transmitter output — verify power levels are nominal.',
      'Inspect waveguide connections for moisture or damage.',
      'Verify antenna rotation and alignment is within spec.',
      'Check receiver gain and sensitivity settings.',
      'Review system fault indicators on control panel.',
    ];
    return steps.asMap().entries.map((e) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 20, height: 20,
              margin: const EdgeInsets.only(right: 10, top: 1),
              decoration: BoxDecoration(
                color: kBorderColor.withOpacity(0.4),
                border: Border.all(color: kBorderColor, width: 0.5),
                borderRadius: BorderRadius.circular(3),
              ),
              child: Center(
                child: Text('${e.key + 1}',
                    style: const TextStyle(color: kAccentGreen,
                        fontFamily: 'monospace', fontSize: 10)),
              ),
            ),
            Expanded(
              child: Text(e.value,
                  style: const TextStyle(color: kTextPrimary,
                      fontFamily: 'monospace', fontSize: 11, height: 1.5)),
            ),
          ],
        ),
      );
    }).toList();
  }

  // ── HEADER ──────────────────────────────────
  Widget _buildHeader() {
    return Container(
      color: kBgPanel,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      child: Row(
        children: [
          const Text(
            'TROUBLESHOOTING MODULE',
            style: TextStyle(
              color: kTextPrimary,
              fontFamily: 'monospace',
              fontSize: 14,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ),
          ),
          const Spacer(),
          _militaryBadge('SET', kAccentGreen),
          const SizedBox(width: 12),
          Row(
            children: [
              const Text('Time: ', style: TextStyle(color: kTextSecondary, fontFamily: 'monospace', fontSize: 12)),
              Text(
                _timerDisplay,
                style: TextStyle(
                  color: _timeLeft < 30 ? kAccentRed : kAccentAmber,
                  fontFamily: 'monospace',
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _militaryBadge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        border: Border.all(color: color, width: 0.8),
        borderRadius: BorderRadius.circular(3),
      ),
      child: Text(label, style: TextStyle(color: color, fontSize: 11, fontFamily: 'monospace', fontWeight: FontWeight.bold)),
    );
  }

  // ── SCENARIO BANNER ──────────────────────────
  Widget _buildScenarioBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: const BoxDecoration(
        color: kBgPanel,
        border: Border(
          top: BorderSide(color: kBorderColor, width: 0.5),
          bottom: BorderSide(color: kBorderColor, width: 0.5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('SCENARIO', style: TextStyle(color: kTextSecondary, fontFamily: 'monospace', fontSize: 11, letterSpacing: 1)),
              const Spacer(),
              Container(width: 60, height: 2, color: kBorderColor),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            _scenario.title,
            style: const TextStyle(color: kAccentAmber, fontFamily: 'monospace', fontSize: 13, fontWeight: FontWeight.bold, letterSpacing: 0.8),
          ),
          const SizedBox(height: 2),
          Text(
            _scenario.description,
            style: const TextStyle(color: kTextPrimary, fontFamily: 'monospace', fontSize: 11, height: 1.4),
          ),
          const SizedBox(height: 6),
          Container(height: 0.5, color: kBorderColor),
          const SizedBox(height: 6),
          // Question line only — no choices
          Text(
            _scenario.question,
            style: TextStyle(
              color: kTextSecondary.withOpacity(0.8),
              fontFamily: 'monospace',
              fontSize: 10,
              fontStyle: FontStyle.italic,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  // ── LEFT PANEL (mode buttons) ────────────────
  Widget _buildLeftPanel() {
    return Container(
      width: 58,
      decoration: BoxDecoration(
        color: kBgPanel,
        border: Border.all(color: kBorderColor, width: 0.5),
        borderRadius: BorderRadius.circular(4),
      ),
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 5),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: kModeButtons.map((label) => _modeButton(label)).toList(),
      ),
    );
  }

  Widget _modeButton(String label) {
    final isActive = _selectedMode == label;
    return GestureDetector(
      onTap: () {
        setState(() => _selectedMode = label);
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 7),
        margin: const EdgeInsets.symmetric(vertical: 3),
        decoration: BoxDecoration(
          color: isActive ? kActiveBtn.withOpacity(0.3) : kInactiveBtn,
          border: Border.all(
            color: isActive ? kAccentGreen : kBorderColor,
            width: isActive ? 1 : 0.5,
          ),
          borderRadius: BorderRadius.circular(3),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: isActive ? kAccentGreen : kTextSecondary,
            fontFamily: 'monospace',
            fontSize: 9,
            fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  // ── CENTER PANEL (radar) ─────────────────────
  Widget _buildCenterPanel() {
    return Container(
      decoration: BoxDecoration(
        color: kBgPanel,
        border: Border.all(color: kBorderColor, width: 0.5),
        borderRadius: BorderRadius.circular(4),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: CustomPaint(
          painter: RadarPainter(
            sweepAngle: _sweepAngle,
            faultType: _scenario.faultType,
            solved: _solved,
            mode: _selectedMode,
          ),
          child: Container(),
        ),
      ),
    );
  }

  // ── RIGHT PANEL (diagnostic actions) ─────────
  Widget _buildRightPanel() {
    return Container(
      width: 110,
      decoration: BoxDecoration(
        color: kBgPanel,
        border: Border.all(color: kBorderColor, width: 0.5),
        borderRadius: BorderRadius.circular(4),
      ),
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 5),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: kDiagnosticActions.map((action) => _actionButton(action)).toList(),
      ),
    );
  }

  Widget _actionButton(String action) {
    final isSelected = _selectedAction == action;
    final isCorrect = action == _scenario.correctAction;
    final showFeedback = _showResult && isSelected;

    Color borderColor = kBorderColor;
    Color bgColor = kInactiveBtn;
    Color textColor = kTextSecondary;

    if (showFeedback) {
      borderColor = _isCorrect ? kAccentGreen : kAccentRed;
      bgColor = (_isCorrect ? kAccentGreen : kAccentRed).withOpacity(0.2);
      textColor = _isCorrect ? kAccentGreen : kAccentRed;
    } else if (isCorrect && _solved) {
      borderColor = kAccentGreen;
      bgColor = kAccentGreen.withOpacity(0.15);
      textColor = kAccentGreen;
    }

    return GestureDetector(
      onTap: () => _onActionTapped(action),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
        margin: const EdgeInsets.symmetric(vertical: 3),
        decoration: BoxDecoration(
          color: bgColor,
          border: Border.all(color: borderColor, width: 0.8),
          borderRadius: BorderRadius.circular(3),
        ),
        child: Text(
          action,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: textColor,
            fontFamily: 'monospace',
            fontSize: 10,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.3,
          ),
        ),
      ),
    );
  }

  // ── RESULT BANNER ────────────────────────────
  Widget _buildResultBanner() {
    if (!_showResult) return const SizedBox.shrink();
    return FadeTransition(
      opacity: _fadeController,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: _isCorrect ? kAccentGreen.withOpacity(0.15) : kAccentRed.withOpacity(0.15),
          border: Border.all(color: _isCorrect ? kAccentGreen : kAccentRed, width: 0.8),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Row(
          children: [
            Icon(_isCorrect ? Icons.check_circle_outline : Icons.cancel_outlined,
                color: _isCorrect ? kAccentGreen : kAccentRed, size: 18),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                _isCorrect ? _scenario.successMessage : 'Incorrect step. Try a different diagnostic action.',
                style: TextStyle(
                  color: _isCorrect ? kAccentGreen : kAccentRed,
                  fontFamily: 'monospace',
                  fontSize: 11,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── FINISH BUTTON ─────────────────────────────
  Widget _buildFinishButton() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 0, 6, 8),
      child: SizedBox(
        width: double.infinity,
        height: 44,
        child: ElevatedButton(
          onPressed: _solved ? _onFinish : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: _solved ? kAccentGreen : kBgCard,
            disabledBackgroundColor: kBgCard,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(4),
              side: BorderSide(color: _solved ? kAccentGreen : kBorderColor, width: 0.8),
            ),
          ),
          child: Text(
            'FINISH',
            style: TextStyle(
              color: _solved ? Colors.white : kTextSecondary,
              fontFamily: 'monospace',
              fontSize: 14,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// RADAR CUSTOM PAINTER
// ─────────────────────────────────────────────
// WEATHER CELL MODEL
// ─────────────────────────────────────────────
class _WxCell {
  final double dx;   // x offset from center as fraction of r
  final double dy;   // y offset from center as fraction of r
  final List<_WxLayer> layers; // outermost first

  const _WxCell({required this.dx, required this.dy, required this.layers});

  double get angle => atan2(dy, dx);
  double get dist => sqrt(dx * dx + dy * dy);
}

class _WxLayer {
  final double radius; // fraction of r
  final Color color;
  final double xScale;
  final double yScale;
  const _WxLayer(this.radius, this.color, {this.xScale = 1.3, this.yScale = 1.0});
}

// ─────────────────────────────────────────────
// WX RADAR CELLS PER FAULT TYPE
// ─────────────────────────────────────────────
final List<_WxCell> _kCellsNormal = [
  // Main storm — upper right
  _WxCell(dx: 0.35, dy: -0.30, layers: [
    _WxLayer(0.22, const Color(0xFF00CC00), xScale: 1.5, yScale: 1.1),
    _WxLayer(0.16, const Color(0xFFCCCC00), xScale: 1.4, yScale: 1.0),
    _WxLayer(0.11, const Color(0xFFFF6600), xScale: 1.3, yScale: 0.9),
    _WxLayer(0.07, const Color(0xFFDD0000), xScale: 1.2, yScale: 0.85),
    _WxLayer(0.04, const Color(0xFFCC00CC), xScale: 1.1, yScale: 0.8),
  ]),
  // Secondary cell — upper left area
  _WxCell(dx: -0.15, dy: -0.42, layers: [
    _WxLayer(0.14, const Color(0xFF00BB00), xScale: 1.4, yScale: 1.0),
    _WxLayer(0.09, const Color(0xFFBBBB00), xScale: 1.3, yScale: 0.9),
    _WxLayer(0.05, const Color(0xFFFF5500), xScale: 1.2, yScale: 0.8),
  ]),
  // Light precip band — left
  _WxCell(dx: -0.38, dy: -0.18, layers: [
    _WxLayer(0.13, const Color(0xFF009900), xScale: 1.8, yScale: 0.7),
    _WxLayer(0.07, const Color(0xFF007700), xScale: 1.5, yScale: 0.6),
  ]),
  // Scattered returns — right side
  _WxCell(dx: 0.55, dy: 0.10, layers: [
    _WxLayer(0.09, const Color(0xFF008800), xScale: 1.3, yScale: 1.0),
    _WxLayer(0.05, const Color(0xFF006600), xScale: 1.2, yScale: 0.9),
  ]),
  // Small cell — lower right
  _WxCell(dx: 0.28, dy: 0.38, layers: [
    _WxLayer(0.10, const Color(0xFF00AA00), xScale: 1.2, yScale: 1.0),
    _WxLayer(0.06, const Color(0xFFAAAA00), xScale: 1.1, yScale: 0.9),
  ]),
];

// ─────────────────────────────────────────────
// RADAR PAINTER
// ─────────────────────────────────────────────
class RadarPainter extends CustomPainter {
  final double sweepAngle;
  final RadarFaultType faultType;
  final bool solved;
  final String mode;

  RadarPainter({
    required this.sweepAngle,
    required this.faultType,
    required this.solved,
    this.mode = 'STBY',
  });

  // Phosphor fade: returns opacity based on how far behind the sweep a cell is
  double _phosphorOpacity(double cellAngle, double sweep, double peak) {
    double behind = (sweep - cellAngle) % (2 * pi);
    if (behind < 0) behind += 2 * pi;
    const fadeArc = pi * 1.6; // fade over ~290 degrees
    if (behind > fadeArc) return 0.0;
    return peak * (1.0 - behind / fadeArc);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final radarH = size.height - 28; // leave room for legend bar
    final cy = radarH / 2;
    final r = min(cx, cy) * 0.88;

    // ── Overall background ──
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint()..color = const Color(0xFF010A01),
    );

    // ── Outer bezel ──
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, radarH),
      Paint()..color = const Color(0xFF020C02),
    );

    // ── Radar circle background (CRT phosphor green tint) ──
    canvas.save();
    canvas.clipPath(Path()..addOval(Rect.fromCircle(center: Offset(cx, cy), radius: r)));
    canvas.drawCircle(Offset(cx, cy), r, Paint()..color = const Color(0xFF010E01));

    // ── Range rings ──
    final ringPaint = Paint()
      ..color = const Color(0xFF1A4D1A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.6;
    for (int i = 1; i <= 4; i++) {
      canvas.drawCircle(Offset(cx, cy), r * i / 4, ringPaint);
    }

    // ── Azimuth lines (every 30°) ──
    final azPaint = Paint()
      ..color = const Color(0xFF0F3010)
      ..strokeWidth = 0.4;
    for (int deg = 0; deg < 360; deg += 30) {
      final rad = deg * pi / 180 - pi / 2;
      canvas.drawLine(
        Offset(cx, cy),
        Offset(cx + r * cos(rad), cy + r * sin(rad)),
        azPaint,
      );
    }

    // ── Weather returns ──
    if (faultType != RadarFaultType.noReturn || solved) {
      _drawWeatherReturns(canvas, cx, cy, r);
    }

    // ── Sweep trail (phosphor glow) ──
    final sweepRect = Rect.fromCircle(center: Offset(cx, cy), radius: r);
    canvas.drawArc(
      sweepRect,
      sweepAngle - 1.2,
      1.2,
      true,
      Paint()
        ..shader = SweepGradient(
          center: Alignment.center,
          startAngle: sweepAngle - 1.2,
          endAngle: sweepAngle,
          colors: [
            Colors.transparent,
            const Color(0xFF00FF00).withOpacity(0.04),
            const Color(0xFF00FF00).withOpacity(0.10),
          ],
        ).createShader(sweepRect),
    );

    // ── Sweep line ──
    canvas.drawLine(
      Offset(cx, cy),
      Offset(cx + r * cos(sweepAngle), cy + r * sin(sweepAngle)),
      Paint()
        ..color = const Color(0xFF00FF41)
        ..strokeWidth = 1.2
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.5),
    );

    canvas.restore();

    // ── Outer ring border ──
    canvas.drawCircle(
      Offset(cx, cy), r,
      Paint()
        ..color = const Color(0xFF2A4A2A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    // ── Heading line (straight up — aircraft nose) ──
    canvas.drawLine(
      Offset(cx, cy),
      Offset(cx, cy - r),
      Paint()
        ..color = const Color(0xFFFFFFFF).withOpacity(0.6)
        ..strokeWidth = 0.8
        ..strokeCap = StrokeCap.round,
    );

    // ── Center aircraft symbol ──
    _drawAircraftSymbol(canvas, cx, cy);

    // ── Range labels on rings ──
    for (int i = 1; i <= 4; i++) {
      _drawText(canvas, '${i * 10}', cx + 3, cy - r * i / 4 + 2,
          const Color(0xFF3A7A3A), 8);
    }

    // ── HUD corner overlays ──
    _drawHud(canvas, size, cx, cy, r, radarH);

    // ── Color legend bar ──
    _drawLegendBar(canvas, size, radarH);
  }

  void _drawWeatherReturns(Canvas canvas, double cx, double cy, double r) {
    for (final cell in _kCellsNormal) {
      // For receiver sensitivity fault: skip cells beyond 55% radius
      if (faultType == RadarFaultType.receiverSensitivity && !solved) {
        if (cell.dist > 0.55) continue;
      }

      final cellAngle = cell.angle;
      final peak = faultType == RadarFaultType.weakEcho && !solved ? 0.35 : 0.92;
      final opacity = _phosphorOpacity(cellAngle, sweepAngle, peak);
      if (opacity <= 0.01) continue;

      final cellCx = cx + cell.dx * r;
      final cellCy = cy + cell.dy * r;

      // Draw layers outermost first
      for (final layer in cell.layers) {
        final rw = layer.radius * r * layer.xScale;
        final rh = layer.radius * r * layer.yScale;
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(cellCx, cellCy),
            width: rw * 2,
            height: rh * 2,
          ),
          Paint()..color = layer.color.withOpacity(opacity),
        );
      }
    }
  }

  void _drawAircraftSymbol(Canvas canvas, double cx, double cy) {
    final p = Paint()
      ..color = const Color(0xFFFFFFFF).withOpacity(0.8)
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    // Small aircraft nose-up symbol
    canvas.drawLine(Offset(cx, cy - 5), Offset(cx, cy + 4), p);
    canvas.drawLine(Offset(cx - 5, cy), Offset(cx + 5, cy), p);
    canvas.drawLine(Offset(cx - 2.5, cy + 3), Offset(cx + 2.5, cy + 3), p);
  }

  void _drawHud(Canvas canvas, Size size, double cx, double cy, double r, double radarH) {
    final tiltStr = 'TILT  3.0°';
    final rangeStr = '40 NM';
    final modeStr = 'WX';
    final gainStr = 'GAIN\nCAL';

    // Top-left: mode + tilt
    _drawText(canvas, modeStr, 8, 10, const Color(0xFF00DD00), 11, bold: true);
    _drawText(canvas, tiltStr, 8, 24, const Color(0xFF44AA44), 8);

    // Top-right: range
    _drawText(canvas, rangeStr, size.width - 8, 10, const Color(0xFF00DD00), 11,
        bold: true, alignRight: true);

    // Top-center: status
    final statusColor = faultType == RadarFaultType.noReturn && !solved
        ? const Color(0xFFFF3333)
        : const Color(0xFF44AA44);
    final statusText = faultType == RadarFaultType.noReturn && !solved
        ? 'NO RETURN'
        : faultType == RadarFaultType.weakEcho && !solved
            ? 'SIG LOW'
            : 'NORMAL';
    _drawText(canvas, statusText, cx, 10, statusColor, 9, center: true);

    // Bottom-left: gain
    _drawText(canvas, gainStr, 8, radarH - 22, const Color(0xFF44AA44), 8);

    // Bottom-right: sweep indicator
    _drawText(canvas, 'TF 80E', size.width - 8, radarH - 10,
        const Color(0xFF336633), 8, alignRight: true);

    // Left side: STBY / FAULT indicators
    _drawText(canvas, 'STTY\n${(cx * 0.1).toStringAsFixed(0)}', 4, cy - 20,
        const Color(0xFF226622), 7);
  }

  void _drawLegendBar(Canvas canvas, Size size, double radarH) {
    final barY = radarH + 4.0;
    final barH = 16.0;
    final barW = size.width - 16.0;
    final barX = 8.0;

    // Legend colors in order
    final colors = [
      const Color(0xFF000000),
      const Color(0xFF003300),
      const Color(0xFF00AA00),
      const Color(0xFF00FF00),
      const Color(0xFFCCCC00),
      const Color(0xFFFFAA00),
      const Color(0xFFFF4400),
      const Color(0xFFCC0000),
      const Color(0xFFCC00CC),
    ];

    final segW = barW / colors.length;
    for (int i = 0; i < colors.length; i++) {
      canvas.drawRect(
        Rect.fromLTWH(barX + i * segW, barY, segW, barH),
        Paint()..color = colors[i],
      );
    }

    // Border around legend
    canvas.drawRect(
      Rect.fromLTWH(barX, barY, barW, barH),
      Paint()
        ..color = const Color(0xFF2A4A2A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.5,
    );

    // Labels
    _drawText(canvas, 'NONE', barX + 2, barY + barH + 9,
        const Color(0xFF336633), 7);
    _drawText(canvas, 'LIGHT', barX + segW * 2, barY + barH + 9,
        const Color(0xFF33AA33), 7);
    _drawText(canvas, 'MOD', barX + segW * 4, barY + barH + 9,
        const Color(0xFFAAAA33), 7);
    _drawText(canvas, 'HEAVY', barX + segW * 5.5, barY + barH + 9,
        const Color(0xFFAA5533), 7);
    _drawText(canvas, 'SEV', barX + segW * 7, barY + barH + 9,
        const Color(0xFFAA3333), 7);
    _drawText(canvas, 'EXTR', barX + segW * 8, barY + barH + 9,
        const Color(0xFFAA33AA), 7);
  }

  void _drawText(
    Canvas canvas,
    String text,
    double x,
    double y,
    Color color,
    double fontSize, {
    bool bold = false,
    bool alignRight = false,
    bool center = false,
  }) {
    for (final line in text.split('\n')) {
      final tp = TextPainter(
        text: TextSpan(
          text: line,
          style: TextStyle(
            color: color,
            fontSize: fontSize,
            fontFamily: 'monospace',
            fontWeight: bold ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      double drawX = x;
      if (alignRight) drawX = x - tp.width;
      if (center) drawX = x - tp.width / 2;
      tp.paint(canvas, Offset(drawX, y));
      y += fontSize + 2;
    }
  }

  @override
  bool shouldRepaint(RadarPainter old) =>
      old.sweepAngle != sweepAngle ||
      old.solved != solved ||
      old.faultType != faultType;
}