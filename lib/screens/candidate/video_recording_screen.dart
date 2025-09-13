import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:camera/camera.dart';
import 'package:video_player/video_player.dart';
import 'package:projecttask/providers/video_recording_provider.dart';

class VideoRecordingScreen extends StatefulWidget {
  final String question;
  final int questionIndex;
  final String interviewId;
  final String candidateId;

  const VideoRecordingScreen({
    super.key,
    required this.question,
    required this.questionIndex,
    required this.interviewId,
    required this.candidateId,
  });

  @override
  State<VideoRecordingScreen> createState() => _VideoRecordingScreenState();
}

class _VideoRecordingScreenState extends State<VideoRecordingScreen> {
  @override
  void initState() {
    super.initState();
    // Initialize camera when screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<VideoRecordingProvider>().initializeCamera();
    });
  }

  @override
  void dispose() {
    // Provider will handle disposal of controllers
    super.dispose();
  }

  Future<void> _uploadVideo() async {
    final provider = context.read<VideoRecordingProvider>();
    final downloadUrl = await provider.uploadVideo(
      interviewId: widget.interviewId,
      candidateId: widget.candidateId,
      questionIndex: widget.questionIndex,
    );

    if (downloadUrl != null && mounted) {
      Navigator.pop(context, downloadUrl);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<VideoRecordingProvider>(
      builder: (context, provider, child) {
        if (provider.isUploading) {
          return Scaffold(
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(
                    'Uploading video... ${(provider.uploadProgress * 100).toStringAsFixed(0)}%',
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(value: provider.uploadProgress),
                  const SizedBox(height: 8),
                  Text(
                    'Please don\'t close the app',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: Text('Question ${widget.questionIndex + 1}'),
            backgroundColor: Colors.black,
            foregroundColor: Colors.white,
          ),
          backgroundColor: Colors.black,
          body: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                color: Colors.grey[900],
                child: Text(
                  widget.question,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              Expanded(
                child: provider.hasRecording 
                    ? _buildVideoPreview(provider) 
                    : _buildCameraPreview(provider),
              ),
              Container(
                padding: const EdgeInsets.all(24),
                color: Colors.grey[900],
                child: _buildControls(provider),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCameraPreview(VideoRecordingProvider provider) {
    if (provider.cameraController == null || 
        !provider.cameraController!.value.isInitialized) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    return Stack(
      children: [
        Center(
          child: AspectRatio(
            aspectRatio: provider.cameraController!.value.aspectRatio,
            child: CameraPreview(provider.cameraController!),
          ),
        ),
        if (provider.canToggleCamera)
          Positioned(
            top: 16,
            right: 16,
            child: FloatingActionButton(
              mini: true,
              onPressed: provider.toggleCamera,
              backgroundColor: Colors.black54,
              child: const Icon(Icons.flip_camera_ios, color: Colors.white),
            ),
          ),
        if (provider.isRecording)
          const Positioned(
            top: 16,
            left: 16,
            child: Row(
              children: [
                Icon(Icons.circle, color: Colors.red, size: 16),
                SizedBox(width: 8),
                Text(
                  'Recording...',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildVideoPreview(VideoRecordingProvider provider) {
    if (provider.videoPlayerController == null || 
        !provider.videoPlayerController!.value.isInitialized) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    return Stack(
      children: [
        Center(
          child: AspectRatio(
            aspectRatio: provider.videoPlayerController!.value.aspectRatio,
            child: VideoPlayer(provider.videoPlayerController!),
          ),
        ),
        Center(
          child: FloatingActionButton(
            onPressed: provider.toggleVideoPlayback,
            backgroundColor: Colors.black54,
            child: Icon(
              provider.videoPlayerController!.value.isPlaying 
                  ? Icons.pause 
                  : Icons.play_arrow,
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildControls(VideoRecordingProvider provider) {
    if (provider.hasRecording) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          ElevatedButton.icon(
            onPressed: provider.retakeVideo,
            icon: const Icon(Icons.refresh),
            label: const Text('Retake'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.grey[700],
              foregroundColor: Colors.white,
            ),
          ),
          ElevatedButton.icon(
            onPressed: _uploadVideo,
            icon: const Icon(Icons.check),
            label: const Text('Use This Video'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        GestureDetector(
          onTap: provider.isRecording 
              ? provider.stopRecording 
              : provider.startRecording,
          child: Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 4),
              color: provider.isRecording ? Colors.red : Colors.transparent,
            ),
            child: provider.isRecording
                ? const Icon(Icons.stop, color: Colors.white, size: 32)
                : const Icon(Icons.videocam, color: Colors.white, size: 32),
          ),
        ),
      ],
    );
  }
}