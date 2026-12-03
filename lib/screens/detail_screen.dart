import 'package:flutter/material.dart';

import '../logic/rules.dart';
import '../models/item.dart';
import '../widgets/status_chip.dart';
import 'form_screen.dart';

class DetailScreen extends StatefulWidget {
  final Item item;
  final void Function(Item item) onSave;
  final void Function(Item item) onDelete;

  const DetailScreen({
    super.key,
    required this.item,
    required this.onSave,
    required this.onDelete,
  });

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  late Item item = widget.item; // our own copy, so it can change after Edit

  Future<void> edit() async {
    final updated = await Navigator.push<Item>(
      context,
      MaterialPageRoute(builder: (context) => FormScreen(item: item)),
    );
    if (updated == null) return; // user pressed back
    setState(() => item = updated);
    widget.onSave(updated);
  }

  Future<void> delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete ${item.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    widget.onDelete(item);
    if (mounted) Navigator.pop(context); // back to the list
  }

  @override
  Widget build(BuildContext context) {
    final days = daysLeft(item.expiry);
    return Scaffold(
      appBar: AppBar(
        title: Text(item.name),
        actions: [
          IconButton(icon: const Icon(Icons.edit), tooltip: 'Edit', onPressed: edit),
          IconButton(icon: const Icon(Icons.delete), tooltip: 'Delete', onPressed: delete),
        ],
      ),
      body: ListView(
        children: [
          ListTile(title: const Text('Name'), subtitle: Text(item.name)),
          ListTile(title: const Text('Expiry date'), subtitle: Text(formatDate(item.expiry))),
          ListTile(title: const Text('Days left'), subtitle: Text(daysText(days))),
          ListTile(title: const Text('Status'), trailing: StatusChip(status: statusFor(days))),
          ListTile(title: const Text('Storage location'), subtitle: Text(item.location)),
          ListTile(
            title: const Text('Barcode'),
            subtitle: Text(item.barcode.isEmpty ? '—' : item.barcode),
          ),
        ],
      ),
    );
  }
}
