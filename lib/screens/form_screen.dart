import 'package:flutter/material.dart';

import '../data/barcode_api.dart';
import '../logic/rules.dart';
import '../models/item.dart';

// Used for both Add (item == null) and Edit (item != null)
class FormScreen extends StatefulWidget {
  final Item? item;

  const FormScreen({super.key, this.item});

  @override
  State<FormScreen> createState() => _FormScreenState();
}

class _FormScreenState extends State<FormScreen> {
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final barcodeController = TextEditingController();
  DateTime? expiry;
  String location = storageLocations.first;
  bool looking = false; // true while the barcode lookup is running
  bool showDateError = false;

  bool get isEditing => widget.item != null;

  @override
  void initState() {
    super.initState();
    // Edit mode: start with the item's current values
    if (isEditing) {
      nameController.text = widget.item!.name;
      barcodeController.text = widget.item!.barcode;
      expiry = widget.item!.expiry;
      location = widget.item!.location;
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    barcodeController.dispose();
    super.dispose();
  }

  Future<void> pickDate() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: expiry ?? today,
      // When adding, no past dates. When editing, allow old dates.
      firstDate: isEditing ? DateTime(2000) : today,
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        expiry = picked;
        showDateError = false;
      });
    }
  }

  void showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> lookUp() async {
    final barcode = barcodeController.text.trim();
    if (barcode.isEmpty) {
      showMessage('Enter a barcode first');
      return;
    }
    setState(() => looking = true);
    try {
      final name = await fetchProductName(barcode);
      if (!mounted) return;
      if (name == null) {
        showMessage('Product not found');
      } else {
        // keep the 40 character limit
        nameController.text = name.length > 40 ? name.substring(0, 40) : name;
      }
    } catch (e) {
      if (!mounted) return;
      showMessage('No connection, try again');
    } finally {
      if (mounted) setState(() => looking = false);
    }
  }

  void save() {
    final nameOk = formKey.currentState!.validate();
    if (expiry == null) {
      setState(() => showDateError = true);
    }
    if (!nameOk || expiry == null) return;

    final item = Item(
      // keep the same id when editing, new id when adding
      id: widget.item?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      name: nameController.text.trim(),
      expiry: expiry!,
      location: location,
      barcode: barcodeController.text.trim(),
    );
    Navigator.pop(context, item);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? 'Edit item' : 'Add item')),
      body: Form(
        key: formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: nameController,
              maxLength: 40,
              decoration: const InputDecoration(labelText: 'Name'),
              validator: (value) {
                final text = value?.trim() ?? '';
                if (text.isEmpty) return 'Name is required';
                if (text.length > 40) return 'Max 40 characters';
                return null;
              },
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(
                    expiry == null ? 'No expiry date' : 'Expiry: ${formatDate(expiry!)}',
                  ),
                ),
                OutlinedButton(onPressed: pickDate, child: const Text('Pick date')),
              ],
            ),
            if (showDateError)
              const Text('Pick an expiry date', style: TextStyle(color: Colors.red)),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: location,
              decoration: const InputDecoration(labelText: 'Storage location'),
              items: storageLocations
                  .map((loc) => DropdownMenuItem(value: loc, child: Text(loc)))
                  .toList(),
              onChanged: (value) => setState(() => location = value!),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: barcodeController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Barcode (optional)'),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: looking ? null : lookUp, // null = disabled
                  child: looking
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Look up'),
                ),
              ],
            ),
            const SizedBox(height: 24),
            FilledButton(onPressed: save, child: const Text('Save')),
          ],
        ),
      ),
    );
  }
}
