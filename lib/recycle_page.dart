import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RecyclePage extends StatefulWidget {
  const RecyclePage({super.key});

  @override
  State<RecyclePage> createState() => _RecyclePageState();
}

class _RecyclePageState extends State<RecyclePage> {
  static const String _prefsKey = 'ewaste_items';
  Map<String, int> _selectedItems = {};

  @override
  void initState() {
    super.initState();
    _loadSelectedItems();
  }

  // ================= LOAD =================
  Future<void> _loadSelectedItems() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_prefsKey);

    if (raw != null) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map) {
          setState(() {
            _selectedItems = decoded.map(
              (k, v) => MapEntry(k.toString(), v is int ? v : 0),
            );
          });
        }
      } catch (_) {
        setState(() => _selectedItems = {});
      }
    }
  }

  // ================= SAVE =================
  Future<void> _saveSelectedItems() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsKey, jsonEncode(_selectedItems));
  }

  // ================= POPUP EDIT =================
  void _showEditDialog(String key) {
    final controller = TextEditingController(
      text: _selectedItems[key]?.toString() ?? "1",
    );

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Edit $key"),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: "Quantity"),
        ),
        actions: [
          TextButton(
            onPressed: () {
              // Hapus item
              setState(() {
                _selectedItems.remove(key);
              });
              _saveSelectedItems();
              Navigator.pop(context);
            },
            child: const Text("Delete", style: TextStyle(color: Colors.red)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              final val = int.tryParse(controller.text);
              if (val == null || val <= 0) {
                // hapus jika angka tidak valid atau <= 0
                setState(() => _selectedItems.remove(key));
              } else {
                setState(() => _selectedItems[key] = val);
              }
              _saveSelectedItems();
              Navigator.pop(context);
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  // ================= POPUP SUCCESS =================
  void _showSuccessPopup() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Success!"),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView(
            shrinkWrap: true,
            children: _selectedItems.entries
                .map((e) => Text("${e.key} x${e.value}"))
                .toList(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = _selectedItems.entries.where((e) => e.value > 0).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Recycle E-waste"),
        backgroundColor: Colors.green,
      ),
      body: items.isEmpty
          ? const Center(child: Text("No e-waste selected"))
          : Column(
              children: [
                const SizedBox(height: 20),
                // ================= CARD =================
                SizedBox(
                  height: MediaQuery.of(context).size.height * 0.5,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Card(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      elevation: 3,
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Selected E-waste",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Expanded(
                              child: ListView(
                                children: items
                                    .map(
                                      (item) => ListTile(
                                        contentPadding: EdgeInsets.zero,
                                        leading: const Icon(
                                          Icons.recycling,
                                          color: Colors.green,
                                        ),
                                        title: Text(item.key),
                                        subtitle: Text(
                                          "Quantity: ${item.value}",
                                        ),
                                        trailing: GestureDetector(
                                          onTap: () =>
                                              _showEditDialog(item.key),
                                          child: const Icon(
                                            Icons.edit,
                                            color: Colors.grey,
                                          ),
                                        ),
                                      ),
                                    )
                                    .toList(),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                // ================= CONFIRM BUTTON =================
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _selectedItems.isEmpty
                          ? null
                          : () => _showSuccessPopup(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      child: const Text(
                        "Confirm",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
