import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/api_exception.dart';
import '../../auth/auth_guard.dart';
import '../../auth/auth_provider.dart';
import '../item_form_data.dart';
import '../item_model.dart';
import '../item_provider.dart';
import '../item_service.dart';

Future<bool> openItemForm(BuildContext context, {Item? item}) async {
  if (!await ensureLoggedIn(context) || !context.mounted) return false;
  if (item != null &&
      item.ownerUsername != context.read<AuthProvider>().username) {
    return false;
  }
  return await Navigator.of(context).push<bool>(
        MaterialPageRoute(builder: (_) => ItemFormScreen(item: item)),
      ) ??
      false;
}

class ItemFormScreen extends StatefulWidget {
  const ItemFormScreen({super.key, this.item});

  final Item? item;

  @override
  State<ItemFormScreen> createState() => _ItemFormScreenState();
}

class _ItemFormScreenState extends State<ItemFormScreen> {
  final _form = GlobalKey<FormState>();
  late final Map<String, TextEditingController> _fields;
  late final Map<String, int> _scores;
  late Future<List<ItemCategory>> _categories;
  int? _category;
  late bool _available;
  bool _saving = false;
  bool _pickingPhoto = false;
  XFile? _photo;
  String? _message;
  Map<String, String> _errors = {};

  @override
  void initState() {
    super.initState();
    final item = widget.item;
    _fields = {
      'name': TextEditingController(text: item?.name),
      'description': TextEditingController(text: item?.description),
      'price_per_day': TextEditingController(
        text: item?.priceInput ?? item?.rentalPricePerDay.toString(),
      ),
      'location': TextEditingController(text: item?.location),
    };
    _scores = {
      for (final key in itemScoreLabels.keys) key: item?.scores[key] ?? 4,
    };
    _available = item?.isAvailable ?? true;
    _category = item?.categoryId;
    _categories = context.read<ItemService>().fetchCategories();
  }

  @override
  void dispose() {
    for (final controller in _fields.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || !_form.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _message = null;
      _errors = {};
    });
    try {
      if (!await ensureLoggedIn(context) || !mounted) return;
      final auth = context.read<AuthProvider>();
      final token = auth.token!;
      if (widget.item case final item?
          when item.ownerUsername != auth.username) {
        setState(() => _message = 'Hanya pemilik yang bisa mengubah barang.');
        return;
      }
      final provider = context.read<ItemProvider>();
      try {
        await context.read<ItemService>().saveItem(
          id: widget.item?.id,
          photoPath: _photo?.path,
          token: token,
          fields: {
            for (final entry in _fields.entries)
              entry.key: entry.value.text.trim(),
            'category': _category!,
            'is_available': _available,
            ..._scores,
          },
        );
      } on ApiException catch (error) {
        if (error.isUnauthorized && auth.token == token) await auth.logout();
        rethrow;
      }
      if (!mounted) return;
      Navigator.pop(context, true);
      await provider.loadItems();
    } on ApiException catch (error) {
      if (mounted) {
        setState(() {
          _errors = error.fieldErrors;
          _message = error.isUnauthorized
              ? 'Sesi berakhir. Silakan masuk lagi.'
              : error.message;
        });
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _pickPhoto(ImageSource source) async {
    setState(() => _pickingPhoto = true);
    try {
      final photo = await ImagePicker().pickImage(
        source: source,
        maxWidth: 1600,
      );
      if (mounted && photo != null) {
        setState(() {
          _photo = photo;
          _errors.remove('image');
          _message = null;
        });
      }
    } on Exception {
      if (mounted) setState(() => _message = 'Foto gagal dibuka. Coba lagi.');
    } finally {
      if (mounted) setState(() => _pickingPhoto = false);
    }
  }

  Widget _field(String key, String label, {bool price = false, int lines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: _fields[key],
        enabled: !_saving,
        maxLines: lines,
        keyboardType: price
            ? const TextInputType.numberWithOptions(decimal: true)
            : null,
        decoration: InputDecoration(labelText: label),
        forceErrorText: _errors[key],
        onChanged: (_) => setState(() => _errors.remove(key)),
        validator: (value) {
          final text = value?.trim() ?? '';
          if (text.isEmpty) return 'Wajib diisi.';
          if (price &&
              (!RegExp(r'^[0-9]{1,8}(\.[0-9]{1,2})?$').hasMatch(text) ||
                  (double.tryParse(text) ?? 0) <= 0)) {
            return 'Masukkan harga positif dengan maksimal dua desimal.';
          }
          return null;
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.item == null ? 'Tambah Barang' : 'Edit Barang'),
      ),
      body: FutureBuilder<List<ItemCategory>>(
        future: _categories,
        builder: (context, state) {
          if (state.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!state.hasData) {
            final error = state.error;
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    error is ApiException
                        ? error.message
                        : 'Kategori gagal dimuat.',
                  ),
                  TextButton(
                    onPressed: () => setState(
                      () => _categories = context
                          .read<ItemService>()
                          .fetchCategories(),
                    ),
                    child: const Text('Coba lagi'),
                  ),
                ],
              ),
            );
          }
          final categories = state.data!;
          return Form(
            key: _form,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                _field('name', 'Nama barang'),
                DropdownButtonFormField<int>(
                  initialValue: categories.any((c) => c.id == _category)
                      ? _category
                      : null,
                  decoration: const InputDecoration(labelText: 'Kategori'),
                  forceErrorText: _errors['category'],
                  validator: (value) =>
                      value == null ? 'Pilih kategori.' : null,
                  items: [
                    for (final category in categories)
                      DropdownMenuItem(
                        value: category.id,
                        child: Text(category.name),
                      ),
                  ],
                  onChanged: _saving
                      ? null
                      : (value) => setState(() {
                          _category = value;
                          _errors.remove('category');
                        }),
                ),
                const SizedBox(height: 12),
                _field('description', 'Deskripsi', lines: 3),
                _field('price_per_day', 'Harga per hari (Rp)', price: true),
                _field('location', 'Lokasi'),
                for (final entry in itemScoreLabels.entries)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: DropdownButtonFormField<int>(
                      initialValue: _scores[entry.key],
                      decoration: InputDecoration(labelText: entry.value),
                      forceErrorText: _errors[entry.key],
                      items: [
                        for (var score = 1; score <= 4; score++)
                          DropdownMenuItem(value: score, child: Text('$score')),
                      ],
                      onChanged: _saving
                          ? null
                          : (value) => setState(() {
                              _scores[entry.key] = value!;
                              _errors.remove(entry.key);
                            }),
                    ),
                  ),
                Text(conditionGrade(_scores)),
                SwitchListTile(
                  title: const Text('Tersedia untuk disewa'),
                  value: _available,
                  onChanged: _saving
                      ? null
                      : (value) => setState(() => _available = value),
                ),
                Wrap(
                  spacing: 8,
                  children: [
                    TextButton.icon(
                      onPressed: _saving || _pickingPhoto
                          ? null
                          : () => _pickPhoto(ImageSource.gallery),
                      icon: const Icon(Icons.photo_library_outlined),
                      label: const Text('Galeri'),
                    ),
                    TextButton.icon(
                      onPressed: _saving || _pickingPhoto
                          ? null
                          : () => _pickPhoto(ImageSource.camera),
                      icon: const Icon(Icons.photo_camera_outlined),
                      label: const Text('Kamera'),
                    ),
                    if (_photo != null)
                      TextButton(
                        onPressed: _saving
                            ? null
                            : () => setState(() {
                                _photo = null;
                                _errors.remove('image');
                              }),
                        child: const Text('Batalkan foto baru'),
                      ),
                  ],
                ),
                if (_photo case final photo?) Text(photo.name),
                if (_errors['image'] case final message?) Text(message),
                if (_message case final message?)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      message,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                ElevatedButton(
                  onPressed: _saving || _pickingPhoto ? null : _save,
                  child: Text(_saving ? 'Menyimpan…' : 'Simpan'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
