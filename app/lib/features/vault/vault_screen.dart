import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/theme/app_theme.dart';
import '../../app/theme/colors.dart';
import '../../app/widgets/care_sync_button.dart';
import '../../app/widgets/care_sync_card.dart';
import '../../app/widgets/care_sync_chip.dart';
import '../../app/widgets/care_sync_header.dart';
import '../../app/widgets/care_sync_nav_bar.dart';
import '../../models/vault_document.dart';
import '../../services/file_opener.dart';

class VaultScreen extends StatefulWidget {
  const VaultScreen({super.key, this.navIndex = 2, this.onNavTap});

  final int navIndex;
  final ValueChanged<int>? onNavTap;

  @override
  State<VaultScreen> createState() => _VaultScreenState();
}

class _VaultScreenState extends State<VaultScreen> {
  String _selectedCategory = 'All';
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<DocumentStore>(
      builder: (context, store, _) {
        final filteredDocuments = store.getFilteredDocuments(
          category: _selectedCategory,
          query: _searchQuery,
        );

        return Scaffold(
          appBar: CareSyncHeader(
            title: 'Medical Vault',
            trailing: CareSyncIconButton(
              icon: Icons.add,
              filled: true,
              tooltip: 'Upload document',
              onPressed: _pickFile,
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.all(CareSyncSpacing.page),
            children: [
              _Header(),
              const SizedBox(height: CareSyncSpacing.md),
              _SearchField(
                controller: _searchController,
                onChanged: _onSearchChanged,
              ),
              const SizedBox(height: CareSyncSpacing.md),
              _CategoryFilters(
                selectedCategory: _selectedCategory,
                onCategoryChanged: _onCategoryChanged,
              ),
              const SizedBox(height: CareSyncSpacing.section),
              _DocumentList(
                documents: filteredDocuments,
                onTap: _openDocument,
              ),
              const SizedBox(height: CareSyncSpacing.xl),
              _UploadButton(onPressed: _pickFile),
            ],
          ),
          bottomNavigationBar: CareSyncNavBar(currentIndex: widget.navIndex, onTap: widget.onNavTap),
        );
      },
    );
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query;
    });
  }

  void _onCategoryChanged(String category) {
    setState(() {
      _selectedCategory = category;
    });
  }

  Future<void> _pickFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
        allowMultiple: false,
        withReadStream: true,
        withData: true,
      );

      if (result == null || result.files.isEmpty) {
        debugPrint('FilePicker: result is null or empty');
        return;
      }

      final file = result.files.first;
      final extension = file.extension?.toLowerCase() ?? '';

      // Debug logging for file picker result
      debugPrint('=== FilePicker Debug ===');
      debugPrint('Filename: ${file.name}');
      debugPrint('Extension: $extension');
      debugPrint('kIsWeb: $kIsWeb');
      debugPrint('file.size: ${file.size}');
      debugPrint('file.bytes: ${file.bytes != null ? 'length=${file.bytes!.length}' : 'null'}');
      debugPrint('file.bytes.isEmpty: ${file.bytes?.isEmpty}');
      debugPrint('file.readStream: ${file.readStream != null ? 'available' : 'null'}');
      if (!kIsWeb) {
        // Only access .path on native platforms - accessing it on web throws UnsupportedError
        debugPrint('file.path: ${file.path}');
      }
      debugPrint('========================');

      if (!_isSupportedExtension(extension)) {
        _showErrorSnackBar('Unsupported file type. Please select a PDF, JPG, or PNG file.');
        return;
      }

      // On web, file.path is unavailable but file.bytes should contain the data.
      // On native, file.path is available.
      if (kIsWeb) {
        Uint8List? bytes = file.bytes;
        
        // Fallback: if bytes is null but readStream is available, read from stream
        if ((bytes == null || bytes.isEmpty) && file.readStream != null) {
          debugPrint('Web: bytes is null/empty, trying to read from stream...');
          try {
            final chunks = await file.readStream!.toList();
            final totalLength = chunks.fold<int>(0, (sum, chunk) => sum + chunk.length);
            bytes = Uint8List(totalLength);
            var offset = 0;
            for (final chunk in chunks) {
              bytes.setRange(offset, offset + chunk.length, chunk);
              offset += chunk.length;
            }
            debugPrint('Web: successfully read ${bytes.length} bytes from stream');
          } catch (e) {
            debugPrint('Web: failed to read from stream: $e');
          }
        }

        if (bytes == null || bytes.isEmpty) {
          debugPrint('Web: FINAL - bytes is null or empty after all attempts');
          debugPrint('Web: file.size=${file.size}, file.bytes=${file.bytes}, readStream=${file.readStream}');
          _showErrorSnackBar('Could not read file bytes. The file may be empty or too large.');
          return;
        }
        debugPrint('Web: successfully obtained ${bytes.length} bytes');
        _showCategoryDialog(file.name, bytes, null, extension);
      } else {
        if (file.path == null || file.path!.isEmpty) {
          debugPrint('Native: file.path is null or empty');
          _showErrorSnackBar('Could not access the selected file. Please try again.');
          return;
        }
        debugPrint('Native: file path = ${file.path}');
        _showCategoryDialog(file.name, null, file.path!, extension);
      }
    } catch (e, stackTrace) {
      debugPrint('File picker error: $e');
      debugPrint('Stack trace: $stackTrace');
      _showErrorSnackBar('Failed to pick file: $e');
    }
  }

  bool _isSupportedExtension(String extension) {
    return ['pdf', 'jpg', 'jpeg', 'png'].contains(extension);
  }

  void _showCategoryDialog(
    String fileName,
    Uint8List? bytes,
    String? path,
    String extension,
  ) {
    showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(CareSyncRadius.card)),
        title: Text('Select Category', style: CareSyncTypography.titleMedium),
        content: Text(
          'What type of document is "$fileName"?',
          style: CareSyncTypography.body,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, 'Prescription'),
            child: Text('Prescription', style: CareSyncTypography.label.copyWith(color: CareSyncColors.ink)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, 'Medical Report'),
            child: Text('Medical Report', style: CareSyncTypography.label.copyWith(color: CareSyncColors.ink)),
          ),
        ],
      ),
    ).then((category) {
      if (category != null && mounted) {
        _addDocument(fileName, bytes, path, category, extension);
      }
    });
  }

  void _addDocument(
    String name,
    Uint8List? bytes,
    String? path,
    String category,
    String extension,
  ) {
    final store = context.read<DocumentStore>();
    final date = _formatDate(DateTime.now());
    final id = DateTime.now().millisecondsSinceEpoch.toString();

    store.addDocument(VaultDocument(
      id: id,
      name: name,
      category: category,
      date: date,
      path: path,
      bytes: bytes,
      extension: extension,
    ));
  }

  String _formatDate(DateTime date) {
    final months = [
      'JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN',
      'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC'
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  Future<void> _openDocument(VaultDocument document) async {
    if (!document.hasFileData) {
      _showErrorSnackBar('File data not available. Please re-upload the document.');
      return;
    }

    try {
      final success = await openDocument(document);
      if (!success) {
        _showErrorSnackBar('Could not open file. No app available to view this file type.');
      }
    } catch (e) {
      _showErrorSnackBar('Failed to open file: $e');
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: CareSyncTypography.body.copyWith(color: CareSyncColors.surface)),
        backgroundColor: CareSyncColors.critical,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(CareSyncRadius.card)),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Medical Vault',
          style: CareSyncTypography.display,
        ),
        const SizedBox(height: CareSyncSpacing.xs),
        Text(
          'Store and organize your prescriptions, lab reports, and medical documents securely.',
          style: CareSyncTypography.body,
        ),
      ],
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({
    required this.controller,
    required this.onChanged,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: CareSyncColors.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          const Icon(Icons.search, size: 16, color: CareSyncColors.inkMuted),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              decoration: const InputDecoration(
                border: InputBorder.none,
                hintText: 'Search documents',
                hintStyle: TextStyle(
                  fontFamily: 'InterTight',
                  fontSize: 12,
                  color: CareSyncColors.inkMuted,
                ),
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
              style: const TextStyle(
                fontFamily: 'InterTight',
                fontSize: 12,
                color: CareSyncColors.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryFilters extends StatelessWidget {
  const _CategoryFilters({
    required this.selectedCategory,
    required this.onCategoryChanged,
  });

  final String selectedCategory;
  final ValueChanged<String> onCategoryChanged;

  @override
  Widget build(BuildContext context) {
    const categories = ['All', 'Prescriptions', 'Medical Reports'];
    return Wrap(
      spacing: 8,
      children: categories.map((category) {
        return CareSyncChip(
          label: category,
          active: selectedCategory == category,
          onTap: () => onCategoryChanged(category),
        );
      }).toList(),
    );
  }
}

class _DocumentList extends StatelessWidget {
  const _DocumentList({
    required this.documents,
    required this.onTap,
  });

  final List<VaultDocument> documents;
  final ValueChanged<VaultDocument> onTap;

  @override
  Widget build(BuildContext context) {
    if (documents.isEmpty) {
      return _EmptyState(hasSearchQuery: false);
    }

    return CareSyncCard(
      child: Column(
        children: [
          for (int i = 0; i < documents.length; i++) ...[
            _DocumentTile(
              document: documents[i],
              onTap: () => onTap(documents[i]),
            ),
            if (i != documents.length - 1)
              const Divider(height: 1, color: CareSyncColors.accentPale),
          ],
        ],
      ),
    );
  }
}

class _DocumentTile extends StatelessWidget {
  const _DocumentTile({
    required this.document,
    required this.onTap,
  });

  final VaultDocument document;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(CareSyncRadius.card),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: CareSyncColors.pale,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                document.category == 'Prescription'
                    ? Icons.description_outlined
                    : Icons.insert_drive_file_outlined,
                size: 18,
                color: CareSyncColors.ink,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    document.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'Manrope',
                      fontWeight: FontWeight.w700,
                      fontSize: 12.5,
                      color: CareSyncColors.ink,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: CareSyncColors.pale,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          document.category,
                          style: const TextStyle(
                            fontFamily: 'InterTight',
                            fontWeight: FontWeight.w600,
                            fontSize: 8.5,
                            color: CareSyncColors.ink,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        document.date,
                        style: const TextStyle(
                          fontFamily: 'InterTight',
                          fontSize: 9.5,
                          color: CareSyncColors.inkMuted,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right,
              size: 14,
              color: CareSyncColors.inkMuted,
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.hasSearchQuery});

  final bool hasSearchQuery;

  @override
  Widget build(BuildContext context) {
    return CareSyncCard(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: CareSyncColors.pale,
              shape: BoxShape.circle,
            ),
            child: Icon(
              hasSearchQuery ? Icons.search_off_outlined : Icons.folder_open_outlined,
              size: 28,
              color: CareSyncColors.inkMuted,
            ),
          ),
          const SizedBox(height: CareSyncSpacing.md),
          Text(
            hasSearchQuery ? 'No matching documents' : 'No documents yet',
            style: CareSyncTypography.titleMedium,
          ),
          const SizedBox(height: CareSyncSpacing.xs),
          Text(
            hasSearchQuery
                ? 'Try a different search term or filter.'
                : 'Upload your first prescription, lab report, or medical document to get started.',
            textAlign: TextAlign.center,
            style: CareSyncTypography.body,
          ),
        ],
      ),
    );
  }
}

class _UploadButton extends StatelessWidget {
  const _UploadButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return CareSyncButton(
      label: 'Upload Document',
      variant: CareSyncButtonVariant.outline,
      expanded: true,
      icon: const Icon(Icons.upload_file_outlined, size: 17),
      onPressed: onPressed,
    );
  }
}

class CareSyncIconButton extends StatelessWidget {
  const CareSyncIconButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.filled = false,
    this.tooltip,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final bool filled;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final Widget button = SizedBox(
      width: 36,
      height: 36,
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: Ink(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: filled ? null : CareSyncColors.surface,
            gradient: filled
                ? const LinearGradient(
                    colors: [
                      CareSyncColors.actionStart,
                      CareSyncColors.actionEnd,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                : null,
          ),
          child: InkWell(
            onTap: onPressed,
            child: Icon(
              icon,
              size: 17,
              color: filled ? CareSyncColors.surface : CareSyncColors.ink,
            ),
          ),
        ),
      ),
    );

    return tooltip == null ? button : Tooltip(message: tooltip!, child: button);
  }
}