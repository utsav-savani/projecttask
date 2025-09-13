import 'package:flutter/foundation.dart';
import 'package:projecttask/models/submission_model.dart';
import 'package:projecttask/models/user_model.dart';
import 'package:projecttask/services/firestore_service.dart';

class SubmissionProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();
  
  SubmissionModel? _currentSubmission;
  List<AnswerModel> _answers = [];
  bool _isLoading = false;
  String? _error;
  
  // Review-specific state
  List<double?> _scores = [];
  List<String> _comments = [];
  String _overallComments = '';
  bool _hasChanges = false;
  
  SubmissionModel? get currentSubmission => _currentSubmission;
  List<AnswerModel> get answers => _answers;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get hasChanges => _hasChanges;
  String get overallComments => _overallComments;
  
  Stream<List<SubmissionModel>> getSubmissionsByInterview(String interviewId) {
    return _firestoreService.getSubmissionsByInterview(interviewId);
  }
  
  Stream<List<SubmissionModel>> getSubmissionsByCandidate(String candidateId) {
    return _firestoreService.getSubmissionsByCandidate(candidateId);
  }
  
  Stream<List<SubmissionModel>> getAllSubmissions() {
    return _firestoreService.getAllSubmissions();
  }
  
  Future<void> loadSubmission(String interviewId, String candidateId) async {
    _setLoading(true);
    _clearError();
    
    try {
      _currentSubmission = await _firestoreService.getExistingSubmission(
        interviewId,
        candidateId,
      );
      
      if (_currentSubmission != null) {
        _answers = List.from(_currentSubmission!.answers);
      }
      
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }
  
  void initializeAnswers(List<String> questions) {
    _answers = questions.asMap().entries.map((entry) {
      return AnswerModel(
        questionIndex: entry.key,
        question: entry.value,
        videoUrl: '',
      );
    }).toList();
    notifyListeners();
  }
  
  void updateAnswer(int index, String videoUrl) {
    if (index < _answers.length) {
      _answers[index] = _answers[index].copyWith(videoUrl: videoUrl);
      notifyListeners();
    }
  }
  
  Future<void> saveDraft({
    required String interviewId,
    required UserModel user,
  }) async {
    _setLoading(true);
    _clearError();
    
    try {
      if (_currentSubmission != null) {
        final updatedSubmission = SubmissionModel(
          id: _currentSubmission!.id,
          interviewId: interviewId,
          candidateId: user.uid,
          candidateName: user.name,
          candidateEmail: user.email,
          answers: _answers,
          submittedAt: _currentSubmission!.submittedAt,
          status: _currentSubmission!.status,
        );
        await _firestoreService.updateSubmission(updatedSubmission);
        _currentSubmission = updatedSubmission;
      } else {
        final submission = SubmissionModel(
          id: '',
          interviewId: interviewId,
          candidateId: user.uid,
          candidateName: user.name,
          candidateEmail: user.email,
          answers: _answers,
          submittedAt: DateTime.now(),
        );
        final id = await _firestoreService.createSubmission(submission);
        _currentSubmission = SubmissionModel(
          id: id,
          interviewId: interviewId,
          candidateId: user.uid,
          candidateName: user.name,
          candidateEmail: user.email,
          answers: _answers,
          submittedAt: DateTime.now(),
        );
      }
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
      rethrow;
    } finally {
      _setLoading(false);
    }
  }
  
  Future<void> submitInterview() async {
    if (_currentSubmission == null) return;
    
    _setLoading(true);
    _clearError();
    
    try {
      final updatedSubmission = SubmissionModel(
        id: _currentSubmission!.id,
        interviewId: _currentSubmission!.interviewId,
        candidateId: _currentSubmission!.candidateId,
        candidateName: _currentSubmission!.candidateName,
        candidateEmail: _currentSubmission!.candidateEmail,
        answers: _answers,
        submittedAt: _currentSubmission!.submittedAt,
        status: SubmissionStatus.submitted,
      );
      
      await _firestoreService.updateSubmission(updatedSubmission);
      _currentSubmission = updatedSubmission;
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
      rethrow;
    } finally {
      _setLoading(false);
    }
  }
  
  // Review methods
  void initializeReview(SubmissionModel submission) {
    _currentSubmission = submission;
    _answers = List.from(submission.answers);
    _scores = submission.answers.map((a) => a.score).toList();
    _comments = submission.answers.map((a) => a.comments ?? '').toList();
    _overallComments = submission.reviewerComments ?? '';
    _hasChanges = false;
    notifyListeners();
  }
  
  void updateScore(int questionIndex, double? score) {
    if (questionIndex < _scores.length) {
      _scores[questionIndex] = score;
      _answers[questionIndex] = _answers[questionIndex].copyWith(score: score);
      _hasChanges = true;
      notifyListeners();
    }
  }
  
  void updateComment(int questionIndex, String comment) {
    if (questionIndex < _comments.length) {
      _comments[questionIndex] = comment;
      _answers[questionIndex] = _answers[questionIndex].copyWith(comments: comment);
      _hasChanges = true;
      notifyListeners();
    }
  }
  
  void updateOverallComments(String comments) {
    _overallComments = comments;
    _hasChanges = true;
    notifyListeners();
  }
  
  Future<void> saveReview(String reviewerId) async {
    if (_currentSubmission == null) return;
    
    _setLoading(true);
    _clearError();
    
    try {
      final validScores = _scores.where((s) => s != null).cast<double>().toList();
      final overallScore = validScores.isNotEmpty
          ? validScores.reduce((a, b) => a + b) / validScores.length
          : null;
      
      final updatedSubmission = SubmissionModel(
        id: _currentSubmission!.id,
        interviewId: _currentSubmission!.interviewId,
        candidateId: _currentSubmission!.candidateId,
        candidateName: _currentSubmission!.candidateName,
        candidateEmail: _currentSubmission!.candidateEmail,
        answers: _answers,
        submittedAt: _currentSubmission!.submittedAt,
        status: SubmissionStatus.reviewed,
        overallScore: overallScore,
        reviewerComments: _overallComments.trim().isEmpty ? null : _overallComments.trim(),
        reviewedBy: reviewerId,
        reviewedAt: DateTime.now(),
      );
      
      await _firestoreService.updateSubmission(updatedSubmission);
      _currentSubmission = updatedSubmission;
      _hasChanges = false;
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
      rethrow;
    } finally {
      _setLoading(false);
    }
  }
  
  bool get canSubmit {
    return _answers.every((answer) => answer.videoUrl.isNotEmpty);
  }
  
  int get completedAnswersCount {
    return _answers.where((answer) => answer.videoUrl.isNotEmpty).length;
  }
  
  double get progress {
    if (_answers.isEmpty) return 0.0;
    return completedAnswersCount / _answers.length;
  }
  
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }
  
  void _setError(String error) {
    _error = error;
    notifyListeners();
  }
  
  void _clearError() {
    _error = null;
  }
  
  void clearError() {
    _clearError();
    notifyListeners();
  }
}