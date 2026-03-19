import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
// ignore: depend_on_referenced_packages
import 'package:path/path.dart' as p;
import '../constants.dart';
import '../l10n/app_localizations.dart';
import '../models/ramen_entry.dart';
import '../services/database_service.dart';

class EncyclopediaScreen extends StatefulWidget {
  const EncyclopediaScreen({super.key});

  @override
  State<EncyclopediaScreen> createState() => _EncyclopediaScreenState();
}

class _EncyclopediaScreenState extends State<EncyclopediaScreen> {
  int _selectedCategoryIndex = 0;
  List<RamenEntry> _entries = [];

  @override
  void initState() {
    super.initState();
    _loadEntries();
  }

  String get _selectedDbCategory {
    const dbCategories = ['すべて', '醤油', '味噌', '塩', '豚骨', 'つけ麺', 'その他'];
    if (_selectedCategoryIndex < dbCategories.length) {
      return dbCategories[_selectedCategoryIndex];
    }
    return 'すべて';
  }

  Future<void> _loadEntries() async {
    final entries =
        await DatabaseService.getRamenEntries(category: _selectedDbCategory);
    if (mounted) setState(() => _entries = entries);
  }

  @override
  Widget build(BuildContext context) {
    final categories = AppL10n.ramenCategories;

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundLight,
        elevation: 0,
        centerTitle: true,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.ramen_dining, color: AppColors.primary, size: 22),
            const SizedBox(width: 8),
            Text(
              AppL10n.t('encyclopedia_title'),
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColors.slate900,
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          SizedBox(
            height: 44,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: categories.length,
              itemBuilder: (context, i) {
                final cat = categories[i];
                final selected = i == _selectedCategoryIndex;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () {
                      setState(() => _selectedCategoryIndex = i);
                      _loadEntries();
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: selected ? AppColors.primary : Colors.white,
                        borderRadius: BorderRadius.circular(AppRadius.full),
                        border: Border.all(
                          color:
                              selected ? AppColors.primary : AppColors.slate200,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        cat,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color:
                              selected ? Colors.white : AppColors.slate600,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: _entries.isEmpty
                ? Center(
                    child: Text(AppL10n.t('no_entries'),
                        style: TextStyle(color: AppColors.slate400)),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _entries.length,
                    itemBuilder: (context, i) => _buildRamenCard(_entries[i]),
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        onPressed: () => _showEntryModal(),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildRamenCard(RamenEntry entry) {
    final hasImage = entry.imageUri.isNotEmpty && File(entry.imageUri).existsSync();

    return GestureDetector(
      onTap: () => _showActionSheet(entry),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 160,
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.slate200,
                borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(AppRadius.lg)),
              ),
              child: hasImage
                  ? ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(AppRadius.lg)),
                      child: Image.file(
                        File(entry.imageUri),
                        fit: BoxFit.cover,
                        width: double.infinity,
                      ),
                    )
                  : const Center(
                      child: Icon(Icons.ramen_dining,
                          color: AppColors.slate400, size: 48),
                    ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.primaryLight,
                          borderRadius: BorderRadius.circular(AppRadius.full),
                        ),
                        child: Text(
                          entry.category,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        _formatDate(entry.createdAt),
                        style:
                            TextStyle(fontSize: 12, color: AppColors.slate400),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    entry.name,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: List.generate(5, (i) {
                      return Icon(
                        i < entry.rating ? Icons.star : Icons.star_border,
                        color: AppColors.amber,
                        size: 18,
                      );
                    }),
                  ),
                  if (entry.comment.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      entry.comment,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style:
                          TextStyle(fontSize: 13, color: AppColors.slate500),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showActionSheet(RamenEntry entry) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit, color: AppColors.primary),
              title: Text(AppL10n.isJapanese ? '編集' : 'Edit'),
              onTap: () {
                Navigator.pop(ctx);
                _showEditModal(entry);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: Text(
                AppL10n.isJapanese ? '削除' : 'Delete',
                style: const TextStyle(color: Colors.red),
              ),
              onTap: () {
                Navigator.pop(ctx);
                _confirmDelete(entry);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(RamenEntry entry) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(AppL10n.isJapanese ? '削除確認' : 'Confirm Delete'),
        content: Text(AppL10n.isJapanese
            ? '「${entry.name}」を削除しますか？'
            : 'Delete "${entry.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(AppL10n.isJapanese ? 'キャンセル' : 'Cancel'),
          ),
          TextButton(
            onPressed: () async {
              if (entry.id != null) {
                await DatabaseService.deleteRamenEntry(entry.id!);
              }
              if (ctx.mounted) Navigator.pop(ctx);
              _loadEntries();
            },
            child: Text(
              AppL10n.isJapanese ? '削除' : 'Delete',
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  void _showEditModal(RamenEntry entry) {
    final nameController = TextEditingController(text: entry.name);
    final commentController = TextEditingController(text: entry.comment);
    const dbCategories = ['醤油', '味噌', '塩', '豚骨', 'つけ麺', 'その他'];
    String category = entry.category;
    int rating = entry.rating;
    String? imagePath = entry.imageUri.isNotEmpty ? entry.imageUri : null;

    final displayCategories = AppL10n.ramenCategories.sublist(1);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 24, right: 24, top: 24,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(AppL10n.isJapanese ? '編集' : 'Edit',
                            style: const TextStyle(
                                fontSize: 18, fontWeight: FontWeight.w800)),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.pop(ctx),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    GestureDetector(
                      onTap: () async {
                        final path = await _pickImage();
                        if (path != null) {
                          setModalState(() => imagePath = path);
                        }
                      },
                      child: Container(
                        height: 140,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: AppColors.slate100,
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          border: Border.all(color: AppColors.slate200),
                        ),
                        child: (imagePath != null && File(imagePath!).existsSync())
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(AppRadius.md),
                                child: Image.file(File(imagePath!),
                                    fit: BoxFit.cover, width: double.infinity),
                              )
                            : Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.add_a_photo,
                                      color: AppColors.slate400, size: 36),
                                  const SizedBox(height: 8),
                                  Text(AppL10n.isJapanese ? '写真を追加' : 'Add Photo',
                                      style: TextStyle(
                                          color: AppColors.slate400, fontSize: 13)),
                                ],
                              ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: nameController,
                      decoration: InputDecoration(
                        hintText: AppL10n.t('shop_name_hint'),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      children: List.generate(dbCategories.length, (i) {
                        final selected = dbCategories[i] == category;
                        return GestureDetector(
                          onTap: () => setModalState(() => category = dbCategories[i]),
                          child: Chip(
                            label: Text(displayCategories[i]),
                            backgroundColor: selected ? AppColors.primary : AppColors.slate100,
                            labelStyle: TextStyle(
                              color: selected ? Colors.white : AppColors.slate600,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: List.generate(5, (i) {
                        return GestureDetector(
                          onTap: () => setModalState(() => rating = i + 1),
                          child: Icon(
                            i < rating ? Icons.star : Icons.star_border,
                            color: AppColors.amber, size: 32,
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: commentController,
                      maxLines: 3,
                      decoration: InputDecoration(
                        hintText: AppL10n.t('comment_hint'),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: () async {
                          final updated = RamenEntry(
                            id: entry.id,
                            name: nameController.text.trim().isEmpty
                                ? entry.name
                                : nameController.text.trim(),
                            category: category,
                            rating: rating,
                            comment: commentController.text.trim(),
                            imageUri: imagePath ?? '',
                            createdAt: entry.createdAt,
                          );
                          await DatabaseService.updateRamenEntry(updated);
                          if (ctx.mounted) Navigator.pop(ctx);
                          _loadEntries();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppRadius.sm),
                          ),
                        ),
                        child: Text(AppL10n.t('save'),
                            style: const TextStyle(fontWeight: FontWeight.w700)),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  String _formatDate(String isoDate) {
    final d = DateTime.tryParse(isoDate);
    if (d == null) return '';
    final fmt = AppL10n.t('date_format');
    return fmt
        .replaceAll('{y}', '${d.year}')
        .replaceAll('{m}', '${d.month}')
        .replaceAll('{d}', '${d.day}');
  }

  Future<String?> _pickImage() async {
    final picker = ImagePicker();
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: Text(AppL10n.isJapanese ? '写真を撮る' : 'Take Photo'),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: Text(AppL10n.isJapanese ? 'ライブラリから選ぶ' : 'Choose from Library'),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );

    if (source == null) return null;

    final picked = await picker.pickImage(source: source, maxWidth: 1024);
    if (picked == null) return null;

    // Save to app documents directory
    final appDir = await getApplicationDocumentsDirectory();
    final fileName = 'ramen_${DateTime.now().millisecondsSinceEpoch}${p.extension(picked.path)}';
    final savedPath = p.join(appDir.path, fileName);
    await File(picked.path).copy(savedPath);
    return savedPath;
  }

  void _showEntryModal() {
    final nameController = TextEditingController();
    final commentController = TextEditingController();
    const dbCategories = ['醤油', '味噌', '塩', '豚骨', 'つけ麺', 'その他'];
    String category = dbCategories[0];
    int rating = 3;
    String? imagePath;

    final displayCategories = AppL10n.ramenCategories.sublist(1);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 24,
                right: 24,
                top: 24,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(AppL10n.t('add_ramen'),
                            style: const TextStyle(
                                fontSize: 18, fontWeight: FontWeight.w800)),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.pop(ctx),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Photo picker
                    GestureDetector(
                      onTap: () async {
                        final path = await _pickImage();
                        if (path != null) {
                          setModalState(() => imagePath = path);
                        }
                      },
                      child: Container(
                        height: 140,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: AppColors.slate100,
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          border: Border.all(color: AppColors.slate200),
                        ),
                        child: imagePath != null
                            ? ClipRRect(
                                borderRadius:
                                    BorderRadius.circular(AppRadius.md),
                                child: Image.file(
                                  File(imagePath!),
                                  fit: BoxFit.cover,
                                  width: double.infinity,
                                ),
                              )
                            : Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.add_a_photo,
                                      color: AppColors.slate400, size: 36),
                                  const SizedBox(height: 8),
                                  Text(
                                    AppL10n.isJapanese ? '写真を追加' : 'Add Photo',
                                    style: TextStyle(
                                        color: AppColors.slate400,
                                        fontSize: 13),
                                  ),
                                ],
                              ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Shop name
                    TextField(
                      controller: nameController,
                      decoration: InputDecoration(
                        hintText: AppL10n.t('shop_name_hint'),
                        border: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(AppRadius.sm),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      children:
                          List.generate(dbCategories.length, (i) {
                        final selected = dbCategories[i] == category;
                        return GestureDetector(
                          onTap: () => setModalState(
                              () => category = dbCategories[i]),
                          child: Chip(
                            label: Text(displayCategories[i]),
                            backgroundColor: selected
                                ? AppColors.primary
                                : AppColors.slate100,
                            labelStyle: TextStyle(
                              color: selected
                                  ? Colors.white
                                  : AppColors.slate600,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: List.generate(5, (i) {
                        return GestureDetector(
                          onTap: () =>
                              setModalState(() => rating = i + 1),
                          child: Icon(
                            i < rating
                                ? Icons.star
                                : Icons.star_border,
                            color: AppColors.amber,
                            size: 32,
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: commentController,
                      maxLines: 3,
                      decoration: InputDecoration(
                        hintText: AppL10n.t('comment_hint'),
                        border: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(AppRadius.sm),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: nameController.text.trim().isEmpty
                            ? null
                            : () async {
                                await DatabaseService.saveRamenEntry(
                                    RamenEntry(
                                  name: nameController.text.trim(),
                                  category: category,
                                  rating: rating,
                                  comment:
                                      commentController.text.trim(),
                                  imageUri: imagePath ?? '',
                                  createdAt: DateTime.now()
                                      .toIso8601String(),
                                ));
                                if (ctx.mounted) Navigator.pop(ctx);
                                _loadEntries();
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(AppRadius.sm),
                          ),
                        ),
                        child: Text(AppL10n.t('save'),
                            style: const TextStyle(
                                fontWeight: FontWeight.w700)),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
