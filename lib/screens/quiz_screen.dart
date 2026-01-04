import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../config/app_theme.dart';
import '../models/chapter.dart';
import '../models/progress.dart';
import '../providers/progress_provider.dart';
import '../services/api_service.dart';

class QuizScreen extends StatefulWidget {
  final List<QuizQuestion> questions;
  final int chapterId;
  final String userId;
  final int resumeAt;
  final List<QuizQuestionWithUserAnswer>? questionsWithHistory;

  const QuizScreen({
    super.key,
    required this.questions,
    required this.chapterId,
    required this.userId,
    this.resumeAt = 0,
    this.questionsWithHistory,
  });

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  late int _currentQuestionIndex;
  final Map<int, String> _userAnswers = {};
  final Map<int, bool> _answeredCorrectly = {};
  bool _showResult = false;

  @override
  void initState() {
    super.initState();
    _currentQuestionIndex = widget.resumeAt.clamp(0, widget.questions.length - 1);

    // Pre-populate answers from history
    if (widget.questionsWithHistory != null) {
      for (int i = 0; i < widget.questionsWithHistory!.length; i++) {
        final q = widget.questionsWithHistory![i];
        if (q.hasAnswered && q.userAnswer != null) {
          _userAnswers[i] = q.userAnswer!;
          _answeredCorrectly[i] = q.isAnswerCorrect ?? false;
        }
      }
      debugPrint('✅ Loaded ${_userAnswers.length} previous answers from history');
    }
  }

  Future<void> _saveProgress() async {
    final progressProvider = context.read<ProgressProvider>();
    final isCompleted = _currentQuestionIndex >= widget.questions.length - 1;

    await progressProvider.saveProgress(
      userId: widget.userId,
      chapterId: widget.chapterId,
      contentType: ContentType.quiz,
      quizQuestionIndex: _currentQuestionIndex,
      isCompleted: isCompleted,
    );
  }

  Future<void> _handleAnswer(String answer) async {
    final question = widget.questions[_currentQuestionIndex];
    final isCorrect = question.isCorrect(answer);

    setState(() {
      _userAnswers[_currentQuestionIndex] = answer;
      _answeredCorrectly[_currentQuestionIndex] = isCorrect;
      _showResult = true;
    });

    // Submit answer to backend
    final apiService = context.read<ApiService>();
    try {
      await apiService.submitQuizAnswer(
        userId: widget.userId,
        chapterId: widget.chapterId,
        quizQuestionId: question.id,
        userAnswer: answer,
      );
      debugPrint('✅ Answer saved to history');
    } catch (e) {
      debugPrint('❌ Failed to save answer to history: $e');
    }

    _saveProgress();
  }

  void _nextQuestion() {
    if (_currentQuestionIndex < widget.questions.length - 1) {
      setState(() {
        _currentQuestionIndex++;
        _showResult = false;
      });
      _saveProgress();
    } else {
      _showFinalResults();
    }
  }

  void _previousQuestion() {
    if (_currentQuestionIndex > 0) {
      setState(() {
        _currentQuestionIndex--;
        _showResult = _userAnswers.containsKey(_currentQuestionIndex);
      });
      _saveProgress();
    }
  }

  void _showFinalResults() {
    final correctAnswers = _answeredCorrectly.values.where((v) => v).length;
    final totalQuestions = widget.questions.length;
    final percentage = (correctAnswers / totalQuestions * 100).round();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Quiz Complete!'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: percentage >= 70
                    ? AppTheme.successGradient
                    : AppTheme.warningGradient,
              ),
              child: Center(
                child: Text(
                  '$percentage%',
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            )
                .animate(onPlay: (controller) => controller.repeat())
                .scale(duration: 1000.ms, curve: Curves.easeInOut),
            const SizedBox(height: 20),
            Text(
              'You got $correctAnswers out of $totalQuestions correct!',
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              percentage >= 70 ? 'Great job!' : 'Keep practicing!',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context); // Close dialog
              Navigator.pop(context); // Go back to chapter
            },
            child: const Text('Done'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _currentQuestionIndex = 0;
                _userAnswers.clear();
                _answeredCorrectly.clear();
                _showResult = false;
              });
            },
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final question = widget.questions[_currentQuestionIndex];
    final progress = (_currentQuestionIndex + 1) / widget.questions.length;

    return Scaffold(
      appBar: AppBar(
        title: Text('Question ${_currentQuestionIndex + 1}/${widget.questions.length}'),
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 16.0),
              child: Text(
                '${(_answeredCorrectly.values.where((v) => v).length)}/${widget.questions.length}',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: AppTheme.accentColor,
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Progress bar
          LinearProgressIndicator(
            value: progress,
            minHeight: 6,
            backgroundColor: Colors.grey.shade200,
            valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.primaryColor),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Question Card
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: AppTheme.primaryGradient,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: AppShadows.cardShadow,
                    ),
                    child: Text(
                      question.questionText,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            height: 1.4,
                          ),
                      textAlign: TextAlign.center,
                    ),
                  )
                      .animate()
                      .fadeIn()
                      .slideY(begin: -0.2, end: 0),

                  const SizedBox(height: 32),

                  // Options
                  ...question.options.entries.map((entry) {
                    final optionKey = entry.key;
                    final optionText = entry.value;
                    final isSelected = _userAnswers[_currentQuestionIndex] == optionKey;
                    final isCorrect = question.correctAnswer == optionKey;

                    Color? backgroundColor;
                    Color? borderColor;
                    Color? textColor;

                    if (_showResult) {
                      if (isCorrect) {
                        backgroundColor = AppTheme.accentColor.withOpacity(0.1);
                        borderColor = AppTheme.accentColor;
                        textColor = AppTheme.accentColor;
                      } else if (isSelected) {
                        backgroundColor = AppTheme.errorColor.withOpacity(0.1);
                        borderColor = AppTheme.errorColor;
                        textColor = AppTheme.errorColor;
                      }
                    } else if (isSelected) {
                      backgroundColor = AppTheme.primaryColor.withOpacity(0.1);
                      borderColor = AppTheme.primaryColor;
                    }

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: InkWell(
                        onTap: _showResult ? null : () => _handleAnswer(optionKey),
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: backgroundColor ?? Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: borderColor ?? Colors.grey.shade300,
                              width: 2,
                            ),
                            boxShadow: isSelected ? AppShadows.cardShadow : null,
                          ),
                          child: Row(
                            children: [
                              // Option letter
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: textColor?.withOpacity(0.2) ??
                                      AppTheme.primaryColor.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Center(
                                  child: Text(
                                    optionKey,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 18,
                                      color: textColor ?? AppTheme.primaryColor,
                                    ),
                                  ),
                                ),
                              ),

                              const SizedBox(width: 16),

                              // Option text
                              Expanded(
                                child: Text(
                                  optionText,
                                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                        color: textColor,
                                        fontWeight: isSelected ? FontWeight.w600 : null,
                                      ),
                                ),
                              ),

                              // Check/Cross icon
                              if (_showResult && (isCorrect || isSelected))
                                Icon(
                                  isCorrect ? Icons.check_circle : Icons.cancel,
                                  color: isCorrect ? AppTheme.accentColor : AppTheme.errorColor,
                                ),
                            ],
                          ),
                        ),
                      )
                          .animate()
                          .fadeIn(delay: Duration(milliseconds: 100 * question.options.keys.toList().indexOf(optionKey)))
                          .slideX(begin: 0.2, end: 0),
                    );
                  }),

                  const SizedBox(height: 24),

                  // Navigation Buttons
                  Row(
                    children: [
                      if (_currentQuestionIndex > 0)
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _previousQuestion,
                            icon: const Icon(Icons.arrow_back),
                            label: const Text('Previous'),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                      if (_currentQuestionIndex > 0) const SizedBox(width: 16),
                      Expanded(
                        flex: 2,
                        child: ElevatedButton.icon(
                          onPressed: _showResult ? _nextQuestion : null,
                          icon: Icon(
                            _currentQuestionIndex < widget.questions.length - 1
                                ? Icons.arrow_forward
                                : Icons.check_circle,
                          ),
                          label: Text(
                            _currentQuestionIndex < widget.questions.length - 1
                                ? 'Next'
                                : 'Finish',
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primaryColor,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
