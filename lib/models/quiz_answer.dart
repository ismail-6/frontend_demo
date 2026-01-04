class QuizAnswer {
  final int id;
  final String userId;
  final int chapterId;
  final int quizQuestionId;
  final String userAnswer;
  final bool isCorrect;
  final DateTime answeredAt;

  QuizAnswer({
    required this.id,
    required this.userId,
    required this.chapterId,
    required this.quizQuestionId,
    required this.userAnswer,
    required this.isCorrect,
    required this.answeredAt,
  });

  factory QuizAnswer.fromJson(Map<String, dynamic> json) {
    return QuizAnswer(
      id: json['id'] as int,
      userId: json['user_id'] as String,
      chapterId: json['chapter_id'] as int,
      quizQuestionId: json['quiz_question_id'] as int,
      userAnswer: json['user_answer'] as String,
      isCorrect: json['is_correct'] as bool,
      answeredAt: DateTime.parse(json['answered_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'chapter_id': chapterId,
      'quiz_question_id': quizQuestionId,
      'user_answer': userAnswer,
      'is_correct': isCorrect,
      'answered_at': answeredAt.toIso8601String(),
    };
  }
}

class QuizAnswerWithDetails extends QuizAnswer {
  final String questionText;
  final String correctAnswer;
  final String optionA;
  final String optionB;
  final String optionC;
  final String optionD;

  QuizAnswerWithDetails({
    required super.id,
    required super.userId,
    required super.chapterId,
    required super.quizQuestionId,
    required super.userAnswer,
    required super.isCorrect,
    required super.answeredAt,
    required this.questionText,
    required this.correctAnswer,
    required this.optionA,
    required this.optionB,
    required this.optionC,
    required this.optionD,
  });

  factory QuizAnswerWithDetails.fromJson(Map<String, dynamic> json) {
    return QuizAnswerWithDetails(
      id: json['id'] as int,
      userId: json['user_id'] as String,
      chapterId: json['chapter_id'] as int,
      quizQuestionId: json['quiz_question_id'] as int,
      userAnswer: json['user_answer'] as String,
      isCorrect: json['is_correct'] as bool,
      answeredAt: DateTime.parse(json['answered_at'] as String),
      questionText: json['question_text'] as String,
      correctAnswer: json['correct_answer'] as String,
      optionA: json['option_a'] as String,
      optionB: json['option_b'] as String,
      optionC: json['option_c'] as String,
      optionD: json['option_d'] as String,
    );
  }
}

class QuizHistorySummary {
  final int chapterId;
  final String chapterTitle;
  final int totalAnswered;
  final int totalCorrect;
  final int totalWrong;
  final double percentage;

  QuizHistorySummary({
    required this.chapterId,
    required this.chapterTitle,
    required this.totalAnswered,
    required this.totalCorrect,
    required this.totalWrong,
    required this.percentage,
  });

  factory QuizHistorySummary.fromJson(Map<String, dynamic> json) {
    return QuizHistorySummary(
      chapterId: json['chapter_id'] as int,
      chapterTitle: json['chapter_title'] as String,
      totalAnswered: json['total_answered'] as int,
      totalCorrect: json['total_correct'] as int,
      totalWrong: json['total_wrong'] as int,
      percentage: (json['percentage'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'chapter_id': chapterId,
      'chapter_title': chapterTitle,
      'total_answered': totalAnswered,
      'total_correct': totalCorrect,
      'total_wrong': totalWrong,
      'percentage': percentage,
    };
  }
}
