import 'package:flutter/material.dart';
import 'question_bank.dart';

class QuizPage extends StatefulWidget {
  final String theme;
  final int levelIndex;

  const QuizPage({required this.theme, required this.levelIndex, super.key});

  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  List<Map<String, Object>> questions = [];
  int currentQuestionIndex = 0;
  int correctAnswers = 0;

  @override
  void initState() {
    super.initState();
    final key = '${widget.theme}-Level ${widget.levelIndex}';
    questions = List<Map<String, Object>>.from(questionBank[key]!);
    questions.shuffle();
  }

  void answerQuestion(bool isCorrect) {
    if (isCorrect) correctAnswers++;
    setState(() {
      currentQuestionIndex++;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (currentQuestionIndex >= questions.length) {
      bool passed = correctAnswers >= 7;

      return Scaffold(
        appBar: AppBar(title: const Text('Quiz Result')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(passed ? Icons.check_circle : Icons.cancel,
                  color: passed ? Colors.green : Colors.red, size: 100),
              const SizedBox(height: 20),
              Text(
                passed ? 'Great job! You passed!' : 'Oops! Try again!',
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, passed),
                child: const Text('Back to Theme'),
              ),
            ],
          ),
        ),
      );
    }

    final question = questions[currentQuestionIndex];

    return Scaffold(
      appBar: AppBar(
        title: Text('Question ${currentQuestionIndex + 1} / ${questions.length}'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(question['question'] as String,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600)),
            const SizedBox(height: 20),
            ...(question['options'] as List<String>).map((option) {
              return Container(
                margin: const EdgeInsets.symmetric(vertical: 6),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  onPressed: () => answerQuestion(option == question['answer']),
                  child: Text(option, style: const TextStyle(fontSize: 18)),
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }
}
