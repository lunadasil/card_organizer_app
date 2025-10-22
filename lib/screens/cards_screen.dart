import 'package:flutter/material.dart';
import '../models/folder.dart';
import '../models/card_model.dart';
import '../repositories/card_repository.dart';
import '../repositories/folder_repository.dart';
import '../utils/dialogs.dart';

class CardsScreen extends StatefulWidget {
  final Folder folder;
  const CardsScreen({super.key, required this.folder});

  @override
  State<CardsScreen> createState() => _CardsScreenState();
}

class _CardsScreenState extends State<CardsScreen> {
  final _cardsRepo = CardRepository();
  final _folderRepo = FolderRepository();
  List<CardModel> _cards = [];

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    final items = await _cardsRepo.getByFolder(widget.folder.id!);
    setState(() => _cards = items);
    await _folderRepo.updatePreviewImage(widget.folder.id!);
  }

  Future<void> _addCard() async {
    // Enforce 6-card max per folder:contentReference[oaicite:10]{index=10}
    final currentCount = await _cardsRepo.countInFolder(widget.folder.id!);
    if (currentCount >= 6) {
      await showInfo(context, 'Limit Reached', 'This folder can only hold 6 cards.');
      return;
    }

    // Pick from unassigned cards
    final deck = await _cardsRepo.getUnassigned();
    if (deck.isEmpty) {
      await showInfo(context, 'No Cards', 'No unassigned cards available.');
      return;
    }

    final selected = await showModalBottomSheet<CardModel>(
      context: context,
      builder: (_) => _CardPicker(deck: deck),
    );
    if (selected == null) return;

    await _cardsRepo.assignToFolder(selected.id!, widget.folder.id!);
    await _refresh();

    // Warn if fewer than 3 cards (soft guidance):contentReference[oaicite:11]{index=11}
    final newCount = await _cardsRepo.countInFolder(widget.folder.id!);
    if (newCount < 3) {
      await showInfo(context, 'Note', 'You need at least 3 cards in this folder.');
    }
  }

  Future<void> _remove(CardModel c) async {
    await _cardsRepo.unassign(c.id!);
    await _refresh();
  }

  Future<void> _delete(CardModel c) async {
    final ok = await confirm(context, 'Delete Card', 'Remove "${c.name}" permanently?');
    if (!ok) return;
    await _cardsRepo.deleteCard(c.id!);
    await _refresh();
  }

  @override
  Widget build(BuildContext context) {
    final title = '${widget.folder.name} (${_cards.length})';
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addCard,
        label: const Text('Add card'),
        icon: const Icon(Icons.add),
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: _cards.isEmpty
            ? const Center(child: Text('No cards yet'))
            : GridView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: _cards.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2, mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: .8),
                itemBuilder: (_, i) {
                  final c = _cards[i];
                  return Card(
                    elevation: 2,
                    child: Column(
                      children: [
                        Expanded(child: Image.network(c.imageUrl, fit: BoxFit.contain)),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                          child: Text(c.name, textAlign: TextAlign.center),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            IconButton(
                              tooltip: 'Remove from folder',
                              onPressed: () => _remove(c),
                              icon: const Icon(Icons.undo),
                            ),
                            IconButton(
                              tooltip: 'Delete permanently',
                              onPressed: () => _delete(c),
                              icon: const Icon(Icons.delete_outline),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
      ),
    );
  }
}

class _CardPicker extends StatelessWidget {
  final List<CardModel> deck;
  const _CardPicker({required this.deck});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView.separated(
        padding: const EdgeInsets.all(12),
        itemBuilder: (_, i) {
          final c = deck[i];
          return ListTile(
            leading: Image.network(c.imageUrl, width: 40, height: 40, fit: BoxFit.contain),
            title: Text(c.name),
            subtitle: Text(c.suit),
            onTap: () => Navigator.pop(context, c),
          );
        },
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemCount: deck.length,
      ),
    );
  }
}
