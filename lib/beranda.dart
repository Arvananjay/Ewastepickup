import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'navbar.dart';

class Halaman_Utama extends StatefulWidget {
  const Halaman_Utama({super.key});

  @override
  State<Halaman_Utama> createState() => _Halaman_UtamaState();
}

class _Halaman_UtamaState extends State<Halaman_Utama> {
  static const String _prefsKey = 'ewaste_items';
  final TextEditingController _noteController = TextEditingController();

  String _selectedCategory = 'Office';

  // ================= CATEGORY & ITEMS =================
  final Map<String, List<String>> _categories = {
    'Office': ['Desktop PC', 'Computer Monitor', 'Keyboard', 'Mouse'],
    'Phone': ['Smartphone', 'Tablet', 'Power Bank'],
    'Home Appliance': ['Microwave', 'Rice Cooker', 'Blender'],
    'Large Appliance': ['Refrigerator', 'Washing Machine', 'Air Conditioner'],
  };

  // ================= ITEM ICONS =================
  final Map<String, IconData> _itemIcons = {
    'Desktop PC': Icons.desktop_windows,
    'Computer Monitor': Icons.monitor,
    'Keyboard': Icons.keyboard,
    'Mouse': Icons.mouse,
    'Smartphone': Icons.smartphone,
    'Tablet': Icons.tablet,
    'Power Bank': Icons.battery_charging_full,
    'Microwave': Icons.microwave,
    'Rice Cooker': Icons.rice_bowl,
    'Blender': Icons.blender,
    'Refrigerator': Icons.kitchen,
    'Washing Machine': Icons.local_laundry_service,
    'Air Conditioner': Icons.ac_unit,
  };

  Map<String, int> _items = {};

  @override
  void initState() {
    super.initState();
    _loadSaved();
  }

  // ================= STORAGE =================
  Future<void> _loadSaved() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_prefsKey);
    if (raw == null) return;

    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        setState(() {
          _items = decoded.map(
            (k, v) => MapEntry(k.toString(), v is int ? v : 0),
          );
        });
      }
    } catch (_) {
      await prefs.remove(_prefsKey);
    }
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsKey, jsonEncode(_items));
  }

  // ================= COUNTER =================
  void _inc(String item) {
    setState(() => _items[item] = (_items[item] ?? 0) + 1);
    _save();
  }

  void _dec(String item) {
    if ((_items[item] ?? 0) > 0) {
      setState(() => _items[item] = _items[item]! - 1);
      _save();
    }
  }

  int get _totalSelected => _items.values.where((e) => e > 0).length;

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Text("E-waste Pickup"),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0.5,
      ),
      body: Column(
        children: [
          _categorySection(),
          Expanded(child: _itemList()),
          _noteField(),
          _bottomButton(),
        ],
      ),
    );
  }

  // ================= CATEGORY 2x2 =================
  Widget _categorySection() {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 3,
        children: _categories.keys.map((cat) {
          final active = _selectedCategory == cat;
          return GestureDetector(
            onTap: () => setState(() => _selectedCategory = cat),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: active ? Colors.green : Colors.white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Icon(
                    _categoryIcon(cat),
                    color: active ? Colors.white : Colors.green,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    cat,
                    style: TextStyle(
                      color: active ? Colors.white : Colors.black,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  IconData _categoryIcon(String cat) {
    switch (cat) {
      case 'Phone':
        return Icons.phone_android;
      case 'Home Appliance':
        return Icons.kitchen;
      case 'Large Appliance':
        return Icons.local_shipping;
      default:
        return Icons.business;
    }
  }

  // ================= ITEM LIST =================
  Widget _itemList() {
    final List<String> categoryItems = _categories[_selectedCategory] ?? [];

    return ListView(
      padding: const EdgeInsets.all(12),
      children: categoryItems.map((item) {
        final count = _items[item] ?? 0;
        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          child: ListTile(
            leading: Icon(
              _itemIcons[item] ?? Icons.devices,
              color: Colors.green,
            ),
            title: Text(item),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _counterBtn(Icons.remove, () => _dec(item)),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    count.toString(),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                _counterBtn(Icons.add, () => _inc(item)),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _counterBtn(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: CircleAvatar(
        radius: 14,
        backgroundColor: Colors.green,
        child: Icon(icon, size: 16, color: Colors.white),
      ),
    );
  }

  // ================= NOTE =================
  Widget _noteField() {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: TextField(
        controller: _noteController,
        maxLines: 2,
        decoration: InputDecoration(
          hintText: 'Additional notes (optional)',
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
    );
  }

  // ================= BUTTON =================
  // ================= BUTTON =================
  Widget _bottomButton() {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: SizedBox(
        width: double.infinity,
        height: 52,
        child: ElevatedButton(
          onPressed: _totalSelected == 0
              ? null
              : () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const MyHomePage(initialIndex: 1),
                    ),
                  );
                },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
          ),
          child: Text(
            "View Selected E-waste ($_totalSelected)",
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }
}
