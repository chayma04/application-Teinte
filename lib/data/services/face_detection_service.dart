import 'dart:ui';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:teinte/core/errors/app_exception.dart';

class FaceDetectionService {
  final FaceDetector _faceDetector = FaceDetector(
    options: FaceDetectorOptions(
      enableLandmarks: true,
      enableClassification: true,
      minFaceSize: 0.15,
      performanceMode: FaceDetectorMode.accurate,
    ),
  );

  /// Detect faces in an image file and return face regions
  Future<FaceDetectionResult> detectFaces({
    required String filePath,
    required int imageWidth,
    required int imageHeight,
  }) async {
    try {
      final inputImage = InputImage.fromFilePath(filePath);

      final faces = await _faceDetector.processImage(inputImage);

      if (faces.isEmpty) {
        throw const FaceDetectionException(
          message: 'No face detected. Please ensure your face is clearly visible.',
          code: 'NO_FACE',
        );
      }

      if (faces.length > 1) {
        throw const FaceDetectionException(
          message: 'Multiple faces detected. Please ensure only your face is in the frame.',
          code: 'MULTIPLE_FACES',
        );
      }

      final face = faces.first;
      final skinRegions = _extractSkinRegions(face, imageWidth, imageHeight);

      return FaceDetectionResult(
        face: face,
        boundingBox: face.boundingBox,
        skinRegions: skinRegions,
        confidence: face.trackingId?.toDouble() ?? 1.0,
      );
    } on FaceDetectionException {
      rethrow;
    } catch (e) {
      throw FaceDetectionException(
        message: 'Face detection failed: ${e.toString()}',
        code: 'DETECTION_ERROR',
        originalError: e,
      );
    }
  }

  /// Extract skin regions (cheeks, forehead, nose bridge) from face landmarks
  List<SkinRegion> _extractSkinRegions(Face face, int imgWidth, int imgHeight) {
    final regions = <SkinRegion>[];

    // Left cheek
    if (face.landmarks[FaceLandmarkType.leftCheek] != null) {
      final cheek = face.landmarks[FaceLandmarkType.leftCheek]!;
      regions.add(SkinRegion(
        type: SkinRegionType.leftCheek,
        centerX: cheek.position.x.toInt(),
        centerY: cheek.position.y.toInt(),
        radius: 25,
      ));
    }

    // Right cheek
    if (face.landmarks[FaceLandmarkType.rightCheek] != null) {
      final cheek = face.landmarks[FaceLandmarkType.rightCheek]!;
      regions.add(SkinRegion(
        type: SkinRegionType.rightCheek,
        centerX: cheek.position.x.toInt(),
        centerY: cheek.position.y.toInt(),
        radius: 25,
      ));
    }

    // Nose base
    if (face.landmarks[FaceLandmarkType.noseBase] != null) {
      final nose = face.landmarks[FaceLandmarkType.noseBase]!;
      regions.add(SkinRegion(
        type: SkinRegionType.noseBridge,
        centerX: nose.position.x.toInt(),
        centerY: nose.position.y.toInt(),
        radius: 15,
      ));
    }

    // If no landmarks detected, use center of bounding box
    if (regions.isEmpty) {
      final box = face.boundingBox;
      regions.add(SkinRegion(
        type: SkinRegionType.forehead,
        centerX: box.center.dx.toInt(),
        centerY: (box.top + (box.height * 0.3)).toInt(),
        radius: 30,
      ));
      regions.add(SkinRegion(
        type: SkinRegionType.leftCheek,
        centerX: (box.left + box.width * 0.3).toInt(),
        centerY: (box.top + box.height * 0.55).toInt(),
        radius: 25,
      ));
      regions.add(SkinRegion(
        type: SkinRegionType.rightCheek,
        centerX: (box.left + box.width * 0.7).toInt(),
        centerY: (box.top + box.height * 0.55).toInt(),
        radius: 25,
      ));
    }

    return regions;
  }

  void dispose() {
    _faceDetector.close();
  }
}

class FaceDetectionResult {
  final Face face;
  final Rect boundingBox;
  final List<SkinRegion> skinRegions;
  final double confidence;

  const FaceDetectionResult({
    required this.face,
    required this.boundingBox,
    required this.skinRegions,
    required this.confidence,
  });
}

enum SkinRegionType { forehead, leftCheek, rightCheek, noseBridge }

class SkinRegion {
  final SkinRegionType type;
  final int centerX;
  final int centerY;
  final int radius;

  const SkinRegion({
    required this.type,
    required this.centerX,
    required this.centerY,
    required this.radius,
  });
}
