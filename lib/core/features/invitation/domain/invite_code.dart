/// Код приглашения из того, что вставил человек: сам код или вся ссылка.
/// `null` — это не код. Допускаем только URL-безопасные символы: код уходит
/// в путь запроса.
String? parseInviteCode(String input) {
  final text = input.trim();
  final last = text.split('?').first.split('/').where((p) => p.isNotEmpty);
  final code = last.isEmpty ? '' : last.last;
  return RegExp(r'^[A-Za-z0-9_=-]{4,64}$').hasMatch(code) ? code : null;
}
