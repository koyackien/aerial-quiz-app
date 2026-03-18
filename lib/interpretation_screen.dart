import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../../features/settings/settings_dialog.dart';

// ─────────────────────────────────────────────
// THEME COLORS
// ─────────────────────────────────────────────
const kBgDark       = Color(0xFF0D1A0D);
const kBgPanel      = Color(0xFF141F10);
const kBgCard       = Color(0xFF1A2A18);
const kBorderColor  = Color(0xFF3A5C30);
const kAccentGreen  = Color(0xFF4CAF50);
const kAccentAmber  = Color(0xFFFFB300);
const kAccentRed    = Color(0xFFE53935);
const kAccentBlue   = Color(0xFF1565C0);
const kTextPrimary  = Color(0xFFD4E8C2);
const kTextSecondary= Color(0xFF8BAA78);
const kGridLine     = Color(0xFF0D2A0D);

// Choice button colors (A=green, B=amber, C=teal, D=red)
const kChoiceColors = [
  Color(0xFF2E7D32),
  Color(0xFFE65100),
  Color(0xFF00695C),
  Color(0xFFB71C1C),
];

// ─────────────────────────────────────────────
// DATA MODEL
// ─────────────────────────────────────────────
class InterpretationQuestion {
  final String question;
  final List<String> choices;
  final int correctIndex;
  final String explanation;
  final RadarScenarioType radarType;

  const InterpretationQuestion({
    required this.question,
    required this.choices,
    required this.correctIndex,
    required this.explanation,
    required this.radarType,
  });
}

enum RadarScenarioType {
  severeStorm,
  groundClutter,
  attenuationShadow,
  lightPrecip,
}

const List<InterpretationQuestion> kQuestions = [
  InterpretationQuestion(
    question: 'What does this radar display indicate?',
    choices: ['Severe Storm', 'Ground Clutter', 'Attenuation Shadow', 'System Fault'],
    correctIndex: 0,
    explanation: 'The red and magenta core with concentric color rings indicates a severe storm cell with extreme precipitation. The gradient from green to magenta shows increasing reflectivity.',
    radarType: RadarScenarioType.severeStorm,
  ),
  InterpretationQuestion(
    question: 'What phenomenon is displayed on this radar return?',
    choices: ['Severe Storm', 'Ground Clutter', 'Attenuation Shadow', 'Light Precipitation'],
    correctIndex: 2,
    explanation: 'Attenuation shadow is caused by heavy rain or storm cells in the radar\'s path blocking and weakening the signal behind them. The blank wedge behind the storm indicates signal loss.',
    radarType: RadarScenarioType.attenuationShadow,
  ),
  InterpretationQuestion(
    question: 'The radar shows returns near the aircraft at close range only. What is the likely cause?',
    choices: ['Severe Storm', 'Ground Clutter', 'Attenuation Shadow', 'Light Precipitation'],
    correctIndex: 1,
    explanation: 'Ground clutter appears as strong returns near the aircraft center at low tilt angles. It is caused by radar energy reflecting off terrain, buildings, or other ground-based objects.',
    radarType: RadarScenarioType.groundClutter,
  ),
  InterpretationQuestion(
    question: 'Uniform green returns scattered across the display indicate what?',
    choices: ['Severe Storm', 'Ground Clutter', 'Attenuation Shadow', 'Light Precipitation'],
    correctIndex: 3,
    explanation: 'Uniform low-intensity green returns across a wide area indicate light precipitation such as drizzle or light rain. No significant weather threat is present.',
    radarType: RadarScenarioType.lightPrecip,
  ),
];

// ─────────────────────────────────────────────
// INTERPRETATION SCREEN
// ─────────────────────────────────────────────
class InterpretationScreen extends StatefulWidget {
  const InterpretationScreen({super.key});

  @override
  State<InterpretationScreen> createState() => _InterpretationScreenState();
}

class _InterpretationScreenState extends State<InterpretationScreen>
    with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  int _score = 0;
  int _timeLeft = 30;
  Timer? _timer;
  Timer? _sweepTimer;
  double _sweepAngle = -pi / 2;
  int? _selectedChoice;
  bool _answered = false;
  bool _showExplanation = false;
  late AnimationController _resultCtrl;
  late Animation<double> _resultFade;

  InterpretationQuestion get _q => kQuestions[_currentIndex];

  @override
  void initState() {
    super.initState();
    _resultCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _resultFade = CurvedAnimation(parent: _resultCtrl, curve: Curves.easeOut);
    _startTimer();
    _startSweep();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_timeLeft > 0 && !_answered) {
        setState(() => _timeLeft--);
      } else if (_timeLeft == 0 && !_answered) {
        _onAnswer(-1); // time up = wrong
      }
    });
  }

  void _startSweep() {
    _sweepTimer = Timer.periodic(const Duration(milliseconds: 50), (_) {
      setState(() => _sweepAngle = (_sweepAngle + 0.03) % (2 * pi));
    });
  }

  String get _timerDisplay => _timeLeft.toString().padLeft(2, '0');

  void _onAnswer(int index) {
    if (_answered) return;
    setState(() {
      _selectedChoice = index;
      _answered = true;
      if (index == _q.correctIndex) _score++;
      _resultCtrl.forward();
    });
    _timer?.cancel();
  }

  void _nextQuestion() {
    if (_currentIndex < kQuestions.length - 1) {
      setState(() {
        _currentIndex++;
        _selectedChoice = null;
        _answered = false;
        _showExplanation = false;
        _timeLeft = 30;
        _resultCtrl.reset();
      });
      _startTimer();
    } else {
      _showFinalResults();
    }
  }

  void _showFinalResults() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: kBgCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: const BorderSide(color: kBorderColor),
        ),
        title: const Text('FINAL RESULTS',
            style: TextStyle(color: kAccentAmber, fontFamily: 'monospace',
                fontSize: 15, fontWeight: FontWeight.bold, letterSpacing: 1)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _resultStatRow('Score', '$_score / ${kQuestions.length}'),
            _resultStatRow('Accuracy', '${(_score / kQuestions.length * 100).round()}%'),
            _resultStatRow('Questions', '${kQuestions.length}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () { Navigator.pop(context); _restartQuiz(); },
            child: const Text('RETRY', style: TextStyle(color: kTextSecondary, fontFamily: 'monospace')),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('MAIN MENU', style: TextStyle(color: kAccentGreen, fontFamily: 'monospace')),
          ),
        ],
      ),
    );
  }

  Widget _resultStatRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Text('$label: ', style: const TextStyle(color: kTextSecondary, fontFamily: 'monospace', fontSize: 12)),
          Text(value, style: const TextStyle(color: kTextPrimary, fontFamily: 'monospace', fontSize: 12, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  void _restartQuiz() {
    setState(() {
      _currentIndex = 0;
      _score = 0;
      _selectedChoice = null;
      _answered = false;
      _showExplanation = false;
      _timeLeft = 30;
      _resultCtrl.reset();
    });
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _sweepTimer?.cancel();
    _resultCtrl.dispose();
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
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    _buildQuestionRow(),
                    if (_answered) _buildResultSection(),
                    if (_answered) _buildActionButtons(),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),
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
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Row(
              children: [
                const Icon(Icons.chevron_left, color: kAccentGreen, size: 18),
                const SizedBox(width: 2),
                const Text('BACK',
                    style: TextStyle(color: kAccentGreen, fontFamily: 'monospace',
                        fontSize: 12, letterSpacing: 1)),
              ],
            ),
          ),
          const Spacer(),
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

  // ── HEADER ───────────────────────────────────
  Widget _buildHeader() {
    return Container(
      color: kBgPanel,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          const Text('INTERPRETATION MODULE',
              style: TextStyle(color: kTextPrimary, fontFamily: 'monospace',
                  fontSize: 13, fontWeight: FontWeight.bold, letterSpacing: 1)),
          const Spacer(),
          // Timer badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: (_timeLeft <= 10 ? kAccentRed : kAccentGreen).withOpacity(0.15),
              border: Border.all(
                  color: _timeLeft <= 10 ? kAccentRed : kAccentGreen, width: 0.8),
              borderRadius: BorderRadius.circular(3),
            ),
            child: Row(
              children: [
                Text('Time: ',
                    style: TextStyle(
                        color: kTextSecondary, fontFamily: 'monospace', fontSize: 11)),
                Text(_timerDisplay,
                    style: TextStyle(
                        color: _timeLeft <= 10 ? kAccentRed : kAccentAmber,
                        fontFamily: 'monospace',
                        fontSize: 13,
                        fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── QUESTION + SCORE ROW ─────────────────────
  Widget _buildQuestionRow() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: const BoxDecoration(
        color: kBgPanel,
        border: Border(bottom: BorderSide(color: kBorderColor, width: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('QUESTION:',
                  style: TextStyle(color: kAccentAmber, fontFamily: 'monospace',
                      fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1)),
              const Spacer(),
              Text('Score: $_score / ${kQuestions.length} correct',
                  style: const TextStyle(color: kTextSecondary,
                      fontFamily: 'monospace', fontSize: 11)),
            ],
          ),
          const SizedBox(height: 8),
          Text(_q.question,
              style: const TextStyle(color: kTextPrimary, fontFamily: 'monospace',
                  fontSize: 12, height: 1.4)),
          const SizedBox(height: 12),

          // Radar + choices row
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Radar display
              Expanded(
                flex: 5,
                child: AspectRatio(
                  aspectRatio: 1,
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: kBorderColor, width: 0.5),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: CustomPaint(
                        painter: _InterpRadarPainter(
                          sweepAngle: _sweepAngle,
                          scenarioType: _q.radarType,
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 10),

              // Choices
              Expanded(
                flex: 5,
                child: Column(
                  children: List.generate(_q.choices.length, (i) {
                    return _buildChoiceButton(i, _q.choices[i]);
                  }),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildChoiceButton(int index, String label) {
    final letters = ['A', 'B', 'C', 'D'];
    final isSelected = _selectedChoice == index;
    final isCorrect = index == _q.correctIndex;

    Color bgColor = kChoiceColors[index];
    Color borderColor = kChoiceColors[index].withOpacity(0.6);
    Color textColor = kTextPrimary;

    if (_answered) {
      if (isCorrect) {
        bgColor = kAccentGreen.withOpacity(0.3);
        borderColor = kAccentGreen;
      } else if (isSelected && !isCorrect) {
        bgColor = kAccentRed.withOpacity(0.3);
        borderColor = kAccentRed;
      } else {
        bgColor = kBgCard;
        borderColor = kBorderColor;
        textColor = kTextSecondary;
      }
    }

    return GestureDetector(
      onTap: _answered ? null : () => _onAnswer(index),
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        decoration: BoxDecoration(
          color: bgColor,
          border: Border.all(color: borderColor, width: 0.8),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Row(
          children: [
            Container(
              width: 22,
              height: 22,
              margin: const EdgeInsets.only(right: 8),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.3),
                borderRadius: BorderRadius.circular(3),
              ),
              child: Center(
                child: Text(letters[index],
                    style: TextStyle(
                        color: textColor,
                        fontFamily: 'monospace',
                        fontSize: 11,
                        fontWeight: FontWeight.bold)),
              ),
            ),
            Expanded(
              child: Text(label,
                  style: TextStyle(
                      color: textColor,
                      fontFamily: 'monospace',
                      fontSize: 11,
                      fontWeight: FontWeight.bold)),
            ),
            if (_answered && isCorrect)
              const Icon(Icons.check_circle, color: kAccentGreen, size: 16),
            if (_answered && isSelected && !isCorrect)
              const Icon(Icons.cancel, color: kAccentRed, size: 16),
          ],
        ),
      ),
    );
  }

  // ── RESULTS SECTION ──────────────────────────
  Widget _buildResultSection() {
    final correct = _selectedChoice == _q.correctIndex;
    return FadeTransition(
      opacity: _resultFade,
      child: Container(
        margin: const EdgeInsets.fromLTRB(12, 12, 12, 0),
        decoration: BoxDecoration(
          color: kBgPanel,
          border: Border.all(color: kBorderColor, width: 0.5),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Results header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: kBorderColor, width: 0.5)),
              ),
              child: const Text('RESULTS',
                  style: TextStyle(color: kAccentAmber, fontFamily: 'monospace',
                      fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 2)),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Correct / Incorrect badge + answer
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: correct ? kAccentGreen : kAccentRed,
                          borderRadius: BorderRadius.circular(3),
                        ),
                        child: Text(
                          correct ? 'CORRECT!' : 'INCORRECT!',
                          style: const TextStyle(
                              color: Colors.white,
                              fontFamily: 'monospace',
                              fontSize: 10,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: RichText(
                          text: TextSpan(
                            style: const TextStyle(
                                color: kTextPrimary, fontFamily: 'monospace', fontSize: 11),
                            children: [
                              if (!correct) ...[
                                TextSpan(
                                  text: _q.choices[_q.correctIndex],
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                                const TextSpan(text: ' is the correct answer.'),
                              ] else
                                const TextSpan(text: 'Well done!'),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  // Explanation (shown after review tap)
                  if (_showExplanation) ...[
                    Container(height: 0.5, color: kBorderColor),
                    const SizedBox(height: 8),
                    Text('Explanation: ${_q.explanation}',
                        style: const TextStyle(
                            color: kTextSecondary,
                            fontFamily: 'monospace',
                            fontSize: 11,
                            height: 1.5)),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── ACTION BUTTONS ───────────────────────────
  Widget _buildActionButtons() {
    final isLast = _currentIndex == kQuestions.length - 1;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
      child: Row(
        children: [
          // Review Explanation
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _showExplanation = !_showExplanation),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 13),
                decoration: BoxDecoration(
                  color: kBgCard,
                  border: Border.all(color: kAccentBlue, width: 0.8),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _showExplanation ? 'HIDE EXPLANATION' : 'REVIEW EXPLANATION',
                      style: const TextStyle(
                          color: Color(0xFF42A5F5),
                          fontFamily: 'monospace',
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      _showExplanation ? Icons.expand_less : Icons.chevron_right,
                      color: Color(0xFF42A5F5),
                      size: 14,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          // Next Question
          Expanded(
            child: GestureDetector(
              onTap: _nextQuestion,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 13),
                decoration: BoxDecoration(
                  color: kAccentAmber.withOpacity(0.15),
                  border: Border.all(color: kAccentAmber, width: 0.8),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      isLast ? 'FINISH' : 'NEXT QUESTION',
                      style: const TextStyle(
                          color: kAccentAmber,
                          fontFamily: 'monospace',
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5),
                    ),
                    const SizedBox(width: 4),
                    const Icon(Icons.chevron_right, color: kAccentAmber, size: 14),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// RADAR PAINTER — INTERPRETATION MODE
// ─────────────────────────────────────────────
class _InterpRadarPainter extends CustomPainter {
  final double sweepAngle;
  final RadarScenarioType scenarioType;

  _InterpRadarPainter({required this.sweepAngle, required this.scenarioType});

  double _phosphorOpacity(double cellAngle, double sweep, double peak) {
    double behind = (sweep - cellAngle) % (2 * pi);
    if (behind < 0) behind += 2 * pi;
    const fadeArc = pi * 1.6;
    if (behind > fadeArc) return 0.0;
    return peak * (1.0 - behind / fadeArc);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final radarH = size.height - 20.0;
    final cy = radarH / 2;
    final r = min(cx, cy) * 0.88;

    // Background
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height),
        Paint()..color = const Color(0xFF010A01));

    canvas.save();
    canvas.clipPath(
        Path()..addOval(Rect.fromCircle(center: Offset(cx, cy), radius: r)));

    canvas.drawCircle(Offset(cx, cy), r, Paint()..color = const Color(0xFF010E01));

    // Rings
    for (int i = 1; i <= 4; i++) {
      canvas.drawCircle(Offset(cx, cy), r * i / 4,
          Paint()
            ..color = const Color(0xFF1A4D1A)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.5);
    }

    // Azimuth lines
    for (int deg = 0; deg < 360; deg += 30) {
      final rad = deg * pi / 180 - pi / 2;
      canvas.drawLine(Offset(cx, cy),
          Offset(cx + r * cos(rad), cy + r * sin(rad)),
          Paint()..color = const Color(0xFF0F3010)..strokeWidth = 0.3);
    }

    // Weather returns per scenario
    _drawScenario(canvas, cx, cy, r);

    // Sweep trail
    final rect = Rect.fromCircle(center: Offset(cx, cy), radius: r);
    canvas.drawArc(rect, sweepAngle - 1.2, 1.2, true,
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
          ).createShader(rect));

    // Sweep line
    canvas.drawLine(Offset(cx, cy),
        Offset(cx + r * cos(sweepAngle), cy + r * sin(sweepAngle)),
        Paint()
          ..color = const Color(0xFF00FF41)
          ..strokeWidth = 1.0
          ..strokeCap = StrokeCap.round
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.5));

    canvas.restore();

    // Border
    canvas.drawCircle(Offset(cx, cy), r,
        Paint()
          ..color = const Color(0xFF2A4A2A)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0);

    // Heading line
    canvas.drawLine(Offset(cx, cy), Offset(cx, cy - r),
        Paint()
          ..color = Colors.white.withOpacity(0.5)
          ..strokeWidth = 0.7);

    // Center dot
    canvas.drawCircle(Offset(cx, cy), 2.5,
        Paint()..color = const Color(0xFF00FF41));

    // Legend bar
    _drawLegend(canvas, size, radarH);
  }

  void _drawScenario(Canvas canvas, double cx, double cy, double r) {
    switch (scenarioType) {
      case RadarScenarioType.severeStorm:
        _drawCell(canvas, cx, cy, r, 0.25, -0.30, [
          _Layer(0.26, const Color(0xFF00CC00), 1.6, 1.1),
          _Layer(0.20, const Color(0xFFCCCC00), 1.5, 1.0),
          _Layer(0.14, const Color(0xFFFF6600), 1.4, 0.9),
          _Layer(0.09, const Color(0xFFDD0000), 1.3, 0.85),
          _Layer(0.05, const Color(0xFFCC00CC), 1.1, 0.8),
        ], 0.92);
        _drawCell(canvas, cx, cy, r, -0.10, -0.38, [
          _Layer(0.13, const Color(0xFF00BB00), 1.4, 1.0),
          _Layer(0.08, const Color(0xFFBBBB00), 1.3, 0.9),
          _Layer(0.04, const Color(0xFFFF5500), 1.2, 0.8),
        ], 0.85);
        break;

      case RadarScenarioType.groundClutter:
        // Dense returns close to center
        for (double a = 0; a < 2 * pi; a += 0.4) {
          final dist = 0.15 + Random(a.toInt()).nextDouble() * 0.15;
          final op = _phosphorOpacity(a, sweepAngle, 0.8);
          if (op <= 0.01) continue;
          canvas.drawOval(
            Rect.fromCenter(
              center: Offset(cx + dist * r * cos(a), cy + dist * r * sin(a)),
              width: r * 0.14, height: r * 0.09,
            ),
            Paint()..color = const Color(0xFF00BB00).withOpacity(op),
          );
        }
        // Bright central cluster
        canvas.drawCircle(Offset(cx, cy), r * 0.12,
            Paint()..color = const Color(0xFF00DD00).withOpacity(0.6));
        canvas.drawCircle(Offset(cx, cy), r * 0.06,
            Paint()..color = const Color(0xFFCCCC00).withOpacity(0.7));
        break;

      case RadarScenarioType.attenuationShadow:
        // Main storm
        _drawCell(canvas, cx, cy, r, 0.20, -0.28, [
          _Layer(0.22, const Color(0xFF00CC00), 1.5, 1.0),
          _Layer(0.16, const Color(0xFFCCCC00), 1.4, 0.9),
          _Layer(0.11, const Color(0xFFFF6600), 1.3, 0.85),
          _Layer(0.07, const Color(0xFFDD0000), 1.2, 0.8),
          _Layer(0.04, const Color(0xFFCC00CC), 1.0, 0.75),
        ], 0.9);
        // Attenuation shadow wedge (dark behind storm)
        final shadowPath = Path();
        shadowPath.moveTo(cx, cy);
        shadowPath.arcTo(
          Rect.fromCircle(center: Offset(cx, cy), radius: r * 0.95),
          -pi / 2 - 0.22,
          0.44,
          false,
        );
        shadowPath.close();
        canvas.drawPath(shadowPath,
            Paint()..color = const Color(0xFF010E01).withOpacity(0.85));
        break;

      case RadarScenarioType.lightPrecip:
        // Scattered uniform green
        for (double a = 0; a < 2 * pi; a += 0.5) {
          for (double d = 0.2; d < 0.85; d += 0.25) {
            final op = _phosphorOpacity(a, sweepAngle, 0.7);
            if (op <= 0.01) continue;
            canvas.drawOval(
              Rect.fromCenter(
                center: Offset(cx + d * r * cos(a), cy + d * r * sin(a)),
                width: r * 0.16, height: r * 0.10,
              ),
              Paint()..color = const Color(0xFF009900).withOpacity(op * 0.6),
            );
          }
        }
        break;
    }
  }

  void _drawCell(Canvas canvas, double cx, double cy, double r,
      double dx, double dy, List<_Layer> layers, double peak) {
    final cellAngle = atan2(dy, dx);
    final op = _phosphorOpacity(cellAngle, sweepAngle, peak);
    if (op <= 0.01) return;
    for (final l in layers) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(cx + dx * r, cy + dy * r),
          width: l.radius * r * l.xScale * 2,
          height: l.radius * r * l.yScale * 2,
        ),
        Paint()..color = l.color.withOpacity(op),
      );
    }
  }

  void _drawLegend(Canvas canvas, Size size, double radarH) {
    const colors = [
      Color(0xFF000000), Color(0xFF003300), Color(0xFF00AA00),
      Color(0xFF00FF00), Color(0xFFCCCC00), Color(0xFFFFAA00),
      Color(0xFFFF4400), Color(0xFFCC0000), Color(0xFFCC00CC),
    ];
    final barW = size.width - 8.0;
    final segW = barW / colors.length;
    final barY = radarH + 3.0;
    for (int i = 0; i < colors.length; i++) {
      canvas.drawRect(
        Rect.fromLTWH(4 + i * segW, barY, segW, 10),
        Paint()..color = colors[i],
      );
    }
    canvas.drawRect(
      Rect.fromLTWH(4, barY, barW, 10),
      Paint()
        ..color = const Color(0xFF2A4A2A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.4,
    );
  }

  @override
  bool shouldRepaint(_InterpRadarPainter old) =>
      old.sweepAngle != sweepAngle || old.scenarioType != scenarioType;
}

class _Layer {
  final double radius;
  final Color color;
  final double xScale;
  final double yScale;
  const _Layer(this.radius, this.color, this.xScale, this.yScale);
}