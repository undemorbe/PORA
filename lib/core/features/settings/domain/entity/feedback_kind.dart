/// Тип обращения в форме обратной связи.
enum FeedbackKind {
  problem,
  idea,
  other;

  /// Заголовок письма админам (бэкенд пересылает title+message как есть).
  String get emailTitle => switch (this) {
    FeedbackKind.problem => 'Bug report',
    FeedbackKind.idea => 'Feature idea',
    FeedbackKind.other => 'Feedback',
  };
}
