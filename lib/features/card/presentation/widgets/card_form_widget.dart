import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/card_entity.dart';
import '../providers/card_action_provider.dart';

Future<void> showCardForm(
  BuildContext context, {
  required String deckId,
  CardEntity? card,
}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (_) => CardFormWidget(deckId: deckId, card: card),
  );
}

class CardFormWidget extends ConsumerStatefulWidget {
  const CardFormWidget({super.key, required this.deckId, this.card});
  final String deckId;
  final CardEntity? card;

  @override
  ConsumerState<CardFormWidget> createState() => _CardFormWidgetState();
}

class _CardFormWidgetState extends ConsumerState<CardFormWidget> {
  late final TextEditingController _frontController;
  late final TextEditingController _backController;

  bool get _isEditMode => widget.card != null;

  @override
  void initState() {
    super.initState();
    _frontController = TextEditingController(text: widget.card?.front ?? '');
    _backController = TextEditingController(text: widget.card?.back ?? '');
  }

  @override
  void dispose() {
    _frontController.dispose();
    _backController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AsyncValue<void>>(cardActionProvider, (prev, next) {
      if (prev?.isLoading == true && next is AsyncData) {
        Navigator.of(context).pop();
        return;
      }
      if (next is AsyncError) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.error.toString()),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    });

    final isLoading = ref.watch(cardActionProvider).isLoading;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            _isEditMode ? '카드 수정' : '새 카드 추가',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _frontController,
            decoration: const InputDecoration(
              labelText: '앞면 *',
              hintText: '질문 또는 단어',
              border: OutlineInputBorder(),
              filled: true,
            ),
            maxLines: 3,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _backController,
            decoration: const InputDecoration(
              labelText: '뒷면 *',
              hintText: '답변 또는 뜻',
              border: OutlineInputBorder(),
              filled: true,
            ),
            maxLines: 3,
            textInputAction: TextInputAction.done,
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: isLoading ? null : _submit,
            child: isLoading
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(_isEditMode ? '저장' : '추가'),
          ),
        ],
      ),
    );
  }

  void _submit() {
    final front = _frontController.text.trim();
    final back = _backController.text.trim();
    if (front.isEmpty || back.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('앞면과 뒷면을 모두 입력해주세요')),
      );
      return;
    }
    if (_isEditMode) {
      ref
          .read(cardActionProvider.notifier)
          .updateCard(widget.deckId, widget.card!.id, front, back);
    } else {
      ref.read(cardActionProvider.notifier).createCard(widget.deckId, front, back);
    }
  }
}
