import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../deck/presentation/providers/deck_providers.dart';
import '../providers/card_action_provider.dart';
import '../providers/card_providers.dart';
import '../widgets/card_form_widget.dart';
import '../widgets/card_item_widget.dart';

class CardListPage extends ConsumerWidget {
  const CardListPage({super.key, required this.deckId});
  final String deckId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen<AsyncValue<void>>(cardActionProvider, (_, state) {
      if (state is AsyncError) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(state.error.toString()),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    });

    final deckTitle = ref
            .watch(decksProvider)
            .valueOrNull
            ?.where((d) => d.id == deckId)
            .firstOrNull
            ?.title ??
        '...';

    final cardsAsync = ref.watch(cardsProvider(deckId));

    return Scaffold(
      appBar: AppBar(
        title: Text(deckTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.play_arrow_rounded),
            tooltip: '학습 시작',
            onPressed: () => context.push('/decks/$deckId/study'),
          ),
        ],
      ),
      body: cardsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Colors.red),
              const SizedBox(height: 12),
              Text(e.toString()),
            ],
          ),
        ),
        data: (cards) => cards.isEmpty
            ? _EmptyState(
                onAddTap: () => showCardForm(context, deckId: deckId),
              )
            : ListView.builder(
                padding: const EdgeInsets.symmetric(vertical: 8),
                itemCount: cards.length,
                itemBuilder: (_, i) => CardItemWidget(
                  card: cards[i],
                  deckId: deckId,
                  index: i,
                ),
              ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => showCardForm(context, deckId: deckId),
        tooltip: '카드 추가',
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onAddTap});
  final VoidCallback onAddTap;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.style_outlined,
            size: 72,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 16),
          Text(
            '카드가 없습니다',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Colors.grey.shade600,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            '아래 + 버튼을 눌러 첫 번째 카드를 추가해보세요',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.grey.shade500,
                ),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: onAddTap,
            icon: const Icon(Icons.add),
            label: const Text('카드 추가'),
          ),
        ],
      ),
    );
  }
}
