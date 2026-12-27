import 'dart:async';
import 'dart:typed_data';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:teinte/data/models/analysis_result.dart';
import 'package:teinte/data/models/skin_tone_result.dart';
import 'package:teinte/data/repositories/analysis_repository.dart';
import 'package:teinte/data/services/face_detection_service.dart';
import 'package:teinte/data/services/groq_api_service.dart';
import 'package:teinte/data/services/skin_analysis_service.dart';
import 'package:teinte/data/services/skin_issue_service.dart';
import 'package:uuid/uuid.dart';

// Events
abstract class AnalysisEvent extends Equatable {
  const AnalysisEvent();

  @override
  List<Object?> get props => [];
}

class AnalysisStarted extends AnalysisEvent {
  final Uint8List imageBytes;
  final String filePath;
  final int imageWidth;
  final int imageHeight;
  final String userId;
  final String? stylePreference;
  final String? genderPresentation;

  const AnalysisStarted({
    required this.imageBytes,
    required this.filePath,
    required this.imageWidth,
    required this.imageHeight,
    required this.userId,
    this.stylePreference,
    this.genderPresentation,
  });

  @override
  List<Object?> get props => [filePath, imageWidth, imageHeight, userId];
}

class AnalysisReset extends AnalysisEvent {
  const AnalysisReset();
}

class AnalysisLoadHistory extends AnalysisEvent {
  final String userId;

  const AnalysisLoadHistory({required this.userId});

  @override
  List<Object?> get props => [userId];
}

class AnalysisDelete extends AnalysisEvent {
  final String userId;
  final String analysisId;

  const AnalysisDelete({
    required this.userId,
    required this.analysisId,
  });

  @override
  List<Object?> get props => [userId, analysisId];
}

// States
abstract class AnalysisState extends Equatable {
  const AnalysisState();

  @override
  List<Object?> get props => [];
}

class AnalysisInitial extends AnalysisState {
  const AnalysisInitial();
}

class AnalysisLoading extends AnalysisState {
  const AnalysisLoading();
}

class AnalysisDetectingFace extends AnalysisState {
  const AnalysisDetectingFace();
}

class AnalysisExtractingTone extends AnalysisState {
  const AnalysisExtractingTone();
}

class AnalysisGeneratingAdvice extends AnalysisState {
  final SkinToneResult skinTone;

  const AnalysisGeneratingAdvice({required this.skinTone});

  @override
  List<Object?> get props => [skinTone];
}

class AnalysisComplete extends AnalysisState {
  final AnalysisResult result;

  const AnalysisComplete(this.result);

  @override
  List<Object?> get props => [result];
}

class AnalysisHistoryLoaded extends AnalysisState {
  final List<AnalysisResult> analyses;

  const AnalysisHistoryLoaded(this.analyses);

  @override
  List<Object?> get props => [analyses];
}

class AnalysisError extends AnalysisState {
  final String message;
  final AnalysisState? previousState;

  const AnalysisError({required this.message, this.previousState});

  @override
  List<Object?> get props => [message, previousState];
}

class AnalysisDeleted extends AnalysisState {
  const AnalysisDeleted();
}

// BLoC
class AnalysisBloc extends Bloc<AnalysisEvent, AnalysisState> {
  final FaceDetectionService _faceDetectionService;
  final SkinAnalysisService _skinAnalysisService;
  final SkinIssueService _skinIssueService;
  final GroqApiService _groqApiService;
  final AnalysisRepository _analysisRepository;

  AnalysisBloc({
    required FaceDetectionService faceDetectionService,
    required SkinAnalysisService skinAnalysisService,
    required SkinIssueService skinIssueService,
    required GroqApiService groqApiService,
    required AnalysisRepository analysisRepository,
  })  : _faceDetectionService = faceDetectionService,
        _skinAnalysisService = skinAnalysisService,
        _skinIssueService = skinIssueService,
        _groqApiService = groqApiService,
        _analysisRepository = analysisRepository,
        super(const AnalysisInitial()) {
    on<AnalysisStarted>(_onAnalysisStarted);
    on<AnalysisReset>(_onReset);
    on<AnalysisLoadHistory>(_onLoadHistory);
    on<AnalysisDelete>(_onDelete);
  }

  @override
  Future<void> close() {
    _faceDetectionService.dispose();
    return super.close();
  }

  Future<void> _onAnalysisStarted(
      AnalysisStarted event,
      Emitter<AnalysisState> emit,
      ) async {
    try {
      // Step 1: Detect face
      emit(const AnalysisDetectingFace());
      final detectionResult = await _faceDetectionService.detectFaces(
        filePath: event.filePath,
        imageWidth: event.imageWidth,
        imageHeight: event.imageHeight,
      );

      // Step 2: Extract skin tone
      emit(const AnalysisExtractingTone());
      final skinTone = _skinAnalysisService.analyzeSkinTone(
        imageBytes: event.imageBytes,
        imageWidth: event.imageWidth,
        imageHeight: event.imageHeight,
        skinRegions: detectionResult.skinRegions,
      );

      // Step 3: Detect skin issues (v1.0 stub — returns empty)
      final skinFlags = await _skinIssueService.detectIssues(
        imageBytes: event.imageBytes,
        imageWidth: event.imageWidth,
        imageHeight: event.imageHeight,
        faceBoundingBox: [
          detectionResult.boundingBox.left.toInt(),
          detectionResult.boundingBox.top.toInt(),
          detectionResult.boundingBox.right.toInt(),
          detectionResult.boundingBox.bottom.toInt(),
        ],
      );

      // Step 4: Generate advice via LLM
      emit(AnalysisGeneratingAdvice(skinTone: skinTone));
      final advice = await _groqApiService.generateAdvice(
        undertone: skinTone.undertone.name,
        depth: skinTone.depth.name,
        season: skinTone.season.name,
        skinFlags: skinFlags,
        stylePreference: event.stylePreference,
        genderPresentation: event.genderPresentation,
      );

      // Build result
      final result = AnalysisResult(
        id: const Uuid().v4(),
        userId: event.userId,
        timestamp: DateTime.now(),
        undertone: skinTone.undertone.name,
        depth: skinTone.depth.name,
        season: skinTone.season.name,
        skinFlags: skinFlags,
        recommendedColors: _getRecommendedColors(skinTone.season),
        avoidColors: _getAvoidColors(skinTone.season),
        adviceText: advice,
      );

      // Show the result immediately; persist in the background
      emit(AnalysisComplete(result));
      unawaited(
        _analysisRepository.saveAnalysis(result).catchError((Object _) {}),
      );
    } catch (e) {
      emit(AnalysisError(
        message: e.toString(),
        previousState: state,
      ));
    }
  }

  void _onReset(AnalysisReset event, Emitter<AnalysisState> emit) {
    emit(const AnalysisInitial());
  }

  Future<void> _onLoadHistory(
      AnalysisLoadHistory event,
      Emitter<AnalysisState> emit,
      ) async {
    try {
      final analyses = await _analysisRepository.getAnalyses(event.userId);
      emit(AnalysisHistoryLoaded(analyses));
    } catch (e) {
      emit(AnalysisError(message: e.toString()));
    }
  }

  Future<void> _onDelete(
      AnalysisDelete event,
      Emitter<AnalysisState> emit,
      ) async {
    try {
      await _analysisRepository.deleteAnalysis(
        event.userId,
        event.analysisId,
      );
      emit(const AnalysisDeleted());
    } catch (e) {
      emit(AnalysisError(message: e.toString()));
    }
  }

  List<String> _getRecommendedColors(Season season) {
    switch (season) {
      case Season.spring:
        return ['coral', 'peach', 'golden yellow', 'warm red', 'navy', 'cream', 'aqua'];
      case Season.summer:
        return ['mauve', 'rose', 'lavender', 'soft blue', 'plum', 'burgundy', 'taupe'];
      case Season.autumn:
        return ['rust', 'olive', 'mustard', 'burnt orange', 'teal', 'brown', 'forest green'];
      case Season.winter:
        return ['black', 'white', 'red', 'emerald', 'royal blue', 'hot pink', 'silver'];
    }
  }

  List<String> _getAvoidColors(Season season) {
    switch (season) {
      case Season.spring:
        return ['black', 'dark purple', 'neon colors', 'muted gray'];
      case Season.summer:
        return ['orange', 'rust', 'mustard', 'warm browns'];
      case Season.autumn:
        return ['pastel pink', 'icy blue', 'bright white', 'silver'];
      case Season.winter:
        return ['camel', 'olive', 'pastels', 'warm browns'];
    }
  }
}