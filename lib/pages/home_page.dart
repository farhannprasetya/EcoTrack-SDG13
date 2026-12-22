import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/eco_action.dart';
import '../repositories/eco_action_repository.dart';

// DASHBOARD
class EcoTrackHomePage extends StatefulWidget {
  const EcoTrackHomePage({super.key});

  @override
  State<EcoTrackHomePage> createState() => _EcoTrackHomePageState();
}

class _EcoTrackHomePageState extends State<EcoTrackHomePage> {
  final List<EcoAction> _actions = [];

  final Color green = const Color(0xFF218C55);

  final EcoActionRepository _repository = EcoActionRepository(
    Supabase.instance.client,
  );

  bool _isLoading = true;
  String? _errorMessage;

  int get _todayActionsCount {
    final now = DateTime.now();

    return _actions.where((action) {
      return action.date.year == now.year &&
          action.date.month == now.month &&
          action.date.day == now.day;
    }).length;
  }

  @override
  void initState() {
    super.initState();
    _loadActions();
  }

  // READ
  Future<void> _loadActions() async {
    if (mounted) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final loadedActions = await _repository.getActions();

      if (!mounted) return;

      setState(() {
        _actions
          ..clear()
          ..addAll(loadedActions);
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _errorMessage = error.toString();
      });
    }
  }

  // CREATE
  Future<bool> _addAction(String title, String category, String note) async {
    try {
      await _repository.addAction(title, category, note);
      await _loadActions();

      if (!mounted) return true;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Aksi berhasil disimpan!')));

      return true;
    } catch (error) {
      if (!mounted) return false;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal menyimpan aksi: $error')));

      return false;
    }
  }

  // UPDATE
  Future<bool> _updateAction(
    int id,
    String title,
    String category,
    String note,
  ) async {
    try {
      await _repository.updateAction(id, title, category, note);
      await _loadActions();

      if (!mounted) return true;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Aksi berhasil diperbarui!')),
      );

      return true;
    } catch (error) {
      if (!mounted) return false;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal memperbarui aksi: $error')));

      return false;
    }
  }

  // DELETE
  Future<void> _deleteAction(EcoAction action) async {
    try {
      await _repository.deleteAction(action.id);
      await _loadActions();

      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Aksi berhasil dihapus.')));
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal menghapus aksi: $error')));
    }
  }

  // FORM TAMBAH
  void _showAddActionForm() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return _AddActionSheet(green: green, onSave: _addAction);
      },
    );
  }

  // FORM EDIT
  void _showEditActionForm(EcoAction action) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return _AddActionSheet(
          green: green,
          initialTitle: action.title,
          initialCategory: action.category,
          initialNote: action.note,
          onSave: (title, category, note) {
            return _updateAction(action.id, title, category, note);
          },
        );
      },
    );
  }

  // ICON BERDASARKAN KATEGORI
  IconData _categoryIcon(String category) {
    switch (category) {
      case 'Energi':
        return Icons.bolt;
      case 'Transportasi':
        return Icons.directions_bus;
      case 'Penghijauan':
        return Icons.park;
      case 'Pengelolaan Sampah':
        return Icons.recycling;
      default:
        return Icons.eco;
    }
  }

  // KONFIRMASI HAPUS
  Future<void> _confirmDeleteAction(EcoAction action) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Aksi?'),
        content: Text('Yakin ingin menghapus "${action.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await _deleteAction(action);
    }
  }

  // LOGOUT
  Future<void> _logout() async {
    try {
      await _repository.signOut();
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Gagal keluar: $error')));
    }
  }

  // STATISTIK BERDASARKAN KATEGORI
  Widget _buildCategoryStats() {
    const categories = [
      'Energi',
      'Transportasi',
      'Penghijauan',
      'Pengelolaan Sampah',
      'Lainnya',
    ];

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: categories.map((category) {
          final count = _actions
              .where((action) => action.category == category)
              .length;

          final progress = _actions.isEmpty ? 0.0 : count / _actions.length;

          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      category,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    Text('$count aksi'),
                  ],
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: progress,
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(10),
                  backgroundColor: Colors.grey.shade200,
                  color: green,
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Row(
          children: [
            Icon(Icons.eco, color: green, size: 30),
            const SizedBox(width: 8),
            const Expanded(
              child: Text(
                'EcoTrack SDG13 - 144',
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF174D32),
                  fontSize: 16,
                ),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Keluar',
            onPressed: _logout,
            icon: const Icon(Icons.logout),
          ),
          const SizedBox(width: 8),
        ],
      ),

      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadActions,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              // SAPAAN
              Text(
                'Halo, Eco Warrior!',
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                  color: Colors.green.shade900,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Mulai langkah kecil untuk bumi yang lebih baik.',
                style: TextStyle(color: Colors.grey.shade600),
              ),

              const SizedBox(height: 22),

              // SDG 13 BANNER
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: green,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'SDG 13',
                            style: TextStyle(
                              color: Colors.white70,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Penanganan\nPerubahan Iklim',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 21,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Bertindak sekarang untuk masa depan bumi.',
                            style: TextStyle(color: Colors.white, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.public, color: Colors.white, size: 76),
                  ],
                ),
              ),

              const SizedBox(height: 22),

              // STATISTIK AKTIVITAS
              const Text(
                'Aktivitas Saya',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: _buildStatCard(
                      Icons.eco,
                      '${_actions.length}',
                      'Total Aksi',
                      const Color(0xFFE4F4E9),
                      green,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildStatCard(
                      Icons.calendar_today,
                      '$_todayActionsCount',
                      'Aksi Hari Ini',
                      const Color(0xFFE8F0FC),
                      Colors.blue,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // STATISTIK KATEGORI
              const Text(
                'Statistik Kategori',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 12),

              if (_isLoading)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: CircularProgressIndicator(),
                  ),
                )
              else
                _buildCategoryStats(),

              const SizedBox(height: 24),

              // RIWAYAT AKSI
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Riwayat Aksi Hijau',
                    style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    '${_actions.length} aktivitas',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              if (_isLoading)
                const Padding(
                  padding: EdgeInsets.all(30),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (_errorMessage != null)
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.error_outline,
                        color: Colors.red,
                        size: 40,
                      ),
                      const SizedBox(height: 10),
                      const Text('Gagal mengambil data aksi.'),
                      const SizedBox(height: 8),
                      Text(
                        _errorMessage!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 12),
                      ),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: _loadActions,
                        child: const Text('Coba Lagi'),
                      ),
                    ],
                  ),
                )
              else if (_actions.isEmpty)
                Container(
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Column(
                    children: [
                      Icon(Icons.eco, size: 45, color: Colors.green),
                      SizedBox(height: 10),
                      Text('Belum ada aksi hijau.'),
                      Text('Yuk, mulai catat aksi pertamamu!'),
                    ],
                  ),
                )
              else
                ..._actions.map((action) {
                  return Card(
                    color: Colors.white,
                    elevation: 0,
                    margin: const EdgeInsets.only(bottom: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(color: Colors.grey.shade200),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(12),
                      leading: CircleAvatar(
                        radius: 25,
                        backgroundColor: const Color(0xFFE4F4E9),
                        child: Icon(
                          _categoryIcon(action.category),
                          color: green,
                        ),
                      ),
                      title: Text(
                        action.title,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 5),
                        child: Text(
                          '${action.category}\n'
                          '${action.note}\n'
                          '${action.date.day}/${action.date.month}/${action.date.year}',
                          maxLines: 4,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      isThreeLine: true,
                      trailing: PopupMenuButton<String>(
                        onSelected: (value) {
                          if (value == 'edit') {
                            _showEditActionForm(action);
                          } else if (value == 'delete') {
                            _confirmDeleteAction(action);
                          }
                        },
                        itemBuilder: (context) => const [
                          PopupMenuItem(
                            value: 'edit',
                            child: Row(
                              children: [
                                Icon(Icons.edit_outlined),
                                SizedBox(width: 8),
                                Text('Edit'),
                              ],
                            ),
                          ),
                          PopupMenuItem(
                            value: 'delete',
                            child: Row(
                              children: [
                                Icon(Icons.delete_outline, color: Colors.red),
                                SizedBox(width: 8),
                                Text('Hapus'),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),

      // TOMBOL TAMBAH AKSI
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddActionForm,
        backgroundColor: green,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Tambah Aksi'),
      ),
    );
  }

  // KARTU STATISTIK
  Widget _buildStatCard(
    IconData icon,
    String value,
    String label,
    Color background,
    Color foreground,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: foreground, size: 25),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(color: Colors.grey.shade700, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

// FORM TAMBAH DAN EDIT AKSI
class _AddActionSheet extends StatefulWidget {
  final Color green;
  final String initialTitle;
  final String initialCategory;
  final String initialNote;
  final Future<bool> Function(String, String, String) onSave;

  const _AddActionSheet({
    required this.green,
    required this.onSave,
    this.initialTitle = '',
    this.initialCategory = 'Energi',
    this.initialNote = '',
  });

  @override
  State<_AddActionSheet> createState() => _AddActionSheetState();
}

class _AddActionSheetState extends State<_AddActionSheet> {
  late final TextEditingController titleController;
  late final TextEditingController noteController;

  late String selectedCategory;

  bool _isSaving = false;

  final List<String> categories = [
    'Energi',
    'Transportasi',
    'Penghijauan',
    'Pengelolaan Sampah',
    'Lainnya',
  ];

  @override
  void initState() {
    super.initState();

    titleController = TextEditingController(text: widget.initialTitle);

    noteController = TextEditingController(text: widget.initialNote);

    selectedCategory = categories.contains(widget.initialCategory)
        ? widget.initialCategory
        : 'Lainnya';
  }

  @override
  void dispose() {
    titleController.dispose();
    noteController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (titleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Nama aksi harus diisi.')));
      return;
    }

    setState(() => _isSaving = true);

    final success = await widget.onSave(
      titleController.text.trim(),
      selectedCategory,
      noteController.text.trim(),
    );

    if (!mounted) return;

    setState(() => _isSaving = false);

    if (success) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.initialTitle.isEmpty
                  ? 'Tambah Aksi Hijau'
                  : 'Edit Aksi Hijau',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 20),

            TextField(
              controller: titleController,
              decoration: const InputDecoration(
                labelText: 'Nama aksi',
                hintText: 'Contoh: Menanam pohon',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.eco),
              ),
            ),

            const SizedBox(height: 16),

            DropdownButtonFormField<String>(
              initialValue: selectedCategory,
              decoration: const InputDecoration(
                labelText: 'Kategori',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.category),
              ),
              items: categories.map((category) {
                return DropdownMenuItem<String>(
                  value: category,
                  child: Text(category),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    selectedCategory = value;
                  });
                }
              },
            ),

            const SizedBox(height: 16),

            TextField(
              controller: noteController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Catatan',
                hintText: 'Ceritakan aksi yang dilakukan...',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.notes),
              ),
            ),

            const SizedBox(height: 22),

            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: widget.green,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
                onPressed: _isSaving ? null : _save,
                icon: _isSaving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.save),
                label: Text(_isSaving ? 'Menyimpan...' : 'Simpan Aksi'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
