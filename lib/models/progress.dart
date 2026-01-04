enum ContentType {
  video,
  quiz;

  String toJson() => name;

  static ContentType fromJson(String json) {
    return ContentType.values.firstWhere(
      (e) => e.name == json,
      orElse: () => ContentType.video,
    );
  }
}

class Progress {
  final int id;
  final String userId;
  final int chapterId;
  final ContentType contentType;
  final int? videoTimestamp;
  final int? quizQuestionIndex;
  final bool isCompleted;
  final DateTime lastUpdated;

  Progress({
    required this.id,
    required this.userId,
    required this.chapterId,
    required this.contentType,
    this.videoTimestamp,
    this.quizQuestionIndex,
    required this.isCompleted,
    required this.lastUpdated,
  });

  factory Progress.fromJson(Map<String, dynamic> json) {
    return Progress(
      id: json['id'] as int,
      userId: json['user_id'] as String,
      chapterId: json['chapter_id'] as int,
      contentType: ContentType.fromJson(json['content_type'] as String),
      videoTimestamp: json['video_timestamp'] as int?,
      quizQuestionIndex: json['quiz_question_index'] as int?,
      isCompleted: json['is_completed'] as bool? ?? false,
      lastUpdated: DateTime.parse(json['last_updated'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'chapter_id': chapterId,
      'content_type': contentType.toJson(),
      if (videoTimestamp != null) 'video_timestamp': videoTimestamp,
      if (quizQuestionIndex != null) 'quiz_question_index': quizQuestionIndex,
      'is_completed': isCompleted,
    };
  }
}

class UserProgressSummary {
  final bool hasProgress;
  final int? lastChapterId;
  final String? lastContentType;
  final int? lastVideoTime;
  final int? lastQuizQuestion;
  final String? chapterTitle;
  final DateTime? lastUpdated;

  UserProgressSummary({
    required this.hasProgress,
    this.lastChapterId,
    this.lastContentType,
    this.lastVideoTime,
    this.lastQuizQuestion,
    this.chapterTitle,
    this.lastUpdated,
  });

  factory UserProgressSummary.fromJson(Map<String, dynamic> json) {
    return UserProgressSummary(
      hasProgress: json['has_progress'] as bool? ?? false,
      lastChapterId: json['last_chapter_id'] as int?,
      lastContentType: json['last_content_type'] as String?,
      lastVideoTime: json['last_video_time'] as int?,
      lastQuizQuestion: json['last_quiz_question'] as int?,
      chapterTitle: json['chapter_title'] as String?,
      lastUpdated: json['last_updated'] != null
          ? DateTime.parse(json['last_updated'] as String)
          : null,
    );
  }

  ContentType? get contentType {
    if (lastContentType == null) return null;
    return ContentType.fromJson(lastContentType!);
  }
}
