class Chapter {
  final int id;
  final String title;
  final String description;
  final int orderIndex;
  final DateTime createdAt;
  final Video? video;
  final List<QuizQuestion>? quizQuestions;

  Chapter({
    required this.id,
    required this.title,
    required this.description,
    required this.orderIndex,
    required this.createdAt,
    this.video,
    this.quizQuestions,
  });

  factory Chapter.fromJson(Map<String, dynamic> json) {
    return Chapter(
      id: json['id'] as int,
      title: json['title'] as String,
      description: json['description'] as String,
      orderIndex: json['order_index'] as int,
      createdAt: DateTime.parse(json['created_at'] as String),
      video: json['video'] != null ? Video.fromJson(json['video']) : null,
      quizQuestions: json['quiz_questions'] != null
          ? (json['quiz_questions'] as List)
              .map((q) => QuizQuestion.fromJson(q))
              .toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'order_index': orderIndex,
      'created_at': createdAt.toIso8601String(),
      if (video != null) 'video': video!.toJson(),
      if (quizQuestions != null)
        'quiz_questions': quizQuestions!.map((q) => q.toJson()).toList(),
    };
  }
}

class Video {
  final int id;
  final int chapterId;
  final String title;
  final String videoUrl;
  final int durationSeconds;
  final DateTime createdAt;

  Video({
    required this.id,
    required this.chapterId,
    required this.title,
    required this.videoUrl,
    required this.durationSeconds,
    required this.createdAt,
  });

  factory Video.fromJson(Map<String, dynamic> json) {
    return Video(
      id: json['id'] as int,
      chapterId: json['chapter_id'] as int,
      title: json['title'] as String,
      videoUrl: json['video_url'] as String,
      durationSeconds: json['duration_seconds'] as int,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'chapter_id': chapterId,
      'title': title,
      'video_url': videoUrl,
      'duration_seconds': durationSeconds,
      'created_at': createdAt.toIso8601String(),
    };
  }

  String get formattedDuration {
    final minutes = durationSeconds ~/ 60;
    final seconds = durationSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
}

class QuizQuestion {
  final int id;
  final int chapterId;
  final String questionText;
  final String optionA;
  final String optionB;
  final String optionC;
  final String optionD;
  final String correctAnswer;
  final int orderIndex;

  QuizQuestion({
    required this.id,
    required this.chapterId,
    required this.questionText,
    required this.optionA,
    required this.optionB,
    required this.optionC,
    required this.optionD,
    required this.correctAnswer,
    required this.orderIndex,
  });

  factory QuizQuestion.fromJson(Map<String, dynamic> json) {
    return QuizQuestion(
      id: json['id'] as int,
      chapterId: json['chapter_id'] as int,
      questionText: json['question_text'] as String,
      optionA: json['option_a'] as String,
      optionB: json['option_b'] as String,
      optionC: json['option_c'] as String,
      optionD: json['option_d'] as String,
      correctAnswer: json['correct_answer'] as String,
      orderIndex: json['order_index'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'chapter_id': chapterId,
      'question_text': questionText,
      'option_a': optionA,
      'option_b': optionB,
      'option_c': optionC,
      'option_d': optionD,
      'correct_answer': correctAnswer,
      'order_index': orderIndex,
    };
  }

  Map<String, String> get options {
    return {
      'A': optionA,
      'B': optionB,
      'C': optionC,
      'D': optionD,
    };
  }

  bool isCorrect(String answer) {
    return answer.toUpperCase() == correctAnswer.toUpperCase();
  }
}

class QuizQuestionWithUserAnswer extends QuizQuestion {
  final bool hasAnswered;
  final String? userAnswer;
  final bool? isAnswerCorrect;
  final DateTime? answeredAt;
  final String? correctAnswerRevealed;
  final int timesAttempted;

  QuizQuestionWithUserAnswer({
    required super.id,
    required super.chapterId,
    required super.questionText,
    required super.optionA,
    required super.optionB,
    required super.optionC,
    required super.optionD,
    required super.correctAnswer,
    required super.orderIndex,
    required this.hasAnswered,
    this.userAnswer,
    this.isAnswerCorrect,
    this.answeredAt,
    this.correctAnswerRevealed,
    this.timesAttempted = 0,
  });

  factory QuizQuestionWithUserAnswer.fromJson(Map<String, dynamic> json) {
    return QuizQuestionWithUserAnswer(
      id: json['id'] as int,
      chapterId: json['chapter_id'] as int,
      questionText: json['question_text'] as String,
      optionA: json['option_a'] as String,
      optionB: json['option_b'] as String,
      optionC: json['option_c'] as String,
      optionD: json['option_d'] as String,
      correctAnswer: json['correct_answer'] as String? ?? '',
      orderIndex: json['order_index'] as int,
      hasAnswered: json['has_answered'] as bool? ?? false,
      userAnswer: json['user_answer'] as String?,
      isAnswerCorrect: json['is_correct'] as bool?,
      answeredAt: json['answered_at'] != null
          ? DateTime.parse(json['answered_at'] as String)
          : null,
      correctAnswerRevealed: json['correct_answer'] as String?,
      timesAttempted: json['times_attempted'] as int? ?? 0,
    );
  }

  @override
  Map<String, dynamic> toJson() {
    final json = super.toJson();
    json.addAll({
      'has_answered': hasAnswered,
      'user_answer': userAnswer,
      'is_correct': isAnswerCorrect,
      'answered_at': answeredAt?.toIso8601String(),
      'times_attempted': timesAttempted,
    });
    return json;
  }
}

class ChapterQuizWithProgress {
  final int chapterId;
  final String chapterTitle;
  final int totalQuestions;
  final int questionsAnswered;
  final int correctAnswers;
  final List<QuizQuestionWithUserAnswer> questions;

  ChapterQuizWithProgress({
    required this.chapterId,
    required this.chapterTitle,
    required this.totalQuestions,
    required this.questionsAnswered,
    required this.correctAnswers,
    required this.questions,
  });

  factory ChapterQuizWithProgress.fromJson(Map<String, dynamic> json) {
    return ChapterQuizWithProgress(
      chapterId: json['chapter_id'] as int,
      chapterTitle: json['chapter_title'] as String,
      totalQuestions: json['total_questions'] as int,
      questionsAnswered: json['questions_answered'] as int,
      correctAnswers: json['correct_answers'] as int,
      questions: (json['questions'] as List)
          .map((q) => QuizQuestionWithUserAnswer.fromJson(q))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'chapter_id': chapterId,
      'chapter_title': chapterTitle,
      'total_questions': totalQuestions,
      'questions_answered': questionsAnswered,
      'correct_answers': correctAnswers,
      'questions': questions.map((q) => q.toJson()).toList(),
    };
  }

  double get percentage {
    if (totalQuestions == 0) return 0;
    return (correctAnswers / totalQuestions) * 100;
  }
}
