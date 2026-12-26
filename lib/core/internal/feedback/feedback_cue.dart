/// Что произошло: у каждого события свой звук и своя вибрация.
enum FeedbackCue {
  tap,
  check,
  uncheck,
  add,
  remove,
  success,
  failure;

  String get asset => 'assets/sounds/$name.wav';
}
