import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:projecttask/models/interview_model.dart';
import 'package:projecttask/models/submission_model.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<String> createInterview(InterviewModel interview) async {
    try {
      final doc = await _firestore.collection('interviews').add(interview.toMap());
      return doc.id;
    } catch (e) {
      throw Exception('Failed to create interview: $e');
    }
  }

  Stream<List<InterviewModel>> getInterviews() {
    return _firestore
        .collection('interviews')
        .where('isActive', isEqualTo: true)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return InterviewModel.fromMap(doc.data(), doc.id);
      }).toList();
    });
  }

  Future<InterviewModel?> getInterview(String interviewId) async {
    try {
      final doc = await _firestore.collection('interviews').doc(interviewId).get();
      if (doc.exists) {
        return InterviewModel.fromMap(doc.data()!, doc.id);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get interview: $e');
    }
  }

  Future<void> updateInterview(InterviewModel interview) async {
    try {
      await _firestore
          .collection('interviews')
          .doc(interview.id)
          .update(interview.toMap());
    } catch (e) {
      throw Exception('Failed to update interview: $e');
    }
  }

  Future<void> deleteInterview(String interviewId) async {
    try {
      await _firestore.collection('interviews').doc(interviewId).update({
        'isActive': false,
      });
    } catch (e) {
      throw Exception('Failed to delete interview: $e');
    }
  }

  Future<String> createSubmission(SubmissionModel submission) async {
    try {
      final doc = await _firestore.collection('submissions').add(submission.toMap());
      return doc.id;
    } catch (e) {
      throw Exception('Failed to create submission: $e');
    }
  }

  Stream<List<SubmissionModel>> getSubmissionsByInterview(String interviewId) {
    return _firestore
        .collection('submissions')
        .where('interviewId', isEqualTo: interviewId)
        .orderBy('submittedAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return SubmissionModel.fromMap(doc.data(), doc.id);
      }).toList();
    });
  }

  Stream<List<SubmissionModel>> getSubmissionsByCandidate(String candidateId) {
    return _firestore
        .collection('submissions')
        .where('candidateId', isEqualTo: candidateId)
        .orderBy('submittedAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return SubmissionModel.fromMap(doc.data(), doc.id);
      }).toList();
    });
  }

  Future<SubmissionModel?> getSubmission(String submissionId) async {
    try {
      final doc = await _firestore.collection('submissions').doc(submissionId).get();
      if (doc.exists) {
        return SubmissionModel.fromMap(doc.data()!, doc.id);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get submission: $e');
    }
  }

  Future<void> updateSubmission(SubmissionModel submission) async {
    try {
      await _firestore
          .collection('submissions')
          .doc(submission.id)
          .update(submission.toMap());
    } catch (e) {
      throw Exception('Failed to update submission: $e');
    }
  }

  Future<SubmissionModel?> getExistingSubmission(String interviewId, String candidateId) async {
    try {
      final query = await _firestore
          .collection('submissions')
          .where('interviewId', isEqualTo: interviewId)
          .where('candidateId', isEqualTo: candidateId)
          .limit(1)
          .get();

      if (query.docs.isNotEmpty) {
        return SubmissionModel.fromMap(query.docs.first.data(), query.docs.first.id);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to check existing submission: $e');
    }
  }

  Stream<List<SubmissionModel>> getAllSubmissions() {
    return _firestore
        .collection('submissions')
        .orderBy('submittedAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return SubmissionModel.fromMap(doc.data(), doc.id);
      }).toList();
    });
  }
}