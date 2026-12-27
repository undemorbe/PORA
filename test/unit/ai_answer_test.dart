import 'package:flutter_test/flutter_test.dart';
import 'package:pora/core/features/predictions_ai/data/models/ai_completion_model.dart';

AiCompletionModel parse(String content) => AiCompletionModel.fromJson({
  'choices': [
    {
      'message': {'content': content},
    },
  ],
});

void main() {
  test('an ordinary answer is kept', () {
    expect(parse(' Совет дня \n').content, 'Совет дня');
    expect(
      parse('Thinking about dinner? Try soup.').content,
      'Thinking about dinner? Try soup.',
    );
  });

  test('reasoning before the answer is removed', () {
    expect(parse('<think>\nhm\n</think>\n\nСовет').content, 'Совет');
    expect(parse('Thinking Process:\n1. Hm\n</think>\nСовет').content, 'Совет');
  });

  test('reasoning without an answer is an error', () {
    for (final content in [
      '<think>\nUser wants',
      'Thinking Process:\n1.\nAnalyze the Request:',
      '**Thinking Process:**\n\n1. Analyze',
      "Here's a thinking process that leads to the answer:\n1. Analyze",
    ]) {
      expect(() => parse(content), throwsFormatException, reason: content);
    }
  });
}
