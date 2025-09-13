import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:uuid/uuid.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final Uuid _uuid = const Uuid();

  Future<String> uploadVideo({
    required File videoFile,
    required String interviewId,
    required String candidateId,
    required int questionIndex,
  }) async {
    try {
      final fileName = '${_uuid.v4()}_q${questionIndex}_${DateTime.now().millisecondsSinceEpoch}.mp4';
      final path = 'videos/$interviewId/$candidateId/$fileName';
      
      final ref = _storage.ref().child(path);
      
      final metadata = SettableMetadata(
        contentType: 'video/mp4',
        customMetadata: {
          'interviewId': interviewId,
          'candidateId': candidateId,
          'questionIndex': questionIndex.toString(),
        },
      );

      final uploadTask = ref.putFile(videoFile, metadata);
      
      // Monitor upload progress if needed
      // uploadTask.snapshotEvents.listen((TaskSnapshot snapshot) {
      //   final progress = snapshot.bytesTransferred / snapshot.totalBytes;
      //   // Handle progress updates
      // });

      final snapshot = await uploadTask;
      final downloadUrl = await snapshot.ref.getDownloadURL();
      
      return downloadUrl;
    } catch (e) {
      throw Exception('Failed to upload video: $e');
    }
  }

  Future<void> deleteVideo(String videoUrl) async {
    try {
      final ref = _storage.refFromURL(videoUrl);
      await ref.delete();
    } catch (e) {
      throw Exception('Failed to delete video: $e');
    }
  }

  Future<String> getVideoUrl(String path) async {
    try {
      final ref = _storage.ref().child(path);
      return await ref.getDownloadURL();
    } catch (e) {
      throw Exception('Failed to get video URL: $e');
    }
  }

  Stream<TaskSnapshot> uploadVideoWithProgress({
    required File videoFile,
    required String interviewId,
    required String candidateId,
    required int questionIndex,
  }) {
    final fileName = '${_uuid.v4()}_q${questionIndex}_${DateTime.now().millisecondsSinceEpoch}.mp4';
    final path = 'videos/$interviewId/$candidateId/$fileName';
    
    final ref = _storage.ref().child(path);
    
    final metadata = SettableMetadata(
      contentType: 'video/mp4',
      customMetadata: {
        'interviewId': interviewId,
        'candidateId': candidateId,
        'questionIndex': questionIndex.toString(),
      },
    );

    final uploadTask = ref.putFile(videoFile, metadata);
    return uploadTask.snapshotEvents;
  }
}