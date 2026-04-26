import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/card_entity.dart';
import '../providers/card_action_provider.dart';
import 'card_form_widget.dart';

class CardItemWidget extends ConsumerWidget {
  const CardItemWidget({
    super.key,
    required this.card,
    required this.deckId,
    required this.index,
  });

  final CardEntity card;
  final String deckId;
  final int index;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          radius: 16,
          child: Text(
            '${index + 1}',
            style: const TextStyle(fontSize: 12),
          ),
        ),
        title: Text(
          card.front,
          style: const TextStyle(fontWeight: FontWeight.w600),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            card.back,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: Colors.grey.shade600),
          ),
        ),
        trailing: _CardPopupMenu(card: card, deckId: deckId),
      ),
    );
  }
}

class _CardPopupMenu extends ConsumerWidget {
  const _CardPopupMenu({required this.card, required this.deckId});
  final CardEntity card;
  final String deckId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return PopupMenuButton<_CardAction>(
      icon: const Icon(Icons.more_vert, size: 20),
      onSelected: (action) => _handleAction(context, ref, action),
      itemBuilder: (_) => const [
        PopupMenuItem(
          value: _CardAction.edit,
          child: Row(
            children: [
              Icon(Icons.edit_outlined, size: 18),
              SizedBox(width: 8),
              Text('수정'),
            ],
          ),
        ),
        PopupMenuItem(
          value: _CardAction.delete,
          child: Row(
            children: [
              Icon(Icons.delete_outline, size: 18, color: Colors.red),
              SizedBox(width: 8),
              Text('삭제', style: TextStyle(color: Colors.red)),
            ],
          ),
        ),
      ],
    );
  }

  void _handleAction(
    BuildContext context,
    WidgetRef ref,
    _CardAction action,
  ) {
    switch (action) {
      case _CardAction.edit:
        showCardForm(context, deckId: deckId, card: card);
      case _CardAction.delete:
        _confirmDelete(context, ref);
    }
  }

  void _confirmDelete(BuildContext context, WidgetRef ref) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('카드 삭제'),
        content: const Text('이 카드를 삭제할까요?\n학습 기록도 함께 삭제됩니다.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('취소'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              Navigator.of(dialogContext).pop();
              ref
                  .read(cardActionProvider.notifier)
                  .deleteCard(deckId, card.id);
            },
            child: const Text('삭제'),
          ),
        ],
      ),
    );
  }
}

enum _CardAction { edit, delete }
