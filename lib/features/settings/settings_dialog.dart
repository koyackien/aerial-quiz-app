import 'package:flutter/material.dart';

// ─────────────────────────────────────────────
// COLORS
// ─────────────────────────────────────────────
const _kBgPanel      = Color(0xFF141F10);
const _kBgCard       = Color(0xFF1A2A18);
const _kBorderColor  = Color(0xFF3A5C30);
const _kAccentGreen  = Color(0xFF4CAF50);
const _kAccentAmber  = Color(0xFFFFB300);
const _kTextPrimary  = Color(0xFFD4E8C2);
const _kTextSecondary= Color(0xFF8BAA78);

// ─────────────────────────────────────────────
// SHOW HELPER
// ─────────────────────────────────────────────
void showSettingsDialog(BuildContext context) {
  showDialog(
    context: context,
    barrierColor: Colors.black.withOpacity(0.7),
    builder: (_) => const _SettingsDialog(),
  );
}

// ─────────────────────────────────────────────
// DIALOG WIDGET
// ─────────────────────────────────────────────
class _SettingsDialog extends StatefulWidget {
  const _SettingsDialog();

  @override
  State<_SettingsDialog> createState() => _SettingsDialogState();
}

class _SettingsDialogState extends State<_SettingsDialog> {
  bool _soundOn = true;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 40, vertical: 80),
      child: Container(
        decoration: BoxDecoration(
          color: _kBgPanel,
          border: Border.all(color: _kBorderColor, width: 0.8),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── Header ──
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: const BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: _kBorderColor, width: 0.5),
                ),
              ),
              child: Row(
                children: [
                  const Spacer(),
                  const Text(
                    'SETTINGS',
                    style: TextStyle(
                      color: _kTextPrimary,
                      fontFamily: 'monospace',
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 3,
                    ),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: _kBgCard,
                        border: Border.all(color: _kBorderColor, width: 0.5),
                        borderRadius: BorderRadius.circular(3),
                      ),
                      child: const Icon(Icons.close, color: _kTextSecondary, size: 14),
                    ),
                  ),
                ],
              ),
            ),

            // ── Sound toggle ──
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
              decoration: const BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: _kBorderColor, width: 0.5),
                ),
              ),
              child: Row(
                children: [
                  const Text(
                    'Sound',
                    style: TextStyle(
                      color: _kTextPrimary,
                      fontFamily: 'monospace',
                      fontSize: 13,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const Spacer(),
                  _MilitaryToggle(
                    value: _soundOn,
                    onChanged: (v) => setState(() => _soundOn = v),
                  ),
                ],
              ),
            ),

            // ── Help / Tutorial ──
            _buildMenuRow(
              label: 'Help / Tutorial',
              onTap: () {
                Navigator.pop(context);
                _showHelpDialog(context);
              },
            ),

            // ── About the app ──
            _buildMenuRow(
              label: 'About the App',
              onTap: () {
                Navigator.pop(context);
                _showAboutDialog(context);
              },
              isLast: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuRow({
    required String label,
    required VoidCallback onTap,
    bool isLast = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        decoration: BoxDecoration(
          color: Colors.transparent,
          border: isLast
              ? null
              : const Border(
                  bottom: BorderSide(color: _kBorderColor, width: 0.5),
                ),
        ),
        child: Row(
          children: [
            Text(
              label,
              style: const TextStyle(
                color: _kTextPrimary,
                fontFamily: 'monospace',
                fontSize: 13,
                letterSpacing: 0.5,
              ),
            ),
            const Spacer(),
            const Icon(Icons.chevron_right, color: _kTextSecondary, size: 16),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// MILITARY TOGGLE
// ─────────────────────────────────────────────
class _MilitaryToggle extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  const _MilitaryToggle({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 48,
        height: 26,
        decoration: BoxDecoration(
          color: value ? _kAccentGreen.withOpacity(0.2) : _kBgCard,
          border: Border.all(
            color: value ? _kAccentGreen : _kBorderColor,
            width: 0.8,
          ),
          borderRadius: BorderRadius.circular(3),
        ),
        child: Row(
          children: [
            // ON half
            Expanded(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: value ? _kAccentGreen : Colors.transparent,
                  borderRadius: BorderRadius.circular(2),
                ),
                child: Center(
                  child: Text(
                    'ON',
                    style: TextStyle(
                      color: value ? Colors.white : _kTextSecondary.withOpacity(0.4),
                      fontFamily: 'monospace',
                      fontSize: 7,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
            // OFF half
            Expanded(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: !value ? _kBorderColor : Colors.transparent,
                  borderRadius: BorderRadius.circular(2),
                ),
                child: Center(
                  child: Text(
                    'OFF',
                    style: TextStyle(
                      color: !value ? _kTextPrimary : _kTextSecondary.withOpacity(0.4),
                      fontFamily: 'monospace',
                      fontSize: 7,
                      fontWeight: FontWeight.bold,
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

// ─────────────────────────────────────────────
// HELP / TUTORIAL DIALOG
// ─────────────────────────────────────────────
void _showHelpDialog(BuildContext context) {
  showDialog(
    context: context,
    barrierColor: Colors.black.withOpacity(0.7),
    builder: (_) => Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 60),
      child: Container(
        decoration: BoxDecoration(
          color: _kBgPanel,
          border: Border.all(color: _kBorderColor, width: 0.8),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: _kBorderColor, width: 0.5)),
              ),
              child: Row(
                children: [
                  const Text('HELP / TUTORIAL',
                      style: TextStyle(color: _kAccentAmber, fontFamily: 'monospace',
                          fontSize: 13, fontWeight: FontWeight.bold, letterSpacing: 2)),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(Icons.close, color: _kTextSecondary, size: 16),
                  ),
                ],
              ),
            ),
            // Content
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _helpSection('Troubleshooting Mode',
                        'A real-life radar fault scenario is presented. Analyze the radar display and select the correct diagnostic action from the right panel to resolve the fault.'),
                    const SizedBox(height: 14),
                    _helpSection('Interpretation Mode',
                        'A radar display is shown with a question. Select the correct answer from the four choices (A–D) to identify what the radar is showing.'),
                    const SizedBox(height: 14),
                    _helpSection('Radar Display',
                        'Colors indicate precipitation intensity:\n  Green = Light\n  Yellow = Moderate\n  Orange = Heavy\n  Red = Very Heavy\n  Magenta = Extreme'),
                    const SizedBox(height: 14),
                    _helpSection('Controls',
                        'Use the left panel mode buttons to simulate radar operation. Tap diagnostic action buttons on the right to troubleshoot. The timer counts your response time.'),
                  ],
                ),
              ),
            ),
            // Close button
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: _kBorderColor, width: 0.5)),
              ),
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: _kAccentGreen.withOpacity(0.1),
                    border: Border.all(color: _kAccentGreen, width: 0.8),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Center(
                    child: Text('GOT IT',
                        style: TextStyle(color: _kAccentGreen, fontFamily: 'monospace',
                            fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 2)),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

Widget _helpSection(String title, String body) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(title,
          style: const TextStyle(color: _kAccentAmber, fontFamily: 'monospace',
              fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
      const SizedBox(height: 6),
      Text(body,
          style: const TextStyle(color: _kTextSecondary, fontFamily: 'monospace',
              fontSize: 11, height: 1.6)),
    ],
  );
}

// ─────────────────────────────────────────────
// ABOUT DIALOG
// ─────────────────────────────────────────────
void _showAboutDialog(BuildContext context) {
  showDialog(
    context: context,
    barrierColor: Colors.black.withOpacity(0.7),
    builder: (_) => Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 40, vertical: 80),
      child: Container(
        decoration: BoxDecoration(
          color: _kBgPanel,
          border: Border.all(color: _kBorderColor, width: 0.8),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: _kBorderColor, width: 0.5)),
              ),
              child: Row(
                children: [
                  const Text('ABOUT THE APP',
                      style: TextStyle(color: _kAccentAmber, fontFamily: 'monospace',
                          fontSize: 13, fontWeight: FontWeight.bold, letterSpacing: 2)),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(Icons.close, color: _kTextSecondary, size: 16),
                  ),
                ],
              ),
            ),
            // Content
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  // App name + radar icon row
                  Row(
                    children: [
                      Container(
                        width: 48, height: 48,
                        decoration: BoxDecoration(
                          color: _kBgCard,
                          border: Border.all(color: _kAccentGreen, width: 0.8),
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: const Icon(Icons.radar, color: _kAccentGreen, size: 24),
                      ),
                      const SizedBox(width: 14),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('RADARSKILL',
                              style: TextStyle(color: _kAccentGreen, fontFamily: 'monospace',
                                  fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 3)),
                          const SizedBox(height: 2),
                          Text('v1.0.0',
                              style: TextStyle(color: _kTextSecondary.withOpacity(0.6),
                                  fontFamily: 'monospace', fontSize: 10)),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(height: 0.5, color: _kBorderColor),
                  const SizedBox(height: 16),
                  _aboutRow('Purpose',
                      'Interactive learning simulator for airborne weather radar interpretation and troubleshooting.'),
                  const SizedBox(height: 10),
                  _aboutRow('For',      'BSAET Students'),
                  const SizedBox(height: 10),
                  _aboutRow('Type',     'Thesis Project'),
                  const SizedBox(height: 10),
                  _aboutRow('Platform', 'Flutter (iOS / Android)'),
                ],
              ),
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: _kAccentGreen.withOpacity(0.1),
                    border: Border.all(color: _kAccentGreen, width: 0.8),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Center(
                    child: Text('CLOSE',
                        style: TextStyle(color: _kAccentGreen, fontFamily: 'monospace',
                            fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 2)),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

Widget _aboutRow(String label, String value) {
  return Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SizedBox(
        width: 72,
        child: Text(label,
            style: const TextStyle(color: _kTextSecondary, fontFamily: 'monospace', fontSize: 11)),
      ),
      const SizedBox(width: 8),
      Expanded(
        child: Text(value,
            style: const TextStyle(color: _kTextPrimary, fontFamily: 'monospace',
                fontSize: 11, height: 1.5)),
      ),
    ],
  );
}