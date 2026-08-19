import 'package:flutter_test/flutter_test.dart';
import 'package:tunisie_permis/main.dart';

void main() {
  test('demo exams contain exactly 30 questions with three options', () {
    final questions = demoQuestions();

    expect(questions, hasLength(30));
    expect(questions.every((question) => question.options.length == 3), isTrue);
    expect(questions.every((question) => question.correct >= 0 && question.correct < 3), isTrue);
  });
}
