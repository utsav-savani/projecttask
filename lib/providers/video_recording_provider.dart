import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:camera/camera.dart';
import 'package:video_player/video_player.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:projecttask/services/storage_service.dart';

enum RecordingState {
  idle,
  recording,
  recorded,
  uploading,
}

class VideoRecordingProvider extends ChangeNotifier {
  final StorageService _storageService = StorageService();
  
  CameraController? _cameraController;
  VideoPlayerController? _videoPlayerController;
  List<CameraDescription> _cameras = [];
  
  RecordingState _recordingState = RecordingState.idle;
  int _selectedCameraIndex = 0;
  String? _recordedVideoPath;
  String? _error;
  double _uploadProgress = 0.0;
  
  CameraController? get cameraController => _cameraController;
  VideoPlayerController? get videoPlayerController => _videoPlayerController;
  List<CameraDescription> get cameras => _cameras;
  RecordingState get recordingState => _recordingState;
  int get selectedCameraIndex => _selectedCameraIndex;
  String? get recordedVideoPath => _recordedVideoPath;
  String? get error => _error;
  double get uploadProgress => _uploadProgress;
  
  bool get isRecording => _recordingState == RecordingState.recording;
  bool get hasRecording => _recordingState == RecordingState.recorded;
  bool get isUploading => _recordingState == RecordingState.uploading;
  bool get canToggleCamera => _cameras.length > 1 && _recordingState == RecordingState.idle;
  
  Future<void> initializeCamera() async {
    try {
      _cameras = await availableCameras();
      if (_cameras.isEmpty) {
        throw Exception('No cameras available');
      }
      await _setupCamera(_selectedCameraIndex);
    } catch (e) {
      _error = 'Error initializing camera: $e';
      notifyListeners();
    }
  }
  
  Future<void> _setupCamera(int cameraIndex) async {
    if (_cameraController != null) {
      await _cameraController!.dispose();
      _cameraController = null;
    }
    
    _cameraController = CameraController(
      _cameras[cameraIndex],
      ResolutionPreset.high,
      enableAudio: true,
    );
    
    try {
      await _cameraController!.initialize();
      notifyListeners();
    } catch (e) {
      _error = 'Error setting up camera: $e';
      notifyListeners();
    }
  }
  
  Future<void> toggleCamera() async {
    if (!canToggleCamera) return;
    
    _selectedCameraIndex = (_selectedCameraIndex + 1) % _cameras.length;
    await _setupCamera(_selectedCameraIndex);
  }
  
  Future<void> startRecording() async {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return;
    }
    
    try {
      await _cameraController!.startVideoRecording();
      _recordingState = RecordingState.recording;
      notifyListeners();
    } catch (e) {
      _error = 'Error starting recording: $e';
      notifyListeners();
    }
  }
  
  Future<void> stopRecording() async {
    if (_cameraController == null || _recordingState != RecordingState.recording) {
      return;
    }
    
    try {
      final videoFile = await _cameraController!.stopVideoRecording();
      _recordedVideoPath = videoFile.path;
      _recordingState = RecordingState.recorded;
      await _initializeVideoPlayer(videoFile.path);
      notifyListeners();
    } catch (e) {
      _error = 'Error stopping recording: $e';
      _recordingState = RecordingState.idle;
      notifyListeners();
    }
  }
  
  Future<void> _initializeVideoPlayer(String path) async {
    if (_videoPlayerController != null) {
      await _videoPlayerController!.dispose();
    }
    
    _videoPlayerController = VideoPlayerController.file(File(path));
    try {
      await _videoPlayerController!.initialize();
      notifyListeners();
    } catch (e) {
      _error = 'Error initializing video player: $e';
      notifyListeners();
    }
  }
  
  Future<void> retakeVideo() async {
    if (_videoPlayerController != null) {
      await _videoPlayerController!.dispose();
      _videoPlayerController = null;
    }
    
    if (_recordedVideoPath != null) {
      try {
        await File(_recordedVideoPath!).delete();
      } catch (e) {
        // Ignore delete errors
      }
    }
    
    _recordedVideoPath = null;
    _recordingState = RecordingState.idle;
    notifyListeners();
  }
  
  Future<String?> uploadVideo({
    required String interviewId,
    required String candidateId,
    required int questionIndex,
  }) async {
    if (_recordedVideoPath == null) return null;
    
    _recordingState = RecordingState.uploading;
    _uploadProgress = 0.0;
    notifyListeners();
    
    try {
      final videoFile = File(_recordedVideoPath!);
      
      // Use the stream version to track progress
      final uploadStream = _storageService.uploadVideoWithProgress(
        videoFile: videoFile,
        interviewId: interviewId,
        candidateId: candidateId,
        questionIndex: questionIndex,
      );
      
      String? downloadUrl;
      
      await for (final snapshot in uploadStream) {
        _uploadProgress = snapshot.bytesTransferred / snapshot.totalBytes;
        notifyListeners();
        
        if (snapshot.state == TaskState.success) {
          downloadUrl = await snapshot.ref.getDownloadURL();
        }
      }
      
      _recordingState = RecordingState.idle;
      _uploadProgress = 0.0;
      notifyListeners();
      
      return downloadUrl;
    } catch (e) {
      _error = 'Error uploading video: $e';
      _recordingState = RecordingState.recorded;
      _uploadProgress = 0.0;
      notifyListeners();
      return null;
    }
  }
  
  void toggleVideoPlayback() {
    if (_videoPlayerController == null) return;
    
    if (_videoPlayerController!.value.isPlaying) {
      _videoPlayerController!.pause();
    } else {
      _videoPlayerController!.play();
    }
    notifyListeners();
  }
  
  void clearError() {
    _error = null;
    notifyListeners();
  }
  
  @override
  void dispose() {
    _cameraController?.dispose();
    _videoPlayerController?.dispose();
    super.dispose();
  }
}