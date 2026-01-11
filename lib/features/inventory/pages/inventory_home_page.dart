import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/inventory_item.dart';
import '../widgets/editor_field.dart';
import '../widgets/header_section.dart';
import '../widgets/inventory_card.dart';

class InventoryHomePage extends StatefulWidget {
  const InventoryHomePage({super.key});

  @override
  State<InventoryHomePage> createState() => _InventoryHomePageState();
}

class _InventoryHomePageState extends State<InventoryHomePage> {
  final SupabaseClient _supabase = Supabase.instance.client;
  final List<InventoryItem> _items = [];
  bool _isLoading = true;
  String? _errorMessage;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  Future<void> _loadItems() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final data = await _supabase
          .from('inventory_items')
          .select()
          .order('name');
      final items = (data as List<dynamic>)
          .map((row) => InventoryItem.fromMap(row as Map<String, dynamic>))
          .toList();
      setState(() {
        _items
          ..clear()
          ..addAll(items);
        _isLoading = false;
      });
    } catch (error) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Gagal memuat data inventory.';
      });
    }
  }

  int get _totalQuantity =>
      _items.fold(0, (total, item) => total + item.quantity);

  int get _lowStockCount =>
      _items.where((item) => item.quantity <= 5).length;

  List<InventoryItem> get _filteredItems {
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) {
      return _items;
    }
    return _items
        .where((item) => item.name.toLowerCase().contains(query))
        .toList();
  }

  String _formatRelativeDate(DateTime? value) {
    if (value == null) {
      return 'Tidak diketahui';
    }
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final date = DateTime(value.year, value.month, value.day);
    final diffDays = today.difference(date).inDays;
    if (diffDays <= 0) {
      return 'Hari ini';
    }
    if (diffDays == 1) {
      return 'Kemarin';
    }
    if (diffDays < 7) {
      return '$diffDays hari lalu';
    }
    if (diffDays < 30) {
      final weeks = (diffDays / 7).floor();
      return '$weeks minggu lalu';
    }
    if (diffDays < 365) {
      final months = (diffDays / 30).floor();
      return '$months bulan lalu';
    }
    final years = (diffDays / 365).floor();
    return '$years tahun lalu';
  }

  void _showItemEditor({InventoryItem? item}) {
    final nameController = TextEditingController(text: item?.name ?? '');
    final qtyController = TextEditingController(
      text: item == null ? '1' : item.quantity.toString(),
    );
    final descController = TextEditingController(
      text: item?.description ?? '',
    );
    final categoryController = TextEditingController(
      text: item?.category ?? '',
    );

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        bool isSubmitting = false;
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              decoration: const BoxDecoration(
                color: Color(0xFFFDFBF7),
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item == null ? 'Tambah Barang' : 'Edit Barang',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 16),
                  EditorField(
                    label: 'Nama Barang',
                    controller: nameController,
                    icon: Icons.inventory_2_outlined,
                  ),
                  const SizedBox(height: 12),
                  EditorField(
                    label: 'Jumlah',
                    controller: qtyController,
                    icon: Icons.numbers,
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 12),
                  EditorField(
                    label: 'Kategori',
                    controller: categoryController,
                    icon: Icons.category_outlined,
                  ),
                  const SizedBox(height: 12),
                  EditorField(
                    label: 'Deskripsi',
                    controller: descController,
                    icon: Icons.notes_outlined,
                    maxLines: 3,
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: isSubmitting
                          ? null
                          : () async {
                              final name = nameController.text.trim();
                              if (name.isEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Nama barang wajib diisi.'),
                                  ),
                                );
                                return;
                              }
                              setModalState(() {
                                isSubmitting = true;
                              });
                              final qty = int.tryParse(qtyController.text) ?? 0;
                              final desc = descController.text.trim();
                              final category = categoryController.text.trim();
                              final nextItem = InventoryItem(
                                id: item?.id ?? '',
                                name: name,
                                quantity: qty < 0 ? 0 : qty,
                                description: desc,
                                category:
                                    category.isEmpty ? 'Umum' : category,
                                createdAt: item?.createdAt,
                              );
                              try {
                                if (item == null) {
                                  final inserted = await _supabase
                                      .from('inventory_items')
                                      .insert(nextItem.toInsertMap())
                                      .select()
                                      .single();
                                  final createdItem = InventoryItem.fromMap(
                                    inserted as Map<String, dynamic>,
                                  );
                                  setState(() {
                                    _items.add(createdItem);
                                  });
                                } else {
                                  final updated = await _supabase
                                      .from('inventory_items')
                                      .update(nextItem.toInsertMap())
                                      .eq('id', item.id)
                                      .select()
                                      .single();
                                  final updatedItem = InventoryItem.fromMap(
                                    updated as Map<String, dynamic>,
                                  );
                                  setState(() {
                                    item.name = updatedItem.name;
                                    item.quantity = updatedItem.quantity;
                                    item.description = updatedItem.description;
                                    item.category = updatedItem.category;
                                  });
                                }
                                if (mounted) {
                                  Navigator.of(context).pop();
                                }
                              } catch (error) {
                                if (mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Gagal menyimpan barang.',
                                      ),
                                    ),
                                  );
                                }
                                setModalState(() {
                                  isSubmitting = false;
                                });
                              }
                            },
                      icon: const Icon(Icons.check_circle_outline),
                      label: Text(item == null ? 'Simpan Barang' : 'Perbarui'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _confirmDelete(InventoryItem item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Hapus Barang?'),
          content: Text('Hapus ${item.name} dari daftar inventori?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (confirmed ?? false) {
      try {
        await _supabase.from('inventory_items').delete().eq('id', item.id);
        setState(() {
          _items.removeWhere((element) => element.id == item.id);
        });
      } catch (error) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Gagal menghapus barang.')),
          );
        }
      }
    }
  }

  Future<void> _updateQuantity(InventoryItem item, int delta) async {
    final previous = item.quantity;
    final nextValue = previous + delta;
    final nextQuantity = nextValue < 0 ? 0 : nextValue;
    setState(() {
      item.quantity = nextQuantity;
    });
    try {
      await _supabase
          .from('inventory_items')
          .update({'quantity': nextQuantity})
          .eq('id', item.id);
    } catch (error) {
      setState(() {
        item.quantity = previous;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal memperbarui jumlah.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final visibleItems = _filteredItems;
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showItemEditor(),
        backgroundColor: const Color(0xFF0F4C5C),
        icon: const Icon(Icons.add),
        label: const Text('Tambah Barang'),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFFF7F4EF),
              Color(0xFFF2E7D6),
              Color(0xFFE6EEF0),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 96),
            children: [
              HeaderSection(
                totalItems: _items.length,
                totalQuantity: _totalQuantity,
                lowStockCount: _lowStockCount,
              ),
              const SizedBox(height: 20),
              TextField(
                onChanged: (value) {
                  setState(() {
                    _searchQuery = value;
                  });
                },
                decoration: InputDecoration(
                  hintText: 'Cari nama barang',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide(color: Colors.black.withOpacity(0.08)),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Text(
                    'Daftar Barang',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const Spacer(),
                  Text(
                    'Terakhir diperbarui hari ini',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.black54,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (_errorMessage != null)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF4E5),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFFFC37C)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.warning_amber,
                          color: Color(0xFFE17C5B)),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(_errorMessage ?? ''),
                      ),
                      TextButton(
                        onPressed: _loadItems,
                        child: const Text('Coba lagi'),
                      ),
                    ],
                  ),
                ),
              if (_isLoading)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 40),
                  child: Center(child: CircularProgressIndicator()),
                )
              else ...[
                for (final item in visibleItems)
                  InventoryCard(
                    item: item,
                    createdLabel: _formatRelativeDate(item.createdAt),
                    onDecrease: () => _updateQuantity(item, -1),
                    onIncrease: () => _updateQuantity(item, 1),
                    onEdit: () => _showItemEditor(item: item),
                    onDelete: () => _confirmDelete(item),
                  ),
                if (visibleItems.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 40),
                    child: Center(
                      child: Text(
                        _searchQuery.trim().isEmpty
                            ? 'Belum ada barang. Tambah sekarang!'
                            : 'Barang tidak ditemukan.',
                      ),
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
