import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:digitail_v1/actions/actions.dart';
import 'package:digitail_v1/generated/l10n.dart';
import '../reusable/action_bottom_sheet.dart';
import '../diary/diary_component.dart';

class DiaryDetailScreen extends StatefulWidget {
  final String diaryId;

  const DiaryDetailScreen({
    super.key,
    required this.diaryId,
  });

  @override
  State<DiaryDetailScreen> createState() => _DiaryDetailScreenState();
}

class _DiaryDetailScreenState extends State<DiaryDetailScreen> {
  Map<String, dynamic>? _diaryData;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchDiary();
  }

  Future<void> _fetchDiary() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    final resp = await getDiaryEntryByIdApi(widget.diaryId);

    if (!mounted) return;

    if (resp.success && resp.data != null) {
      setState(() {
        _diaryData = resp.data!;
        _isLoading = false;
      });
    } else {
      setState(() {
        _isLoading = false;
        _error = resp.message ?? S.of(context)!.petHistoryFailedToLoadDiary;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: const BackButton(color: Colors.black),
        title: Text(
          S.of(context)!.diaryUpdateTitle,
          style: const TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert, color: Colors.black),
            onPressed: _showDiaryOptionsBottomSheet,
          ),
        ],
      ),
      body: _isLoading
          ? _buildSkeletonLoader()
          : _error != null
              ? _buildErrorState()
              : _buildContent(context),
    );
  }

  void _showDiaryOptionsBottomSheet() {
    ActionBottomSheet.show(
      context: context,
      actions: [
        ActionItem(
          label: S.of(context)!.commonEdit,
          icon: Icons.edit,
          iconColor: const Color(0xFF00C2D1),
          onTap: () {
            Navigator.of(context).maybePop();
            _editDiary();
          },
        ),
        ActionItem(
          label: S.of(context)!.commonDelete,
          icon: Icons.delete_outline,
          iconColor: Colors.red,
          textColor: Colors.red,
          onTap: () {
            Navigator.of(context).maybePop();
            _confirmDeleteDiary();
          },
        ),
        ActionItem(
          label: S.of(context)!.commonCancel,
          icon: Icons.cancel,
          iconColor: Colors.grey,
          onTap: () {
            Navigator.of(context).maybePop();
          },
        ),
      ],
    );
  }

  // 🟢 NEW _editDiary implementation
  void _editDiary() async {
    if (_diaryData == null) return;

    final updated = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DiaryComponent(
          diaryData: _diaryData,
        ),
      ),
    );

    if (updated == true) {
      _fetchDiary();
    }
  }

  void _confirmDeleteDiary() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        title: Text(
          S.of(context)!.diaryDeleteTitle,
          style: const TextStyle(fontWeight: FontWeight.w700, color: Colors.black),
        ),
        content: Text(
          S.of(context)!.diaryDeleteConfirm,
          style: const TextStyle(color: Colors.black),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(S.of(context)!.commonCancel, style: const TextStyle(color: Colors.black)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _deleteDiary();
            },
            child: Text(
              S.of(context)!.commonDelete,
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteDiary() async {
    final diaryId = widget.diaryId;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    final resp = await deleteDiaryById(diaryId);

    if (!mounted) return;
    Navigator.pop(context); // close loader

    if (resp.success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(S.of(context)!.diaryDeletedSuccess),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context, true); // go back
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(resp.message ?? S.of(context)!.diaryDeleteFailed),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Widget _buildSkeletonLoader() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Date + Time row
          Row(
            children: [
              Container(
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 80,
                    height: 12,
                    color: Colors.grey.shade300,
                  ),
                  const SizedBox(height: 6),
                  Container(
                    width: 160,
                    height: 12,
                    color: Colors.grey.shade300,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          // Main Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(width: 80, height: 12, color: Colors.grey.shade300),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.grey.shade300,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      width: 120,
                      height: 18,
                      color: Colors.grey.shade300,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  width: 200,
                  height: 20,
                  color: Colors.grey.shade300,
                ),
                const SizedBox(height: 8),
                Container(
                  width: 120,
                  height: 14,
                  color: Colors.grey.shade300,
                ),
                const SizedBox(height: 12),
                const Divider(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      width: 120,
                      height: 12,
                      color: Colors.grey.shade300,
                    ),
                    Container(
                      width: 60,
                      height: 12,
                      color: Colors.grey.shade300,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(_error!, style: const TextStyle(color: Colors.red)),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _fetchDiary,
            child: Text(S.of(context)!.commonRetry),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    final diaryData = _diaryData!;
    final pet = diaryData['petId'];
    final category = diaryData['category'] ?? '';
    final title = diaryData['title'] ?? '';
    final entryDate = DateTime.parse(diaryData['entryDate']);
    final entryTime = diaryData['entryTime'] ?? '';
    final visibility = diaryData['visibility'] ?? 'private';

    final numeric = diaryData['numericValue'];
    final hasNumeric = numeric != null;

    final formattedDate =
        DateFormat('EEEE, MMMM d, yyyy').format(entryDate);

    final ownerName = diaryData['petId']?['owner']?['name'];

    final petPhotoUrl = pet?['photoUrl'];

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // DATE + TIME
          Row(
            children: [
              const Icon(Icons.calendar_today_outlined,
                  size: 18, color: Colors.grey),
              const SizedBox(width: 8),
              Text(
                '$entryTime\n$formattedDate',
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.black,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // CARD
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.grey.shade200),
              color: Colors.white,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // CATEGORY
                Row(
                  children: [
                    const Icon(Icons.star_border,
                        size: 18, color: Colors.grey),
                    const SizedBox(width: 6),
                    Text(
                      _capitalize(category),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // PET INFO (FIXED)
                Row(
                  children: [
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: Colors.grey.shade200,
                      backgroundImage: (petPhotoUrl != null && petPhotoUrl.isNotEmpty)
                          ? NetworkImage(
                              resolveMediaUrl(petPhotoUrl),
                            )
                          : null,
                      child: (petPhotoUrl == null || petPhotoUrl.isEmpty)
                          ? const Icon(Icons.pets, color: Colors.black)
                          : null,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      pet?['name'] ?? '',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Colors.black,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // TITLE
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: Colors.black,
                  ),
                ),

                const SizedBox(height: 6),

                // VALUE / NOTES
                if (hasNumeric)
                  Text(
                    '${numeric['integer']}.${numeric['decimal']} ${numeric['unit']}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: Colors.black,
                    ),
                  ),

                // NOTES (if available)
                if (diaryData['notes'] != null && diaryData['notes'].toString().isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    diaryData['notes'].toString(),
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.black87,
                    ),
                  ),
                ],

                // IMAGES (if available) - Check both 'files' array and 'photoUrl' field
                if ((diaryData['files'] != null && diaryData['files'] is List && (diaryData['files'] as List).isNotEmpty) ||
                    (diaryData['photoUrl'] != null && diaryData['photoUrl'].toString().isNotEmpty)) ...[
                  const SizedBox(height: 16),
                  _buildImagesSection(diaryData),
                ],

                const SizedBox(height: 12),
                const Divider(),

                // FOOTER
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      ownerName != null && ownerName.isNotEmpty
                          ? 'Added by $ownerName'
                          : 'Added by you',
                      style: const TextStyle(
                        fontSize: 13,
                        color: Colors.grey,
                      ),
                    ),
                    Row(
                      children: [
                        Text(
                          _capitalize(visibility),
                          style: const TextStyle(
                            fontSize: 13,
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Icon(
                          visibility == 'public'
                              ? Icons.lock_open
                              : Icons.lock_outline,
                          size: 16,
                          color: Colors.grey,
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _capitalize(String value) {
    if (value.isEmpty) return value;
    return value[0].toUpperCase() + value.substring(1);
  }

  Widget _buildImagesSection(Map<String, dynamic> diaryData) {
    List<String> imageUrls = [];
    
    // Check for files array first
    if (diaryData['files'] != null && diaryData['files'] is List) {
      final files = diaryData['files'] as List;
      imageUrls = files
          .where((file) => file is Map && file['url'] != null)
          .map((file) => file['url'] as String)
          .where((url) => url.isNotEmpty)
          .toList();
    }
    
    // If no files array or it's empty, check for photoUrl
    if (imageUrls.isEmpty && diaryData['photoUrl'] != null && diaryData['photoUrl'].toString().isNotEmpty) {
      imageUrls = [diaryData['photoUrl'].toString()];
    }

    if (imageUrls.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Images',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 100,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: imageUrls.length,
            itemBuilder: (context, index) {
              final imageUrl = imageUrls[index];
              final fullUrl = imageUrl.startsWith('http') || imageUrl.startsWith('https')
                  ? imageUrl
                  : '$mediaBaseUrl$imageUrl';
              
              return Container(
                width: 100,
                margin: EdgeInsets.only(
                  right: index < imageUrls.length - 1 ? 8 : 0,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: GestureDetector(
                    onTap: () {
                      // Show full screen image
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => _FullScreenImage(imageUrl: fullUrl),
                        ),
                      );
                    },
                    child: Image.network(
                      fullUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: Colors.grey.shade200,
                          child: const Icon(Icons.broken_image, color: Colors.grey),
                        );
                      },
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Container(
                          color: Colors.grey.shade200,
                          child: Center(
                            child: CircularProgressIndicator(
                              value: loadingProgress.expectedTotalBytes != null
                                  ? loadingProgress.cumulativeBytesLoaded /
                                      loadingProgress.expectedTotalBytes!
                                  : null,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

// Full screen image viewer
class _FullScreenImage extends StatelessWidget {
  final String imageUrl;

  const _FullScreenImage({required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Center(
        child: InteractiveViewer(
          child: Image.network(
            imageUrl,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) {
              return const Center(
                child: Icon(Icons.broken_image, color: Colors.white, size: 64),
              );
            },
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) return child;
              return Center(
                child: CircularProgressIndicator(
                  value: loadingProgress.expectedTotalBytes != null
                      ? loadingProgress.cumulativeBytesLoaded /
                          loadingProgress.expectedTotalBytes!
                      : null,
                  color: Colors.white,
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

// Helper for media URL resolution (single source of truth)
String resolveMediaUrl(String? path) {
  if (path == null || path.isEmpty) return '';
  return path.startsWith('http') ? path : '$mediaBaseUrl$path';
}
