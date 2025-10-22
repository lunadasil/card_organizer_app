import 'package:flutter/material.dart';
import '../models/folder.dart';
import '../repositories/folder_repository.dart';
import '../repositories/card_repository.dart';
import 'cards_screen.dart';
import '../utils/dialogs.dart';

class FoldersScreen extends StatefulWidget {
  const FoldersScreen({super.key});

  @override
  State<FoldersScreen> createState() => _FoldersScreenState();
}

class _FoldersScreenState extends State<FoldersScreen> {
  final _folderRepo = FolderRepository();
  final _cardRepo = CardRepository();
  List<Folder> _folders = [];
  Map<int, int> _counts = {};

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    final folders = await _folderRepo.getAll();
    final counts = <int, int>{};
    for (final f in folders) {
      counts[f.id!] = await _folderRepo.countCards(f.id!);
    }
    setState(() {
      _folders = folders;
      _counts = counts;
    });
  }

  Future<void> _deleteFolder(Folder f) async {
    // Optional bonus (delete folder + its cards):contentReference[oaicite:7]{index=7}
    final ok = await confirm(context, 'Delete Folder',
        'Delete "${f.name}" and all its cards? This cannot be undone.');
    if (!ok) return;
    await _folderRepo.deleteCascade(f.id!);
    await _refresh();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Suit Folders'),
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: GridView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: _folders.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2, mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: 1.05),
          itemBuilder: (_, i) {
            final f = _folders[i];
            final count = _counts[f.id!] ?? 0;
            return InkWell(
              onTap: () async {
                await Navigator.push(context, MaterialPageRoute(
                  builder: (_) => CardsScreen(folder: f),
                ));
                await _refresh();
              },
              child: Card(
                elevation: 2,
                child: Column(
                  children: [
                    Expanded(
                      child: f.previewImage == null
                          ? const Icon(Icons.folder, size: 64)
                          : Image.network(f.previewImage!, fit: BoxFit.contain),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(f.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                          Text('$count'),
                        ],
                      ),
                    ),
                    // bonus delete button (optional per brief):contentReference[oaicite:8]{index=8}:contentReference[oaicite:9]{index=9}
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => _deleteFolder(f),
                        tooltip: 'Delete folder',
                      ),
                    )
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
