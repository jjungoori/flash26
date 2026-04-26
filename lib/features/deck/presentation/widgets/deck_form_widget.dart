import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/deck_entity.dart';
import '../providers/deck_action_provider.dart';

Future<void> showDeckForm(BuildContext context, {DeckEntity? deck}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (_) => DeckFormWidget(deck: deck),
  );
}

class DeckFormWidget extends ConsumerStatefulWidget {
  const DeckFormWidget({super.key, this.deck});
  final DeckEntity? deck;

  @override
  ConsumerState<DeckFormWidget> createState() => _DeckFormWidgetState();
}

class _DeckFormWidgetState extends ConsumerState<DeckFormWidget> {
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;

  bool get _isEditMode => widget.deck != null;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.deck?.title ?? '');
    _descriptionController =
        TextEditingController(text: widget.deck?.description ?? '');
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AsyncValue<void>>(deckActionProvider, (prev, next) {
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

    final isLoading = ref.watch(deckActionProvider).isLoading;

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
            _isEditMode ? '덱 수정' : '새 덱 만들기',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _titleController,
            decoration: const InputDecoration(
              labelText: '덱 이름 *',
              hintText: '최대 50자',
              border: OutlineInputBorder(),
              filled: true,
            ),
            maxLength: 50,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _descriptionController,
            decoration: const InputDecoration(
              labelText: '설명',
              hintText: '선택 사항',
              border: OutlineInputBorder(),
              filled: true,
            ),
            maxLength: 200,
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
                : Text(_isEditMode ? '저장' : '만들기'),
          ),
        ],
      ),
    );
  }

  void _submit() {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('덱 이름을 입력해주세요')),
      );
      return;
    }

    if (_isEditMode) {
      ref.read(deckActionProvider.notifier).updateDeck(
            widget.deck!.id,
            title,
            _descriptionController.text.trim(),
          );
    } else {
      ref.read(deckActionProvider.notifier).createDeck(
            title,
            _descriptionController.text.trim(),
          );
    }
  }
}
