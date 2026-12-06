import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'models/swing_direction.dart';
import 'services/swing_detector.dart';
import 'services/audio_manager.dart';
import 'ui/theme.dart';
import 'ui/widgets/direction_card.dart';
import 'ui/widgets/motion_dashboard.dart';
import 'ui/widgets/phone_diagram_widget.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);
  runApp(const ChoirHandBellApp());

  if (!kIsWeb) {
    try {
      await WakelockPlus.enable();
    } catch (e) {
      debugPrint('Wakelock enable exception: $e');
    }
  }
}

class ChoirHandBellApp extends StatelessWidget {
  const ChoirHandBellApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Choir Hand Bell',
      debugShowCheckedModeBanner: false,
      theme: HandbellTheme.darkTheme,
      home: const HandbellHomePage(),
    );
  }
}

class HandbellHomePage extends StatefulWidget {
  const HandbellHomePage({super.key});

  @override
  State<HandbellHomePage> createState() => _HandbellHomePageState();
}

class _HandbellHomePageState extends State<HandbellHomePage> {
  final AudioManager _audioManager = AudioManager();
  late final SwingDetector _swingDetector;

  MotionData? _currentMotion;
  SwingTriggerEvent? _lastTrigger;
  bool _isSensorAvailable = false;

  @override
  void initState() {
    super.initState();
    _swingDetector = SwingDetector(
      activationThresh: 15.0,
      minSwingPeak: 20.0,
      hardSwingPeak: 100.0,
      stopRatio: 0.70,
    );

    _initAppServices();
  }

  Future<void> _initAppServices() async {
    await _audioManager.init();

    _swingDetector.onSwingTriggered = _handleSwingTriggered;
    _swingDetector.onMotionUpdated = (motion) {
      if (mounted) {
        setState(() {
          _currentMotion = motion;
          if (motion.magnitude > 0.1 && !_isSensorAvailable) {
            _isSensorAvailable = true;
          }
        });
      }
    };

    _swingDetector.startListening();
  }

  Future<void> _handleEnableWebMotionAndAudio() async {
    // 1. Request iOS / Web Motion Permissions synchronously FIRST on user tap
    await _swingDetector.requestWebMotionPermission();

    // 2. Unlock Web Audio Context and pre-warm player pool on user tap
    await _audioManager.unlockWebAudio();

    // 3. Enable screen Wakelock safely on user tap
    try {
      await WakelockPlus.enable();
    } catch (e) {
      debugPrint('Wakelock enable on gesture exception: $e');
    }

    if (mounted) {
      setState(() {
        _isSensorAvailable = true;
      });
    }
  }

  void _handleSwingTriggered(SwingTriggerEvent event) {
    // Play sound sample
    _audioManager.triggerSwingSound(event.direction, event.intensity);

    if (mounted) {
      setState(() {
        _lastTrigger = event;
      });
    }
  }

  void _showSettingsDialog() {
    double tempActivation = _swingDetector.activationThresh;
    double tempMinPeak = _swingDetector.minSwingPeak;
    double tempStopRatio = _swingDetector.stopRatio;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: HandbellTheme.cardSurfaceBlue,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: HandbellTheme.cardBorderBlue),
              ),
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.tune_rounded, color: HandbellTheme.goldAccent),
                      const SizedBox(width: 8),
                      const Text('Motion Sensitivity', style: TextStyle(color: Colors.white, fontSize: 18)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: HandbellTheme.goldAccent.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: HandbellTheme.goldAccent.withValues(alpha: 0.4)),
                    ),
                    child: const Text(
                      'App Version: v1.0.3 (Build 2026.12.05)',
                      style: TextStyle(
                        fontSize: 11,
                        color: HandbellTheme.goldAccent,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Activation Threshold (m/s²)',
                        style: TextStyle(fontSize: 12, color: Colors.white70)),
                    Slider(
                      value: tempActivation,
                      min: 5.0,
                      max: 40.0,
                      divisions: 35,
                      activeColor: HandbellTheme.goldAccent,
                      label: tempActivation.toStringAsFixed(1),
                      onChanged: (val) {
                        setDialogState(() => tempActivation = val);
                      },
                    ),
                    const SizedBox(height: 8),

                    const Text('Minimum Swing Peak (m/s²)',
                        style: TextStyle(fontSize: 12, color: Colors.white70)),
                    Slider(
                      value: tempMinPeak,
                      min: 10.0,
                      max: 60.0,
                      divisions: 50,
                      activeColor: HandbellTheme.goldAccent,
                      label: tempMinPeak.toStringAsFixed(1),
                      onChanged: (val) {
                        setDialogState(() => tempMinPeak = val);
                      },
                    ),
                    const SizedBox(height: 8),

                    const Text('Braking Stop Ratio',
                        style: TextStyle(fontSize: 12, color: Colors.white70)),
                    Slider(
                      value: tempStopRatio,
                      min: 0.40,
                      max: 0.90,
                      divisions: 50,
                      activeColor: HandbellTheme.goldAccent,
                      label: tempStopRatio.toStringAsFixed(2),
                      onChanged: (val) {
                        setDialogState(() => tempStopRatio = val);
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel', style: TextStyle(color: Colors.white54)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: HandbellTheme.goldAccent,
                    foregroundColor: Colors.black,
                  ),
                  onPressed: () {
                    setState(() {
                      _swingDetector.activationThresh = tempActivation;
                      _swingDetector.minSwingPeak = tempMinPeak;
                      _swingDetector.stopRatio = tempStopRatio;
                    });
                    Navigator.pop(context);
                  },
                  child: const Text('Save Settings', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  void dispose() {
    _swingDetector.dispose();
    _audioManager.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Choir Hand Bell',
          style: HandbellTheme.scriptHeaderStyle,
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(6.0),
          child: Container(
            height: 6.0,
            color: HandbellTheme.goldAccent,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.tune_rounded, color: Color(0xFF111111)),
            tooltip: 'Sensitivity Settings & Version Info',
            onPressed: _showSettingsDialog,
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Top Activate Motion & Sound Gate Button (Disappears when enabled)
              if (kIsWeb && !_isSensorAvailable) ...[
                Padding(
                  padding: const EdgeInsets.only(left: 20.0, right: 20.0, top: 12.0, bottom: 4.0),
                  child: ElevatedButton.icon(
                    onPressed: _handleEnableWebMotionAndAudio,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: HandbellTheme.goldAccent,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    icon: const Icon(Icons.touch_app_rounded, size: 22),
                    label: const Text(
                      'ACTIVATE MOTION & SOUND (TAP HERE)',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 12),

              // 1. Side Swing Dropdown
              DirectionCard(
                direction: SwingDirection.side,
                selectedNote: _audioManager.sideNote,
                onNoteChanged: (newNote) {
                  if (newNote != null) {
                    setState(() {
                      _audioManager.setNoteForDirection(SwingDirection.side, newNote);
                    });
                  }
                },
                onTestPressed: () => _audioManager.testNoteSound(_audioManager.sideNote),
              ),

              // 2. Forward Swing Dropdown
              DirectionCard(
                direction: SwingDirection.forward,
                selectedNote: _audioManager.forwardNote,
                onNoteChanged: (newNote) {
                  if (newNote != null) {
                    setState(() {
                      _audioManager.setNoteForDirection(SwingDirection.forward, newNote);
                    });
                  }
                },
                onTestPressed: () => _audioManager.testNoteSound(_audioManager.forwardNote),
              ),

              // 3. Backward Swing Dropdown
              DirectionCard(
                direction: SwingDirection.backward,
                selectedNote: _audioManager.backwardNote,
                onNoteChanged: (newNote) {
                  if (newNote != null) {
                    setState(() {
                      _audioManager.setNoteForDirection(SwingDirection.backward, newNote);
                    });
                  }
                },
                onTestPressed: () => _audioManager.testNoteSound(_audioManager.backwardNote),
              ),

              // Helper Script Instruction Banner
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
                child: Text(
                  'Rapid ring works on side to side. Swing strength effects volume.',
                  textAlign: TextAlign.center,
                  style: HandbellTheme.scriptInstructionStyle,
                ),
              ),

              // 4. Parchment Phone Directions Diagram
              const PhoneDiagramWidget(),

              // 5. Compact Motion Dashboard at Bottom with Web Gate & On-Screen Audio Logs
              MotionDashboard(
                motionData: _currentMotion,
                lastTrigger: _lastTrigger,
                isSensorActive: _isSensorAvailable || _swingDetector.isListening,
                statusMessage: _swingDetector.sensorStatusMessage,
                audioLogs: _audioManager.getAudioLogs(),
                onEnableWebMotion: _handleEnableWebMotionAndAudio,
              ),

              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
