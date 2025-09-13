class InterviewModel {
  final String id;
  final String title;
  final String description;
  final List<String> questions;
  final String createdBy;
  final DateTime createdAt;
  final bool isActive;

  InterviewModel({
    required this.id,
    required this.title,
    required this.description,
    required this.questions,
    required this.createdBy,
    required this.createdAt,
    this.isActive = true,
  });

  factory InterviewModel.fromMap(Map<String, dynamic> map, String id) {
    return InterviewModel(
      id: id,
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      questions: List<String>.from(map['questions'] ?? []),
      createdBy: map['createdBy'] ?? '',
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] ?? 0),
      isActive: map['isActive'] ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'questions': questions,
      'createdBy': createdBy,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'isActive': isActive,
    };
  }

  InterviewModel copyWith({
    String? id,
    String? title,
    String? description,
    List<String>? questions,
    String? createdBy,
    DateTime? createdAt,
    bool? isActive,
  }) {
    return InterviewModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      questions: questions ?? this.questions,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      isActive: isActive ?? this.isActive,
    );
  }
}