/// С чего начать на экране списка, если его открыли быстрым действием.
enum ListEntry {
  /// Сразу вводить товар.
  add,

  /// Сразу в режим «В магазине».
  shop;

  static ListEntry? parse(Object? name) =>
      values.where((e) => e.name == name).firstOrNull;
}
