import 'dart:async';
import 'dart:math';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';
import 'package:tflite_flutter/tflite_flutter.dart';

class TimerController extends GetxController {
  var seconds = 0.obs;
  var isRunning = false.obs;
  Timer? _timer;

  void toggleTimer() {
    if (isRunning.value) {
      _timer?.cancel();
    } else {
      _timer = Timer.periodic(Duration(seconds: 1), (_) {
        seconds.value++;
      });
    }
    isRunning.value = !isRunning.value;
  }

  void resetTimer() {
    _timer?.cancel();
    seconds.value = 0;
    isRunning.value = false;
  }

  @override
  void onClose() {
    _timer?.cancel();
    super.onClose();
  }
}

class SenamController extends GetxController {
  late Interpreter? interpreter;
  List<String> labels = [];
  List<double> softmax(List<double> logits) {
    final maxLogit = logits.reduce(max);
    final exps = logits.map((x) => exp(x - maxLogit)).toList();
    final sumExps = exps.reduce((a, b) => a + b);
    return exps.map((e) => e / sumExps).toList();
  }

  CameraController? cameraController;
  List<CameraDescription> cameras = [];
  int selectedCameraIndex = 0;
  var cameraDirection = CameraLensDirection.front.obs;
  var isCameraInitialized = false.obs;

  final poseDetector = PoseDetector(
    options: PoseDetectorOptions(mode: PoseDetectionMode.stream),
  );

  var predictedLabel = 'unknown'.obs;
  var targetLabel = 'pose_senam'.obs;
  var gerakanBenar = false.obs;
  bool isDetecting = false;

  final List<List<double>> _frameBuffer = [];
  final int sequenceLength = 30;

  int frameCountBenar = 0;
  double sumConfidenceBenar = 0.0;

  void resetAkurasi() {
    frameCountBenar = 0;
    sumConfidenceBenar = 0.0;
  }

  double getAverageAkurasi() {
    if (frameCountBenar == 0) return 0.0;
    return (sumConfidenceBenar / frameCountBenar) * 100.0;
  }

  final timerController = Get.put(TimerController());

  final List<String> labelBuffer = [];
  int frameCount = 0;
  final int framePerVote = 5;

  @override
  void onInit() {
    super.onInit();
    loadUniversalModel();
  }

  @override
  void onClose() {
    cameraController?.stopImageStream();
    cameraController?.dispose();
    interpreter?.close();
    super.onClose();
  }

  Future<void> loadUniversalModel() async {
    try {
      interpreter = await Interpreter.fromAsset('assets/models/senam_cnn.tflite');
      final labelText = await rootBundle.loadString('assets/labels/labels_senam_cnn.txt');
      labels = labelText
          .split('\n')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();

      debugPrint('✅ Model universal berhasil dimuat. Total label: ${labels.length}');
      debugPrint('📐 Input shape  : ${interpreter!.getInputTensor(0).shape}');
      debugPrint('📐 Output shape : ${interpreter!.getOutputTensor(0).shape}');
      debugPrint('📦 Input type   : ${interpreter!.getInputTensor(0).type}');
      debugPrint('📦 Output type  : ${interpreter!.getOutputTensor(0).type}');
    } catch (e) {
      debugPrint('❌ Gagal memuat model: $e');
    }
  }

  Future<void> startCamera() async {
    cameras = await availableCameras();
    debugPrint("📷 Kamera ditemukan: ${cameras.length}");

    final selected = cameras.firstWhere(
      (c) => c.lensDirection == cameraDirection.value,
      orElse: () => cameras.first,
    );

    selectedCameraIndex = cameras.indexOf(selected);
    await initializeCamera(selectedCameraIndex);
  }

  Future<void> stopCamera() async {
    await cameraController?.stopImageStream();
    await cameraController?.dispose();
    cameraController = null;
    isCameraInitialized.value = false;
    predictedLabel.value = 'unknown';
    labelBuffer.clear();
    _frameBuffer.clear();
    frameCount = 0;
    debugPrint("🛑 Kamera dihentikan dan direset.");
  }

  Future<void> switchCamera() async {
    if (cameras.isEmpty) cameras = await availableCameras();
    cameraDirection.value = cameraDirection.value == CameraLensDirection.front
        ? CameraLensDirection.back
        : CameraLensDirection.front;

    await stopCamera();
    await startCamera();
  }

  Future<void> initializeCamera(int index) async {
    try {
      final selectedCamera = cameras[index];
      cameraController = CameraController(
        selectedCamera,
        ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.nv21,
      );

      await cameraController!.initialize();
      await cameraController!.startImageStream(processCameraImage);
      isCameraInitialized.value = true;
      debugPrint("📷 Kamera berhasil diinisialisasi.");
    } catch (e) {
      debugPrint('❌ Gagal inisialisasi kamera: $e');
    }
  }

  void processCameraImage(CameraImage image) async {
    if (isDetecting || interpreter == null) return;
    isDetecting = true;

    try {
      final WriteBuffer allBytes = WriteBuffer();
      for (final Plane plane in image.planes) {
        allBytes.putUint8List(plane.bytes);
      }
      final bytes = allBytes.done().buffer.asUint8List();

      final rotation = InputImageRotationValue.fromRawValue(
            cameraController!.description.sensorOrientation,
          ) ??
          InputImageRotation.rotation0deg;

      final format = InputImageFormatValue.fromRawValue(image.format.raw);
      if (format == null) {
        debugPrint("⚠️ Format kamera tidak dikenali.");
        return;
      }

      final inputImage = InputImage.fromBytes(
        bytes: bytes,
        metadata: InputImageMetadata(
          size: Size(image.width.toDouble(), image.height.toDouble()),
          rotation: rotation,
          format: format,
          bytesPerRow: image.planes[0].bytesPerRow,
        ),
      );

      final poses = await poseDetector.processImage(inputImage);
      debugPrint("📸 Jumlah pose terdeteksi: ${poses.length}");
      if (poses.isEmpty) return;

      final pose = poses.first;
      final validLandmarks = pose.landmarks.values.where((lm) => lm.likelihood > 0.4).length;
      debugPrint("✅ Landmark valid: $validLandmarks");

      if (validLandmarks < 20) {
        debugPrint("❌ Tidak cukup landmark valid, abaikan frame.");
        return;
      }

      final List<double> keypoints = [];
      final nose = pose.landmarks[PoseLandmarkType.nose];
      final double noseX = nose?.x ?? 0.0;
      final double noseY = nose?.y ?? 0.0;
      final double noseZ = nose?.z ?? 0.0;

      for (var lmType in PoseLandmarkType.values) {
        final lm = pose.landmarks[lmType];
        if (lm != null) {
          keypoints.addAll([lm.x - noseX, lm.y - noseY, lm.z - noseZ]);
        } else {
          keypoints.addAll([0.0, 0.0, 0.0]);
        }
      }

      if (keypoints.length == 99) {
        _frameBuffer.add(keypoints);
        if (_frameBuffer.length > sequenceLength) {
          _frameBuffer.removeAt(0); // Buang frame terlama
        }

        if (_frameBuffer.length == sequenceLength) {
          final input = [_frameBuffer]; // Shape: [1, 30, 99]
          final outputTensor = interpreter!.getOutputTensor(0);
          final output = List.generate(
            1,
            (_) => List.filled(outputTensor.shape[1], 0.0),
          );

          interpreter!.run(input, output);
          final scores = output[0];
          final maxValue = scores.reduce(max);
          final maxIndex = scores.indexOf(maxValue);
          final predicted = labels[maxIndex];

          debugPrint("🎯 Prediksi: $predicted | Confidence: ${maxValue.toStringAsFixed(4)}");

          if (maxValue < 0.2) {
            labelBuffer.add('unknown');
          } else {
            labelBuffer.add(predicted);
            if (predicted.toLowerCase() == targetLabel.value.toLowerCase()) {
              sumConfidenceBenar += maxValue;
              frameCountBenar++;
            }
          }

          frameCount++;

          if (frameCount >= framePerVote) {
            final counts = <String, int>{};
            for (var label in labelBuffer) {
              counts[label] = (counts[label] ?? 0) + 1;
            }
            final mostFrequent =
                counts.entries.reduce((a, b) => a.value > b.value ? a : b).key;
            predictedLabel.value = mostFrequent;

            if (mostFrequent == 'unknown') {
              gerakanBenar.value = false;
              debugPrint("🤔 Prediksi tidak yakin (unknown).");
            } else {
              gerakanBenar.value =
                  mostFrequent.toLowerCase() == targetLabel.value.toLowerCase();
              debugPrint(
                gerakanBenar.value
                    ? "✅ Benar: $mostFrequent"
                    : "❌ Salah: $mostFrequent (Target: ${targetLabel.value})",
              );
            }

            if (gerakanBenar.value && !timerController.isRunning.value) {
              timerController.toggleTimer();
              debugPrint("🕒 Timer dimulai");
            } else if (!gerakanBenar.value && timerController.isRunning.value) {
              timerController.toggleTimer();
              debugPrint("🕒 Timer dihentikan");
            }

            labelBuffer.clear();
            frameCount = 0;
          }
        }
      } else {
        debugPrint("⚠️ Panjang keypoints tidak sesuai (actual: ${keypoints.length})");
      }
    } catch (e) {
      debugPrint('❌ Error proses kamera: $e');
    } finally {
      isDetecting = false;
    }
  }
}
