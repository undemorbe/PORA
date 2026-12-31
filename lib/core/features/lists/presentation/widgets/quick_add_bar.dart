import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:pora/core/internal/extensions/l10n_extension.dart';
import 'package:pora/core/internal/theme/constant/additional_constants.dart';
import 'package:pora/core/internal/theme/context_colors.dart';

/// Строка добавления внизу списка. После отправки клавиатура остаётся —
/// товары вводят подряд.
class QuickAddBar extends StatefulWidget {
  const QuickAddBar({
    super.key,
    required this.onSubmit,
    this.autofocus = false,
  });

  /// Возвращает текст, который нужно оставить в поле (то, что не добавилось).
  final Future<String> Function(String input) onSubmit;

  /// Открыть клавиатуру сразу.
  final bool autofocus;

  @override
  State<QuickAddBar> createState() => _QuickAddBarState();
}

class _QuickAddBarState extends State<QuickAddBar> {
  final _controller = TextEditingController();
  final _focus = FocusNode();
  bool _busy = false;

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final input = _controller.text.trim();
    if (input.isEmpty || _busy) {
      _focus.requestFocus();
      return;
    }
    setState(() => _busy = true);
    _controller.clear();
    _focus.requestFocus();
    var rest = input;
    try {
      rest = await widget.onSubmit(input);
    } finally {
      if (mounted) {
        // Пока шёл запрос, могли начать вводить следующий товар.
        if (rest.isNotEmpty) {
          final typed = _controller.text.trim();
          _controller.text = typed.isEmpty ? rest : '$rest, $typed';
          _controller.selection = TextSelection.collapsed(
            offset: _controller.text.length,
          );
        }
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        PoraSpacing.lg,
        PoraSpacing.sm,
        PoraSpacing.lg,
        PoraSpacing.sm,
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              focusNode: _focus,
              autofocus: widget.autofocus,
              maxLength: 500,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              // Не закрывать клавиатуру по «Готово».
              onEditingComplete: () {},
              // Иначе клавиатура всплывёт снова при возврате с другого экрана.
              onTapOutside: (_) => _focus.unfocus(),
              onSubmitted: (_) => _submit(),
              decoration: InputDecoration(
                hintText: context.l10n.quickAddHint,
                counterText: '',
              ),
            ),
          ),
          const SizedBox(width: PoraSpacing.sm),
          TextFieldTapRegion(
            child: SizedBox.square(
              dimension: 52,
              child: IconButton.filled(
                onPressed: _submit,
                tooltip: context.l10n.listAdd,
                style: IconButton.styleFrom(
                  backgroundColor: c.primary,
                  foregroundColor: c.onPrimary,
                  shape: const RoundedRectangleBorder(
                    borderRadius: PoraRadii.input,
                  ),
                ),
                icon: _busy
                    ? SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: c.onPrimary,
                        ),
                      )
                    : const Icon(PhosphorIconsBold.plus, size: 22),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
