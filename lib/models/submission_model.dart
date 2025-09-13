class SubmissionModel {
  final String id;
  final String interviewId;
  final String candidateId;
  final String candidateName;
  final String candidateEmail;
  final List<AnswerModel> answers;
  final DateTime submittedAt;
  final SubmissionStatus status;
  final double? overallScore;
  final String? reviewerComments;
  final String? reviewedBy;
  final DateTime? reviewedAt;

  SubmissionModel({
    required this.id,
    required this.interviewId,
    required this.candidateId,
    required this.candidateName,
    required this.candidateEmail,
    required this.answers,
    required this.submittedAt,
    this.status = SubmissionStatus.submitted,
    this.overallScore,
    this.reviewerComments,
    this.reviewedBy,
    this.reviewedAt,
  });

  factory SubmissionModel.fromMap(Map<String, dynamic> map, String id) {
    return SubmissionModel(
      id: id,
      interviewId: map['interviewId'] ?? '',
      candidateId: map['candidateId'] ?? '',
      candidateName: map['candidateName'] ?? '',
      candidateEmail: map['candidateEmail'] ?? '',
      answers: List<AnswerModel>.from(
        (map['answers'] ?? []).map((x) => AnswerModel.fromMap(x)),
      ),
      submittedAt: DateTime.fromMillisecondsSinceEpoch(map['submittedAt'] ?? 0),
      status: SubmissionStatus.values.firstWhere(
        (e) => e.toString() == 'SubmissionStatus.${map['status']}',
        orElse: () => SubmissionStatus.submitted,
      ),
      overallScore: map['overallScore']?.toDouble(),
      reviewerComments: map['reviewerComments'],
      reviewedBy: map['reviewedBy'],
      reviewedAt: map['reviewedAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['reviewedAt'])
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'interviewId': interviewId,
      'candidateId': candidateId,
      'candidateName': candidateName,
      'candidateEmail': candidateEmail,
      'answers': answers.map((x) => x.toMap()).toList(),
      'submittedAt': submittedAt.millisecondsSinceEpoch,
      'status': status.toString().split('.').last,
      'overallScore': overallScore,
      'reviewerComments': reviewerComments,
      'reviewedBy': reviewedBy,
      'reviewedAt': reviewedAt?.millisecondsSinceEpoch,
    };
  }

  bool get isReviewed => status == SubmissionStatus.reviewed;
  bool get isPending => status == SubmissionStatus.submitted;
}

class AnswerModel {
  final int questionIndex;
  final String question;
  final String videoUrl;
  final double? score;
  final String? comments;

  AnswerModel({
    required this.questionIndex,
    required this.question,
    required this.videoUrl,
    this.score,
    this.comments,
  });

  factory AnswerModel.fromMap(Map<String, dynamic> map) {
    return AnswerModel(
      questionIndex: map['questionIndex'] ?? 0,
      question: map['question'] ?? '',
      videoUrl: map['videoUrl'] ?? '',
      score: map['score']?.toDouble(),
      comments: map['comments'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'questionIndex': questionIndex,
      'question': question,
      'videoUrl': videoUrl,
      'score': score,
      'comments': comments,
    };
  }

  AnswerModel copyWith({
    int? questionIndex,
    String? question,
    String? videoUrl,
    double? score,
    String? comments,
  }) {
    return AnswerModel(
      questionIndex: questionIndex ?? this.questionIndex,
      question: question ?? this.question,
      videoUrl: videoUrl ?? this.videoUrl,
      score: score ?? this.score,
      comments: comments ?? this.comments,
    );
  }
}

enum SubmissionStatus {
  submitted,
  reviewed,
}