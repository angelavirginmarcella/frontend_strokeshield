import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_capstoness/app/modules/senam/controllers/senam_controller.dart';
import 'package:get/get.dart';
import 'package:camera/camera.dart';
import 'package:video_player/video_player.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_capstoness/app/services/api_service.dart';

class SenamView extends StatefulWidget {
  const SenamView({Key? key}) : super(key: key);

  @override
  _SenamViewState createState() => _SenamViewState();
}

class _SenamViewState extends State<SenamView> {
  final SenamController controller = Get.put(SenamController());

  late VideoPlayerController _videoController;
  bool _isVideoInitialized = false;

  int currentIndex = 0;

  // Timer related variables
  int _durationMinutes = 30; // default, akan diambil dari arguments
  int _remainingSeconds = 0;
  Timer? _timer;
  bool _isSenamActive = true;

  final List<String> gerakanNames = [
    'adu sisi kelingking',
    'adu sisi telunjuk',
    'menekan jari jari',
    'menekan pergelangan',
    'menepuk jari',
    'menepuk paha',
    'menepuk perut',
    'menepuk pinggang',
    'menepuk punggung tangan',
    'menepuk samping betis',
    'menepuk sela jari jari',
    'mengetuk lengan dan bahu',
    'silang ibu jari',
    'tepuk tangan',
  ];

  List<String> get videoPaths => gerakanNames
      .map((name) => 'assets/videos/${name.replaceAll(' ', '_')}.mp4')
      .toList();

  String capitalizeFirst(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1);
  }

  @override
  void initState() {
    super.initState();
    // Ambil durasi dari arguments (dalam menit)
    if (Get.arguments != null && Get.arguments is int) {
      _durationMinutes = Get.arguments as int;
    }
    _remainingSeconds = _durationMinutes * 60;
    _startTimer();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      controller.targetLabel.value = gerakanNames[currentIndex];
      await controller.startCamera();
      initVideo();
    });
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0 && _isSenamActive) {
        setState(() {
          _remainingSeconds--;
        });
      } else if (_remainingSeconds <= 0 && _isSenamActive) {
        _finishSenam();
      }
    });
  }

  Future<void> _saveCurrentGerakanHistory() async {
    final waktu = controller.timerController.seconds.value;
    if (waktu > 0) {
      try {
        final prefs = await SharedPreferences.getInstance();
        final userId = prefs.getString('user_id');
        if (userId != null) {
          final apiService = Get.find<ApiService>();
          await apiService.addSenamHistory(
            userId: userId,
            gerakanName: capitalizeFirst(gerakanNames[currentIndex]),
            akurasi: controller.getAverageAkurasi(),
            waktu: waktu,
          );
        }
      } catch (e) {
        debugPrint('Gagal menyimpan histori senam: $e');
      }
    }
    controller.timerController.resetTimer();
    controller.resetAkurasi();
  }

  void _finishSenam() async {
    _timer?.cancel();
    _isSenamActive = false;
    controller.stopCamera();
    _videoController.pause();
    
    // Simpan gerakan terakhir sebelum selesai
    await _saveCurrentGerakanHistory();

    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Senam Selesai'),
        content: Text(
          'Selamat! Anda telah menyelesaikan senam selama $_durationMinutes menit.\n'
          'Terus jaga kesehatan Anda!',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Get.back();
              Get.back(); // kembali ke halaman sebelumnya
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  String _formatDuration(int seconds) {
    int minutes = seconds ~/ 60;
    int secs = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  void initVideo() {
    _videoController = VideoPlayerController.asset(videoPaths[currentIndex])
      ..initialize().then((_) {
        setState(() {
          _isVideoInitialized = true;
        });
        _videoController.play();
        _videoController.setLooping(true);
      });
  }

  void changeVideo(int newIndex) async {
    if (newIndex >= 0 && newIndex < videoPaths.length) {
      // Simpan gerakan saat ini sebelum ganti
      await _saveCurrentGerakanHistory();

      setState(() {
        currentIndex = newIndex;
        _isVideoInitialized = false;
        _videoController.pause();
        _videoController.dispose();
        controller.targetLabel.value = gerakanNames[newIndex];
        initVideo();
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    controller.stopCamera();
    _videoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLast = currentIndex == videoPaths.length - 1;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black87),
          onPressed: () {
            _timer?.cancel();
            controller.stopCamera();
            Get.back();
          },
        ),
        title: Text(
          "Gerakan ${currentIndex + 1}/${gerakanNames.length}",
          style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        centerTitle: true,
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.pink.shade50,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                const Icon(Icons.timer, color: Colors.pinkAccent, size: 18),
                const SizedBox(width: 6),
                Text(
                  _formatDuration(_remainingSeconds),
                  style: const TextStyle(color: Colors.pinkAccent, fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ],
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // --- PROGRESS BAR ---
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    capitalizeFirst(gerakanNames[currentIndex]),
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Colors.black87),
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: (currentIndex + 1) / gerakanNames.length,
                      backgroundColor: Colors.grey.shade200,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.pink.shade400),
                      minHeight: 8,
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: Obx(() {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                  child: Column(
                    children: [
                      // --- VIDEO PLAYER CARD ---
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: Colors.grey.shade100, width: 2),
                          boxShadow: [
                            BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4)),
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min, // Agar tidak melebar tanpa batas
                          children: [
                            _isVideoInitialized
                                ? ClipRRect(
                                    borderRadius: BorderRadius.circular(22),
                                    child: AspectRatio(
                                      aspectRatio: 16 / 9,
                                      child: FittedBox(
                                        fit: BoxFit.cover,
                                        child: SizedBox(
                                          width: _videoController.value.size.width,
                                          height: _videoController.value.size.height,
                                          child: VideoPlayer(_videoController),
                                        ),
                                      ),
                                    ),
                                  )
                                : AspectRatio(
                                    aspectRatio: 16 / 9,
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: Colors.grey.shade50,
                                        borderRadius: BorderRadius.circular(22),
                                      ),
                                      child: const Center(child: CircularProgressIndicator(color: Colors.pinkAccent)),
                                    ),
                                  ),
                          ],
                        ),
                      ),
                      
                      const SizedBox(height: 12),

                      // --- AI CAMERA CARD ---
                      // Menggunakan Expanded agar kamera AI memakan seluruh sisa ruang layar
                      Expanded(
                        child: (!controller.isCameraInitialized.value || controller.cameraController == null)
                            ? Container(
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade50,
                                  borderRadius: BorderRadius.circular(24),
                                  border: Border.all(color: Colors.grey.shade200, width: 2),
                                ),
                                child: const Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    CircularProgressIndicator(color: Colors.pinkAccent),
                                    SizedBox(height: 16),
                                    Text('Mempersiapkan Kamera AI...', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.w500)),
                                  ],
                                ),
                              )
                            : Builder(
                                builder: (context) {
                                  return Container(
                                    width: double.infinity,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(24),
                                      border: Border.all(
                                        color: controller.predictedLabel.value != 'unknown' && controller.gerakanBenar.value 
                                            ? Colors.green.shade400 
                                            : Colors.grey.shade200, 
                                        width: 3
                                      ),
                                      boxShadow: [
                                        BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15, offset: const Offset(0, 5)),
                                      ],
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(21),
                                      child: Stack(
                                        fit: StackFit.expand,
                                        children: [
                                          CameraPreview(controller.cameraController!),
                                          
                                          // Overlay Switch Camera
                                          Positioned(
                                            top: 8,
                                            right: 8,
                                            child: GestureDetector(
                                              onTap: () => controller.switchCamera(),
                                              child: Container(
                                                padding: const EdgeInsets.all(8),
                                                decoration: BoxDecoration(
                                                  color: Colors.black.withOpacity(0.4),
                                                  shape: BoxShape.circle,
                                                ),
                                                child: const Icon(Icons.flip_camera_ios, color: Colors.white, size: 18),
                                              ),
                                            ),
                                          ),
                                          
                                          // Status Badge
                                          Positioned(
                                            bottom: 12,
                                            left: 0,
                                            right: 0,
                                            child: Center(
                                              child: AnimatedContainer(
                                                duration: const Duration(milliseconds: 300),
                                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                                decoration: BoxDecoration(
                                                  color: controller.predictedLabel.value == 'unknown' 
                                                      ? Colors.black.withOpacity(0.6)
                                                      : controller.gerakanBenar.value 
                                                          ? Colors.green.withOpacity(0.9)
                                                          : Colors.red.withOpacity(0.8),
                                                  borderRadius: BorderRadius.circular(30),
                                                ),
                                                child: Text(
                                                  controller.predictedLabel.value == 'unknown'
                                                      ? '🔍 Mendeteksi...'
                                                      : controller.gerakanBenar.value
                                                          ? '✅ Tepat! Pose: ${controller.predictedLabel.value}'
                                                          : '❌ Pose belum tepat',
                                                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                }
                              ),
                      ),
                      
                      const SizedBox(height: 12),
                      
                      // --- TOMBOL KONTROL ---
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // Previous Button
                          Container(
                            decoration: BoxDecoration(
                              color: currentIndex > 0 ? Colors.grey.shade100 : Colors.transparent,
                              shape: BoxShape.circle,
                            ),
                            child: IconButton(
                              onPressed: currentIndex > 0 ? () => changeVideo(currentIndex - 1) : null,
                              icon: Icon(Icons.arrow_back_ios, color: currentIndex > 0 ? Colors.black87 : Colors.grey.shade300),
                            ),
                          ),
                          
                          // Action Button (Next/Selesai)
                          Expanded(
                            child: GestureDetector(
                              onTap: () {
                                if (isLast) {
                                  _finishSenam();
                                } else {
                                  changeVideo(currentIndex + 1);
                                }
                              },
                              child: Container(
                                margin: const EdgeInsets.only(left: 20),
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [Colors.pinkAccent, Colors.pink.shade400],
                                  ),
                                  borderRadius: BorderRadius.circular(30),
                                  boxShadow: [
                                    BoxShadow(color: Colors.pink.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 4)),
                                  ],
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  isLast ? 'Selesai Senam' : 'Gerakan Selanjutnya',
                                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                    ],
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}