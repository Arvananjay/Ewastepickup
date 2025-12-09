import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Halaman_Utama extends StatefulWidget {
  const Halaman_Utama({super.key});

  @override
  State<Halaman_Utama> createState() => _Halaman_UtamaState();
}

class _Halaman_UtamaState extends State<Halaman_Utama> {
  final TextEditingController _namaController = TextEditingController();
  final TextEditingController _alamatController = TextEditingController();
  final TextEditingController _npmController = TextEditingController();
  final List<String> _prodiList = ['Informatika', 'Mesin', 'Sipil', 'Arsitek'];
  final List<String> _kelasList = ['A', 'B', 'C', 'D', 'E'];
  String? _selectedKelas;
  String? _selectedProdi;
  String _jenisKelamin = 'Pria';

  List<Map<String, dynamic>> _items = [];
  static const String _prefsKey = 'submissions';
  int? _editingIndex;

  @override
  void initState() {
    super.initState();
    _loadSaved();
  }

  Future<void> _loadSaved() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String>? raw = prefs.getStringList(_prefsKey);
    if (raw != null) {
      setState(() {
        _items = raw.map((s) => jsonDecode(s) as Map<String, dynamic>).toList();
      });
    }
  }

  Future<void> _saveAll() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> raw = _items.map((m) => jsonEncode(m)).toList();
    await prefs.setStringList(_prefsKey, raw);
  }

  void _addOrUpdateItem() {
    final nama = _namaController.text.trim();
    final alamat = _alamatController.text.trim();
    final npm = _npmController.text.trim();

    if (nama.isEmpty || npm.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Nama dan NPM wajib diisi')));
      return;
    }

    if (_editingIndex == null) {
      final item = {
        'nama': nama,
        'alamat': alamat,
        'npm': npm,
        'kelas': _selectedKelas ?? '-',
        'prodi': _selectedProdi ?? '-',
        'jk': _jenisKelamin,
        'createdAt': DateTime.now().toIso8601String(),
      };
      setState(() => _items.insert(0, item));
      _saveAll();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Data berhasil ditambahkan')),
      );
    } else {
      final index = _editingIndex!;
      final oldCreatedAt = _items[index]['createdAt'] as String?;
      final updated = {
        'nama': nama,
        'alamat': alamat,
        'npm': npm,
        'kelas': _selectedKelas ?? '-',
        'prodi': _selectedProdi ?? '-',
        'jk': _jenisKelamin,
        'createdAt': oldCreatedAt ?? DateTime.now().toIso8601String(),
        'updatedAt': DateTime.now().toIso8601String(),
      };
      setState(() {
        _items[index] = updated;
        _editingIndex = null;
      });
      _saveAll();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Data berhasil diperbarui')));
    }

    _clearForm();
  }

  Future<void> _removeItem(int index) async {
    setState(() => _items.removeAt(index));
    await _saveAll();
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Data dihapus')));
  }

  void _startEdit(int index) {
    final item = _items[index];
    setState(() {
      _editingIndex = index;
      _namaController.text = item['nama'] ?? '';
      _alamatController.text = item['alamat'] ?? '';
      _npmController.text = item['npm'] ?? '';
      _selectedKelas = (item['kelas'] is String)
          ? item['kelas'] as String
          : null;
      _selectedProdi = (item['prodi'] is String)
          ? item['prodi'] as String
          : null;
      _jenisKelamin = (item['jk'] as String?) ?? 'Pria';
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Mode edit: perbarui form lalu tekan Update'),
      ),
    );
  }

  void _clearForm() {
    _namaController.clear();
    _alamatController.clear();
    _npmController.clear();
    setState(() {
      _selectedKelas = null;
      _selectedProdi = null;
      _jenisKelamin = 'Pria';
      _editingIndex = null;
    });
  }

  void _showDetail(Map<String, dynamic> item, int index) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.black87,
        title: const Text(
          'Detail',
          style: TextStyle(color: Colors.amberAccent),
        ),
        content: Text(
          'Nama: ${item['nama'] ?? '-'}\n'
          'Alamat: ${item['alamat'] ?? '-'}\n'
          'NPM: ${item['npm'] ?? '-'}\n'
          'Kelas: ${item['kelas'] ?? '-'}\n'
          'Prodi: ${item['prodi'] ?? '-'}\n'
          'Jenis Kelamin: ${item['jk'] ?? '-'}\n'
          'Waktu dibuat: ${item['createdAt'] ?? '-'}\n'
          'Waktu diperbarui: ${item['updatedAt'] ?? '-'}',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _startEdit(index);
            },
            child: const Text(
              'Edit',
              style: TextStyle(color: Colors.amberAccent),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _removeItem(index);
            },
            child: const Text(
              'Hapus',
              style: TextStyle(color: Colors.redAccent),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Tutup', style: TextStyle(color: Colors.grey)),
          ),
        ],
      ),
    );
  }

  InputDecoration _goldInputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.amberAccent),
      enabledBorder: OutlineInputBorder(
        borderSide: BorderSide(color: Colors.amberAccent.withOpacity(0.8)),
      ),
      focusedBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: Colors.amberAccent, width: 2),
      ),
      fillColor: Colors.black26,
      filled: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Beranda'),
        backgroundColor: Colors.black87,
        elevation: 4,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: isDark
              ? const LinearGradient(
                  colors: [Color(0xFF0E1A2B), Color(0xFF1B263B)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                )
              : const LinearGradient(
                  colors: [Color(0xFFFFF8E1), Color(0xFFFFECB3)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildTextField(_namaController, 'Nama'),
            const SizedBox(height: 12),
            _buildTextField(_alamatController, 'Alamat'),
            const SizedBox(height: 12),
            _buildTextField(_npmController, 'NPM'),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              isExpanded: true,
              hint: const Text(
                'Pilih Kelas',
                style: TextStyle(color: Colors.amberAccent),
              ),
              decoration: _goldInputDecoration('Kelas'),
              value: _selectedKelas,
              items: _kelasList
                  .map(
                    (p) => DropdownMenuItem(
                      value: p,
                      child: Text(
                        p,
                        style: const TextStyle(color: Colors.amberAccent),
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (v) => setState(() => _selectedKelas = v),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              isExpanded: true,
              hint: const Text(
                'Pilih Prodi',
                style: TextStyle(color: Colors.amberAccent),
              ),
              decoration: _goldInputDecoration('Prodi'),
              value: _selectedProdi,
              items: _prodiList
                  .map(
                    (p) => DropdownMenuItem(
                      value: p,
                      child: Text(
                        p,
                        style: const TextStyle(color: Colors.amberAccent),
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (v) => setState(() => _selectedProdi = v),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Text(
                  'Jenis Kelamin:',
                  style: TextStyle(color: Colors.amberAccent),
                ),
                const SizedBox(width: 12),
                Row(
                  children: [
                    Radio<String>(
                      value: 'Pria',
                      groupValue: _jenisKelamin,
                      onChanged: (v) => setState(() => _jenisKelamin = v!),
                      activeColor: Colors.amberAccent,
                    ),
                    const Text(
                      'Pria',
                      style: TextStyle(color: Colors.amberAccent),
                    ),
                  ],
                ),
                const SizedBox(width: 8),
                Row(
                  children: [
                    Radio<String>(
                      value: 'Perempuan',
                      groupValue: _jenisKelamin,
                      onChanged: (v) => setState(() => _jenisKelamin = v!),
                      activeColor: Colors.amberAccent,
                    ),
                    const Text(
                      'Perempuan',
                      style: TextStyle(color: Colors.amberAccent),
                    ),
                  ],
                ),
              ],
            ),
            const Spacer(),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: _addOrUpdateItem,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.amberAccent,
                      foregroundColor: Colors.black,
                      elevation: 8,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      shadowColor: Colors.amberAccent.withOpacity(0.7),
                    ),
                    child: Text(_editingIndex == null ? 'Submit' : 'Update'),
                  ),
                ),
                if (_editingIndex != null) ...[
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: _clearForm,
                    child: const Text(
                      'Batal',
                      style: TextStyle(color: Colors.amberAccent),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 16),
            const Divider(color: Colors.amberAccent),
            Expanded(
              child: _items.isEmpty
                  ? const Center(
                      child: Text(
                        'Belum ada data',
                        style: TextStyle(color: Colors.amberAccent),
                      ),
                    )
                  : ListView.builder(
                      itemCount: _items.length,
                      itemBuilder: (context, index) {
                        final item = _items[index];
                        return Dismissible(
                          key: Key(item['createdAt'] ?? index.toString()),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            color: Colors.redAccent,
                            child: const Icon(
                              Icons.delete,
                              color: Colors.white,
                            ),
                          ),
                          onDismissed: (_) => _removeItem(index),
                          child: Card(
                            color: Colors.black26,
                            shadowColor: Colors.amberAccent,
                            elevation: 4,
                            child: ListTile(
                              title: Text(
                                item['nama'] ?? '-',
                                style: const TextStyle(
                                  color: Colors.amberAccent,
                                ),
                              ),
                              subtitle: Text(
                                '${item['npm'] ?? '-'} • ${item['prodi'] ?? '-'}',
                                style: const TextStyle(
                                  color: Colors.amberAccent,
                                ),
                              ),
                              trailing: Text(
                                item['kelas'] ?? '-',
                                style: const TextStyle(
                                  color: Colors.amberAccent,
                                ),
                              ),
                              onTap: () => _showDetail(item, index),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label) {
    return TextField(
      controller: controller,
      style: const TextStyle(color: Colors.white),
      decoration: _goldInputDecoration(label),
    );
  }
}
