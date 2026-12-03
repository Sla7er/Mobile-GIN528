import 'package:flutter/material.dart';

import '../data/storage.dart';
import '../logic/rules.dart';
import '../models/item.dart';
import '../widgets/status_chip.dart';
import 'detail_screen.dart';
import 'form_screen.dart';

class ListScreen extends StatefulWidget {
  const ListScreen({super.key});

  @override
  State<ListScreen> createState() => _ListScreenState();
}

class _ListScreenState extends State<ListScreen> {
  List<Item> items = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadItems();
  }

  Future<void> loadItems() async {
    final saved = await Storage.load();
    setState(() {
      items = saved;
      loading = false;
    });
  }

  Future<void> addItem() async {
    final item = await Navigator.push<Item>(
      context,
      MaterialPageRoute(builder: (context) => const FormScreen()),
    );
    if (item == null) return; // user pressed back
    setState(() => items.add(item));
    Storage.save(items);
  }

  void updateItem(Item updated) {
    setState(() {
      final index = items.indexWhere((i) => i.id == updated.id);
      items[index] = updated;
    });
    Storage.save(items);
  }

  void deleteItem(Item item) {
    setState(() => items.removeWhere((i) => i.id == item.id));
    Storage.save(items);
  }

  void openDetail(Item item) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DetailScreen(
          item: item,
          onSave: updateItem,
          onDelete: deleteItem,
        ),
      ),
    );
  }

  Widget buildBody() {
    if (loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (items.isEmpty) {
      return const Center(child: Text('Your pantry is empty'));
    }
    final sorted = sortItems(items);
    return ListView.builder(
      itemCount: sorted.length,
      itemBuilder: (context, index) {
        final item = sorted[index];
        final days = daysLeft(item.expiry);
        return ListTile(
          title: Text(item.name),
          subtitle: Text('${item.location} · ${daysText(days)}'),
          trailing: StatusChip(status: statusFor(days)),
          onTap: () => openDetail(item),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('PocketPantry (${items.length})')),
      body: buildBody(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: addItem,
        icon: const Icon(Icons.add),
        label: const Text('Add'),
      ),
    );
  }
}
