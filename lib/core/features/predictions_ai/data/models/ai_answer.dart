/// Конец рассуждений: модель иногда теряет открывающий тег.
final _reasoningEnd = RegExp(
  '</(?:think|thinking|thought|reasoning)>',
  caseSensitive: false,
);

/// Рассуждения, после которых ответа уже нет.
final _reasoningStart = RegExp(
  '^(?:<(?:think|thinking|thought|reasoning)>|'
  r"[\s*#_]*(?:here['’]s (?:a|my|the) )?"
  r'(?:thinking|thought|reasoning) process\b[^\n:]{0,80}:)',
  caseSensitive: false,
);

/// Убирает рассуждения, которые модель написала прямо в ответе.
/// Пустая строка — ответа нет: до него модель не дошла.
/// Сервер делает то же самое; здесь это нужно запросам со своим ключом.
String cleanAnswer(String content) {
  final answer = content.split(_reasoningEnd).last.trim();
  return _reasoningStart.hasMatch(answer) ? '' : answer;
}
