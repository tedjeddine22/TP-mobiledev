import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:flutter_background_service_android/flutter_background_service_android.dart';
import 'package:just_audio/just_audio.dart';

Future<void> initializeService() async {
  final service = FlutterBackgroundService();
  await service.configure(
    androidConfiguration: AndroidConfiguration(
      onStart: onStart,
      autoStart: false,
      isForegroundMode: true,
      notificationChannelId: 'tp3_audio_channel',
      initialNotificationTitle: '🎵 Audio Player',
      initialNotificationContent: 'Prêt...',
      foregroundServiceNotificationId: 888,
    ),
    iosConfiguration: IosConfiguration(
      autoStart: false,
      onForeground: onStart,
    ),
  );
}

@pragma('vm:entry-point')
void onStart(ServiceInstance service) async {
  log('SERVICE DÉMARRÉ: ${DateTime.now()}');
  final player = AudioPlayer();

  if (service is AndroidServiceInstance) {
    service.setForegroundNotificationInfo(
      title: "🎵 Audio Player",
      content: "Chargement...",
    );
  }

  try {
    await player.setAsset('sounds/music.mp3');
    await player.play();

    player.positionStream.listen((position) {
      final duration = player.duration ?? Duration.zero;
      final pos = position.inSeconds;
      final dur = duration.inSeconds;
      final min = (pos ~/ 60).toString().padLeft(2, '0');
      final sec = (pos % 60).toString().padLeft(2, '0');
      final durMin = (dur ~/ 60).toString().padLeft(2, '0');
      final durSec = (dur % 60).toString().padLeft(2, '0');

      if (service is AndroidServiceInstance) {
        service.setForegroundNotificationInfo(
          title: "🎵 music.mp3",
          content: "$min:$sec / $durMin:$durSec",
        );
      }
    });

    service.on('pause').listen((_) => player.pause());
    service.on('play').listen((_) => player.play());
  } catch (e) {
    log('Erreur: $e');
  }

  service.on('stop').listen((_) async {
    await player.stop();
    await player.dispose();
    service.stopSelf();
  });
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeService();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1DB954),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const AudioPage(),
    );
  }
}

class AudioPage extends StatefulWidget {
  const AudioPage({super.key});

  @override
  State<AudioPage> createState() => _AudioPageState();
}

class _AudioPageState extends State<AudioPage>
    with SingleTickerProviderStateMixin {
  bool isServiceRunning = false;
  bool isPlaying = false;
  late AudioPlayer _player;
  late AnimationController _animController;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;

  @override
  void initState() {
    super.initState();
    _player = AudioPlayer();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadAudio());
  }

  Future<void> _loadAudio() async {
    try {
      await _player.setAsset('sounds/music.mp3');
      _player.durationStream.listen((d) {
        if (d != null && mounted) setState(() => _duration = d);
      });
      _player.positionStream.listen((p) {
        if (mounted) setState(() => _position = p);
      });
      _player.playingStream.listen((playing) {
        if (mounted) {
          setState(() => isPlaying = playing);
          playing ? _animController.repeat() : _animController.stop();
        }
      });
    } catch (e) {
      log('Erreur: $e');
    }
  }

  Future<void> sound() async {
    isPlaying ? await _player.pause() : await _player.play();
  }

  void startService() async {
    await FlutterBackgroundService().startService();
    setState(() => isServiceRunning = true);
  }

  void stopService() {
    FlutterBackgroundService().invoke('stop');
    setState(() => isServiceRunning = false);
  }

  String _fmt(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  void dispose() {
    _player.dispose();
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: const Text("TP3 — Audio Player",
            style: TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            RotationTransition(
              turns: _animController,
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [Color(0xFF1DB954), Color(0xFF191414)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF1DB954).withOpacity(0.4),
                      blurRadius: 30,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: const Icon(Icons.music_note,
                    size: 90, color: Colors.white),
              ),
            ),
            const SizedBox(height: 30),
            const Text("music.mp3",
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            const Text("TP3 Audio",
                style: TextStyle(color: Colors.grey, fontSize: 15)),
            const SizedBox(height: 20),
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: const Color(0xFF1DB954),
                inactiveTrackColor: Colors.grey[800],
                thumbColor: Colors.white,
                trackHeight: 4,
                thumbShape:
                    const RoundSliderThumbShape(enabledThumbRadius: 6),
              ),
              child: Slider(
                value: _duration.inSeconds > 0
                    ? _position.inSeconds
                        .clamp(0, _duration.inSeconds)
                        .toDouble()
                    : 0,
                min: 0,
                max: _duration.inSeconds > 0
                    ? _duration.inSeconds.toDouble()
                    : 1,
                onChanged: (v) =>
                    _player.seek(Duration(seconds: v.toInt())),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(_fmt(_position),
                      style: const TextStyle(color: Colors.grey)),
                  Text(_fmt(_duration),
                      style: const TextStyle(color: Colors.grey)),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  onPressed: () => _player.seek(Duration.zero),
                  icon: const Icon(Icons.skip_previous,
                      color: Colors.white, size: 40),
                ),
                const SizedBox(width: 20),
                GestureDetector(
                  onTap: sound,
                  child: Container(
                    width: 70,
                    height: 70,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0xFF1DB954),
                    ),
                    child: Icon(
                      isPlaying ? Icons.pause : Icons.play_arrow,
                      color: Colors.white,
                      size: 40,
                    ),
                  ),
                ),
                const SizedBox(width: 20),
                IconButton(
                  onPressed: () => _player
                      .seek(_duration - const Duration(seconds: 1)),
                  icon: const Icon(Icons.skip_next,
                      color: Colors.white, size: 40),
                ),
              ],
            ),
            const SizedBox(height: 30),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF282828),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Background Service",
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold)),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: isServiceRunning
                              ? const Color(0xFF1DB954)
                              : Colors.grey[700],
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          isServiceRunning ? "Actif" : "Arrêté",
                          style: const TextStyle(
                              color: Colors.white, fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed:
                              isServiceRunning ? null : startService,
                          icon: const Icon(Icons.play_circle),
                          label: const Text("Démarrer"),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF1DB954),
                            foregroundColor: Colors.white,
                            disabledBackgroundColor: Colors.grey[700],
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed:
                              isServiceRunning ? stopService : null,
                          icon: const Icon(Icons.stop_circle),
                          label: const Text("Arrêter"),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            foregroundColor: Colors.white,
                            disabledBackgroundColor: Colors.grey[700],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}