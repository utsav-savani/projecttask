import 'package:flutter/foundation.dart';
import 'package:projecttask/models/interview_model.dart';
import 'package:projecttask/services/firestore_service.dart';

class InterviewProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();
  
  List<InterviewModel> _interviews = [];
  bool _isLoading = false;
  String? _error;
  
  List<InterviewModel> get interviews => _interviews;
  bool get isLoading => _isLoading;
  String? get error => _error;
  
  Stream<List<InterviewModel>> get interviewsStream => _firestoreService.getInterviews();
  
  Future<void> loadInterviews() async {
    _setLoading(true);
    _clearError();
    
    try {
      _firestoreService.getInterviews().listen((interviews) {
        _interviews = interviews;
        notifyListeners();
      });
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }
  
  Future<void> createInterview({
    required String title,
    required String description,
    required List<String> questions,
    required String createdBy,
  }) async {
    _setLoading(true);
    _clearError();
    
    try {
      final interview = InterviewModel(
        id: '',
        title: title,
        description: description,
        questions: questions,
        createdBy: createdBy,
        createdAt: DateTime.now(),
      );
      
      await _firestoreService.createInterview(interview);
    } catch (e) {
      _setError(e.toString());
      rethrow;
    } finally {
      _setLoading(false);
    }
  }
  
  Future<void> updateInterview(InterviewModel interview) async {
    _setLoading(true);
    _clearError();
    
    try {
      await _firestoreService.updateInterview(interview);
    } catch (e) {
      _setError(e.toString());
      rethrow;
    } finally {
      _setLoading(false);
    }
  }
  
  Future<void> deleteInterview(String interviewId) async {
    _setLoading(true);
    _clearError();
    
    try {
      await _firestoreService.deleteInterview(interviewId);
    } catch (e) {
      _setError(e.toString());
      rethrow;
    } finally {
      _setLoading(false);
    }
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