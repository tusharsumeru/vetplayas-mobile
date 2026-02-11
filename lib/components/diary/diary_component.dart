import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import '../../generated/l10n.dart';
import '../../utils/format_settings.dart';
import '../../actions/actions.dart';
import '../reusable/bottom_sheet_dropdown.dart';

class DiaryComponent extends StatefulWidget {
  final Map<String, dynamic>? diaryData; // null = create, not null = edit

  const DiaryComponent({
    super.key,
    this.diaryData,
  });

  bool get isEdit => diaryData != null;

  @override
  State<DiaryComponent> createState() => _DiaryComponentState();
}

class _DiaryComponentState extends State<DiaryComponent> {
  late List<String> _tabs;

  int _selectedTab = 0;
  bool _isPublic = true;

  String? _selectedService;
  List<Patient> _pets = [];
  String? _selectedPetId;
  bool _isLoadingPets = false;
  final List<String> _services = const [
    'Vaccination',
    'Deworming',
    'Check-up',
    'Surgery',
    'Dental',
  ];

  // TextEditingControllers for each tab
  final Map<int, TextEditingController> _titleControllers = {};
  final Map<int, TextEditingController> _notesControllers = {};
  final Map<int, TextEditingController> _numberControllers = {};

  // Date, Time, and Files storage for each tab
  final Map<int, DateTime> _selectedDates = {};
  final Map<int, TimeOfDay> _selectedTimes = {};
  final Map<int, List<String>> _tabFiles = {};
  final ImagePicker picker = ImagePicker();

  // --- BEGIN: Wheel state (picker) ---
  int _intValue = 0;
  int _decimalValue = 0;

  late FixedExtentScrollController _intController;
  late FixedExtentScrollController _decimalController;
  // --- END: Wheel state (picker) ---

  // --- Diary Saving State ---
  bool _isSaving = false;
  String? _saveError;
  // --- END: Diary Saving State ---

  @override
  void initState() {
    super.initState();
    _tabs = [
      'general',
      'medical',
      'weight',
      'temperature',
      'water',
      'food',
      'potty',
      'grooming',
      'behaviour',
      'other',
    ];
    for (int i = 0; i < _tabs.length; i++) {
      _titleControllers[i] = TextEditingController();
      _notesControllers[i] = TextEditingController();
      _numberControllers[i] = TextEditingController();
      _selectedDates[i] = DateTime.now();
      _selectedTimes[i] = TimeOfDay.now();
      _tabFiles[i] = [];
    }
    _intController = FixedExtentScrollController(initialItem: _intValue);
    _decimalController = FixedExtentScrollController(
      initialItem: _decimalValue,
    );
    _fetchPets();

    // Prefill if editing diary
    if (widget.isEdit) {
      _prefillDiaryData(widget.diaryData!);
    }
  }

  void _prefillDiaryData(Map<String, dynamic> diary) {
    final category = diary['category'];
    final tabIndex = _tabs.indexOf(category);
    if (tabIndex == -1) return;

    _selectedTab = tabIndex;

    // petId may sometimes be a map containing _id
    final petId = diary['petId'];
    if (petId is Map && petId.containsKey('_id')) {
      _selectedPetId = petId['_id'];
    } else if (petId is String) {
      _selectedPetId = petId;
    }

    _isPublic = diary['visibility'] == 'public';

    _titleControllers[tabIndex]?.text = diary['title'] ?? '';
    _notesControllers[tabIndex]?.text = diary['notes'] ?? '';

    // Date
    final entryDate = diary['entryDate'];
    if (entryDate != null && entryDate is String && entryDate.isNotEmpty) {
      try {
        final date = DateTime.parse(entryDate);
        _selectedDates[tabIndex] = date;
      } catch (_) {}
    }

    // Time
    final entryTime = diary['entryTime'] ?? '00:00';
    final timeParts = entryTime.split(':');
    if (timeParts.length >= 2) {
      try {
        final hour = int.parse(timeParts[0]);
        final min = int.parse(timeParts[1]);
        _selectedTimes[tabIndex] = TimeOfDay(hour: hour, minute: min);
      } catch (_) {}
    }

    // Numeric
    final numeric = diary['numericValue'];
    if (numeric != null && numeric is Map) {
      _intValue = numeric['integer'] ?? 0;
      _decimalValue = numeric['decimal'] ?? 0;

      // FIX: Re-create controllers so wheels reflect updated value (important fix)
      _intController = FixedExtentScrollController(initialItem: _intValue);
      _decimalController = FixedExtentScrollController(initialItem: _decimalValue);
    }

    // Medical service
    if (category == 'medical') {
      _selectedService = diary['service'];
    }

    // Files - Check both 'files' array and 'photoUrl' field
    if (diary['files'] is List) {
      _tabFiles[tabIndex] = (diary['files'] as List)
          .map((e) => (e is Map && e['url'] != null) ? e['url'] as String : '')
          .where((e) => e.isNotEmpty)
          .toList();
    } else if (diary['photoUrl'] != null && diary['photoUrl'].toString().isNotEmpty) {
      // If photoUrl exists, add it to the files list
      final photoUrl = diary['photoUrl'].toString();
      _tabFiles[tabIndex] = [photoUrl];
    }

    // Ensure UI refresh for pets & others after prefilling (safe, frame-aware)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      setState(() {});
    });
  }

  Future<void> _fetchPets() async {
    setState(() {
      _isLoadingPets = true;
    });

    final resp = await getAllPatientsApi();
    if (!mounted) return;

    if (resp.success && resp.data != null) {
      setState(() {
        // Sort by createdAt (newest first)
        _pets = sortPetsByCreatedDate(resp.data!);
        _isLoadingPets = false;
        if (_pets.isNotEmpty) {
          if (_selectedPetId == null) {
            _selectedPetId = _pets.first.id;
          }
        }
      });
    } else {
      setState(() {
        _isLoadingPets = false;
      });
    }
  }

  @override
  void dispose() {
    // Dispose all controllers
    for (var controller in _titleControllers.values) {
      controller.dispose();
    }
    for (var controller in _notesControllers.values) {
      controller.dispose();
    }
    for (var controller in _numberControllers.values) {
      controller.dispose();
    }
    _intController.dispose();
    _decimalController.dispose();
    super.dispose();
  }

  // --- Diary Save Action Integration ---
  Future<void> _saveDiaryEntry() async {
    setState(() {
      _isSaving = true;
      _saveError = null;
    });

    final petId = _selectedPetId;
    if (!widget.isEdit && petId == null) {
      setState(() {
        _isSaving = false;
        _saveError = 'Please select a pet.';
      });
      return;
    }

    final tab = _tabs[_selectedTab];
    final title = _titleControllers[_selectedTab]?.text.trim() ?? "";
    final notes = _notesControllers[_selectedTab]?.text.trim() ?? "";
    final date = _selectedDates[_selectedTab];
    final time = _selectedTimes[_selectedTab];

    final files = _tabFiles[_selectedTab] ?? [];
    final String visibility = _isPublic ? 'public' : 'private';

    try {
      final resp = widget.isEdit
          ? await updateDiaryEntryById(
              diaryId: widget.diaryData!['_id'],
              
              title: title,
              notes: notes,
              service: tab == 'medical' ? _selectedService : null,
              integerValue: _intValue,
              decimalValue: _decimalValue,
              unit: tab == 'weight'
                  ? 'kg'
                  : tab == 'temperature'
                      ? '°C'
                      : 'ml',
              // FIX: Always send non-null entryDate/entryTime for edit
              entryDate: date?.toIso8601String() ?? widget.diaryData!['entryDate'],
              entryTime: time?.format(context) ?? widget.diaryData!['entryTime'],
              visibility: visibility,
              filePaths: files,
            )
          : await createDiaryEntry(
              petId: petId!,
              category: tab,
              title: title,
              notes: notes,
              service: tab == 'medical' ? _selectedService : null,
              integerValue: _intValue,
              decimalValue: _decimalValue,
              unit: tab == 'weight'
                  ? 'kg'
                  : tab == 'temperature'
                      ? '°C'
                      : 'ml',
              filePaths: files,
              entryDate: date?.toIso8601String() ?? '',
              entryTime: time?.format(context) ?? '',
              visibility: visibility,
            );
      if (!mounted) return;
      if ((resp.success)) {
        Navigator.pop(context, true); // Return true to signal refresh if needed
      } else {
        setState(() {
          _isSaving = false;
          _saveError = resp.message ??
              (widget.isEdit
                  ? 'Failed to update diary entry'
                  : 'Failed to save diary entry');
        });
      }
    } catch (e) {
      setState(() {
        _isSaving = false;
        _saveError = e.toString();
      });
    }
  }
  // --- END: Diary Save Action Integration ---

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          if (_saveError != null) // Show error if any
            Container(
              width: double.infinity,
              color: Colors.red.shade50,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(
                _saveError!,
                style: const TextStyle(color: Colors.red),
              ),
            ),
          Expanded(
            child: AbsorbPointer(
              absorbing: _isSaving,
              child: Stack(
                children: [
                  SingleChildScrollView(
                    physics: const ClampingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _sectionLabel(S.of(context)!.diaryWhoIsItFor),
                        const SizedBox(height: 8),
                        _buildPetRow(),
                        if (widget.isEdit)
                          Padding(
                            padding: const EdgeInsets.only(top: 6.0, bottom: 2.0),
                            child: Text(
                              'Pet and category cannot be changed',
                              style: TextStyle(fontSize: 12, color: Colors.grey),
                            ),
                          ),
                        const SizedBox(height: 12),
                        _buildTabSelector(),
                        const SizedBox(height: 16),
                        _buildDynamicFields(),
                        const SizedBox(height: 16),
                        _buildFilesSection(),
                        const SizedBox(height: 16),
                        _buildDateTimeRow(),
                        const SizedBox(height: 16),
                        _buildTypeSelector(),
                        const SizedBox(height: 12),
                        Text(
                          S.of(context)!.diaryPublicDesc,
                          style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                        ),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                  if (_isSaving)
                    Container(
                      color: Colors.white.withOpacity(0.6),
                      child: const Center(
                        child: CircularProgressIndicator(),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.only(top: 24),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          children: [
            IconButton(
              icon: const Icon(Icons.close, size: 24, color: Colors.black87),
              onPressed: () => Navigator.pop(context),
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                widget.isEdit ? S.of(context)!.diaryUpdateTitle : S.of(context)!.diaryAddTitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: Colors.black87,
                ),
              ),
            ),
            const SizedBox(width: 4),
            TextButton(
              onPressed: _isSaving ? null : _saveDiaryEntry,
              child: _isSaving
                  ? SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.3,
                        valueColor: AlwaysStoppedAnimation(Color(0xFF1E88E5)),
                      ),
                    )
                  : Text(
                      widget.isEdit ? S.of(context)!.diaryUpdateButton : S.of(context)!.diarySave,
                      style: const TextStyle(
                        color: Color(0xFF1E88E5),
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPetRow() {
    if (_isLoadingPets) {
      return SizedBox(
        height: 85,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          physics: const ClampingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: 3, // Show 3 skeleton loaders
          itemBuilder: (context, index) {
            return Container(
              margin: const EdgeInsets.only(right: 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.grey.shade300,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    width: 50,
                    height: 11,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      );
    }

    if (_pets.isEmpty) {
      return SizedBox(
        height: 85,
        child: Center(
          child: Text(
            'No pets found',
            style: TextStyle(color: Colors.grey.shade600),
          ),
        ),
      );
    }

    final colors = <Color>[
      const Color(0xFF4E6BDF),
      const Color(0xFFE0E6F6),
      Colors.orange,
      Colors.purple,
      Colors.blue,
      Colors.green,
    ];

    return SizedBox(
      height: 85,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const ClampingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _pets.length,
        itemBuilder: (context, index) {
          final pet = _pets[index];
          final color = colors[index % colors.length];
          final isSelected = _selectedPetId == pet.id;
          final hasPhoto = pet.photoUrl != null && pet.photoUrl!.isNotEmpty;
          
          return Container(
            margin: const EdgeInsets.only(right: 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Opacity(
                  opacity: widget.isEdit ? 0.6 : 1,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(48),
                    onTap: widget.isEdit ? null : () => setState(() => _selectedPetId = pet.id),
                    child: Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isSelected
                              ? const Color(0xFF4E6BDF)
                              : Colors.grey.shade300,
                          width: isSelected ? 2.5 : 1.5,
                        ),
                        color: Colors.white,
                      ),
                      child: ClipOval(
                        child: hasPhoto
                            ? Image.network(
                                pet.photoUrl!,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Container(
                                  color: color.withOpacity(0.2),
                                  child: Icon(
                                    Icons.pets,
                                    color: color,
                                    size: 30,
                                  ),
                                ),
                              )
                            : Container(
                                color: color.withOpacity(0.2),
                                child: Icon(
                                  Icons.pets,
                                  color: color,
                                  size: 30,
                                ),
                              ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  pet.name,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildTabSelector() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const ClampingScrollPhysics(),
      child: Row(
        children: List.generate(_tabs.length, (index) {
          final isSelected = _selectedTab == index;
          final icon = _tabIcon(index);
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Opacity(
              opacity: widget.isEdit && !isSelected ? 0.4 : 1,
              child: InkWell(
                borderRadius: BorderRadius.circular(30),
                onTap: widget.isEdit ? null : () => setState(() => _selectedTab = index),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0xFF4E6BDF) : Colors.white,
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(
                      color: isSelected
                          ? const Color(0xFF4E6BDF)
                          : Colors.grey.shade400,
                      width: 1.1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (icon != null) ...[
                        Icon(
                          icon,
                          size: 18,
                          color: isSelected ? Colors.white : Colors.grey.shade700,
                        ),
                        const SizedBox(width: 6),
                      ],
                      Text(
                        _tabLabel(_tabs[index]),
                        style: TextStyle(
                          color: isSelected ? Colors.white : Colors.grey.shade700,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildDynamicFields() {
    final currentTab = _tabs[_selectedTab];
    final fields = <Widget>[];
    final settings = FormatSettings();

    void addTitle() {
      fields.add(_sectionLabel(S.of(context)!.diaryTitleLabel));
      fields.add(_textField(hint: S.of(context)!.diaryTitleHint));
      fields.add(const SizedBox(height: 14));
    }

    switch (currentTab) {
      case 'medical':
        fields.add(
          BottomSheetDropdown(
            label: S.of(context)!.diaryServiceLabel,
            value: _selectedService,
            options: _services,
            onChanged: (val) => setState(() => _selectedService = val),
            hint: S.of(context)!.diaryServiceHint,
          ),
        );
        fields.add(const SizedBox(height: 14));
        addTitle();
        fields.add(_sectionLabel(S.of(context)!.diaryNotesLabel));
        fields.add(_multilineField(hint: S.of(context)!.diaryNotesHint));
        break;
      case 'weight':
        addTitle();
        fields.add(_sectionLabel(S.of(context)!.diaryWeight));
        fields.add(_numberRow(unit: settings.weightUnit));
        break;
      case 'temperature':
        addTitle();
        fields.add(_sectionLabel(S.of(context)!.diaryTemperature));
        fields.add(_numberRow(unit: settings.temperatureUnit));
        break;
      case 'water':
        addTitle();
        fields.add(_sectionLabel(S.of(context)!.diaryWater));
        fields.add(_numberRow(unit: settings.liquidUnit));
        break;
      case 'food':
      case 'potty':
      case 'grooming':
      case 'behaviour':
      case 'other':
        addTitle();
        fields.add(_sectionLabel(S.of(context)!.diaryNotesLabel));
        fields.add(_multilineField(hint: S.of(context)!.diaryNotesHint));
        break;
      default:
        addTitle();
        fields.add(_sectionLabel(S.of(context)!.diaryNotesLabel));
        fields.add(_multilineField(hint: S.of(context)!.diaryNotesHint));
    }

    return Column(children: fields);
  }

  Widget _buildFilesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionLabel(S.of(context)!.diaryAddFiles,
            color: const Color(0xFF4E6BDF)),
        const SizedBox(height: 10),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Picker buttons on the left
            Row(
              children: [
                _fileButton(
                  Icons.photo_camera_outlined,
                  S.of(context)!.diaryPhotoVideo,
                  onTap: _showImageSourceSheet,
                ),
                const SizedBox(width: 12),
                _fileButton(
                  Icons.insert_drive_file,
                  'Select File',
                  onTap: _pickFile,
                ),
              ],
            ),
            // Image previews on the right
            if (_tabFiles[_selectedTab]!.isNotEmpty) ...[
              const SizedBox(width: 12),
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _tabFiles[_selectedTab]!
                        .map(
                          (file) => Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: _buildFilePreview(file),
                          ),
                        )
                        .toList(),
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  void _showImageSourceSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: Text(S.of(context)!.diaryTakePhoto),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: Text(S.of(context)!.diaryChooseFromGallery),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    final XFile? image = await picker.pickImage(
      source: source,
      imageQuality: 85,
      maxWidth: 1200,
    );

    if (image != null) {
      setState(() {
        _tabFiles[_selectedTab] = [
          ..._tabFiles[_selectedTab]!,
          image.path,
        ];
      });
    }
  }

  Future<void> _pickFile() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.any,
        allowMultiple: false,
      );

      if (result != null && result.files.single.path != null) {
        setState(() {
          _tabFiles[_selectedTab] = [
            ..._tabFiles[_selectedTab]!,
            result.files.single.path!,
          ];
        });
      }
    } catch (e) {
      // Handle error silently or show a message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${S.of(context)!.diaryErrorSelectingFile}: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Widget _buildDateTimeRow() {
    final settings = FormatSettings();
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionLabel(S.of(context)!.diaryDateLabel,
                  color: const Color(0xFF4E6BDF)),
              const SizedBox(height: 8),
              _pickerBox(
                label: settings.formatDateString(_selectedDates[_selectedTab]!),
                onTap: _pickDate,
                icon: Icons.calendar_today,
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(
          width: 160,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionLabel(S.of(context)!.diaryTimeLabel,
                  color: const Color(0xFF4E6BDF)),
              const SizedBox(height: 8),
              _pickerBox(
                label: settings.formatTimeString(_selectedTimes[_selectedTab]!),
                onTap: _pickTime,
                icon: Icons.access_time,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTypeSelector() {
    return Row(
      children: [
        _pillToggle(
          label: S.of(context)!.diaryTypePublic,
          selected: _isPublic,
          onTap: () => setState(() => _isPublic = true),
        ),
        const SizedBox(width: 8),
        _pillToggle(
          label: S.of(context)!.diaryTypePrivate,
          selected: !_isPublic,
          onTap: () => setState(() => _isPublic = false),
        ),
      ],
    );
  }

  Widget _sectionLabel(String text, {Color? color}) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        text,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: color ?? const Color(0xFF4E6BDF),
        ),
      ),
    );
  }

  Widget _textField({required String hint}) {
    return TextField(
      controller: _titleControllers[_selectedTab],
      textAlign: TextAlign.start,
      enableInteractiveSelection: true,
      style: const TextStyle(
        fontSize: 16,
        color: Colors.black87,
        fontWeight: FontWeight.w500,
      ),
      decoration: InputDecoration(
        hintText: hint,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey.shade400, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFF4E6BDF), width: 1.5),
        ),
      ),
    );
  }

  Widget _multilineField({required String hint}) {
    return SizedBox(
      height: 100,
      child: TextField(
        controller: _notesControllers[_selectedTab],
        maxLines: null,
        expands: true,
        enableInteractiveSelection: true,
        textAlignVertical: TextAlignVertical.top,
        textAlign: TextAlign.start,
        scrollPhysics: const ClampingScrollPhysics(),
        style: const TextStyle(
          fontSize: 16,
          color: Colors.black87,
          fontWeight: FontWeight.w500,
        ),
        decoration: InputDecoration(
          hintText: hint,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: Colors.grey.shade400, width: 1),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Color(0xFF4E6BDF), width: 1.5),
          ),
        ),
      ),
    );
  }

  IconData? _tabIcon(int index) {
    switch (_tabs[index]) {
      case 'general':
        return Icons.auto_awesome;
      case 'medical':
        return Icons.favorite_border;
      case 'weight':
        return Icons.lock_outline;
      case 'temperature':
        return Icons.thermostat;
      case 'water':
        return Icons.opacity;
      case 'food':
        return Icons.restaurant_menu;
      case 'potty':
        return Icons.pets;
      case 'grooming':
        return Icons.cut;
      case 'behaviour':
        return Icons.psychology_outlined;
      case 'other':
        return Icons.more_horiz;
      default:
        return null;
    }
  }

  String _tabLabel(String key) {
    switch (key) {
      case 'general':
        return S.of(context)!.diaryGeneral;
      case 'medical':
        return S.of(context)!.diaryMedical;
      case 'weight':
        return S.of(context)!.diaryWeight;
      case 'temperature':
        return S.of(context)!.diaryTemperature;
      case 'water':
        return S.of(context)!.diaryWater;
      case 'food':
        return S.of(context)!.diaryFood;
      case 'potty':
        return S.of(context)!.diaryPotty;
      case 'grooming':
        return S.of(context)!.diaryGrooming;
      case 'behaviour':
        return S.of(context)!.diaryBehaviour;
      case 'other':
        return S.of(context)!.diaryOther;
      default:
        return key;
    }
  }

  Widget _dropdownField({
    required String? value,
    required List<String> items,
    required String hint,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade400, width: 1),
      ),
      child: DropdownButton<String>(
        value: value != null && items.contains(value) ? value : null,
        isExpanded: true,
        underline: const SizedBox.shrink(),
        hint: Text(hint, style: TextStyle(color: Colors.grey.shade600)),
        items: items
            .map((e) => DropdownMenuItem(value: e, child: Text(e)))
            .toList(),
        onChanged: onChanged,
      ),
    );
  }

  Widget _numberRow({required String unit}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        _styledWheelPicker(
          controller: _intController,
          value: _intValue,
          min: 0,
          max: 250,
          width: 70,
          onChanged: (v) => setState(() => _intValue = v),
        ),
        const SizedBox(width: 4),
        const Padding(
          padding: EdgeInsets.only(bottom: 0),
          child: Text(
            '.',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
          ),
        ),
        const SizedBox(width: 4),
        _styledWheelPicker(
          controller: _decimalController,
          value: _decimalValue,
          min: 0,
          max: 99,
          width: 60,
          padZero: true,
          onChanged: (v) => setState(() => _decimalValue = v),
        ),
        const SizedBox(width: 8),
        Text(
          unit,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }

  Widget _styledWheelPicker({
    required FixedExtentScrollController controller,
    required int value,
    required int min,
    required int max,
    required double width,
    bool padZero = false,
    required ValueChanged<int> onChanged,
  }) {
    return SizedBox(
      width: width,
      height: 80,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            bottom: 24,
            left: 0,
            right: 0,
            child: Divider(thickness: 1.5, color: Colors.grey.shade300),
          ),
          ShaderMask(
            shaderCallback: (rect) {
              return const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  Colors.black,
                  Colors.black,
                  Colors.transparent,
                ],
                stops: [0.0, 0.25, 0.75, 1.0],
              ).createShader(rect);
            },
            blendMode: BlendMode.dstIn,
            child: ListWheelScrollView.useDelegate(
              controller: controller,
              physics: const FixedExtentScrollPhysics(),
              diameterRatio: 1.2,
              perspective: 0.003,
              itemExtent: 32,
              onSelectedItemChanged: (index) {
                onChanged(index + min);
              },
              childDelegate: ListWheelChildBuilderDelegate(
                childCount: max - min + 1,
                builder: (context, index) {
                  final v = index + min;
                  final isSelected = v == value;
                  final text = padZero ? v.toString().padLeft(2, '0') : '$v';

                  return Center(
                    child: Text(
                      text,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: isSelected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: isSelected
                            ? Colors.black87
                            : Colors.grey.shade400,
                        letterSpacing: 0.3,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _numberBox(String value) {
    return Container(
      height: 44,
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade400, width: 1.4),
        ),
      ),
      child: TextField(
        controller: _numberControllers[_selectedTab],
        textAlign: TextAlign.center,
        keyboardType: TextInputType.number,
        enableInteractiveSelection: true,
        decoration: const InputDecoration(
          border: InputBorder.none,
          contentPadding: EdgeInsets.zero,
        ),
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: Colors.black87,
        ),
      ),
    );
  }

  Widget _fileButton(
    IconData icon,
    String label, {
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: const Color(0xFFF1F2F5),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: Colors.grey.shade600, size: 26),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: Colors.grey.shade700,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _pickerBox({required String label, required VoidCallback onTap, IconData? icon}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey.shade300, width: 1),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Colors.black87,
                ),
              ),
            ),
            Icon(
              icon ?? Icons.arrow_drop_down,
              color: Colors.grey.shade600,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  Widget _pillToggle({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF4E6BDF) : Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: selected ? const Color(0xFF4E6BDF) : Colors.grey.shade400,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : Colors.black87,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  Future<void> _pickDate() async {
    final result = await showDatePicker(
      context: context,
      initialDate: _selectedDates[_selectedTab]!,
      firstDate: DateTime(2015),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF4E6BDF),
              onPrimary: Colors.white,
              onSurface: Colors.black87,
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF4E6BDF),
              ),
            ),
          ),
          child: child!,
        );
      },
    );
    if (result != null) {
      setState(() => _selectedDates[_selectedTab] = result);
    }
  }

  Future<void> _pickTime() async {
    final result = await showTimePicker(
      context: context,
      initialTime: _selectedTimes[_selectedTab]!,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF4E6BDF),
              onPrimary: Colors.white,
              onSurface: Colors.black87,
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF4E6BDF),
              ),
            ),
          ),
          child: child!,
        );
      },
    );
    if (result != null) {
      setState(() => _selectedTimes[_selectedTab] = result);
    }
  }

  bool _isImageFile(String path) {
    final extension = path.toLowerCase().split('.').last;
    return ['jpg', 'jpeg', 'png', 'gif', 'webp'].contains(extension);
  }

  Widget _buildFilePreview(String filePath) {
    final isImage = _isImageFile(filePath);
    // Check if it's a network URL, server path, or local file path
    // Server paths start with '/' (e.g., "/uploads/...")
    // Network URLs start with 'http' or 'https'
    // Local files are everything else (absolute paths like "/Users/..." or relative paths)
    final isNetworkUrl = filePath.startsWith('http') || filePath.startsWith('https');
    final isServerPath = !isNetworkUrl && filePath.startsWith('/') && !filePath.startsWith('/Users') && !filePath.startsWith('/var');
    final isLocalFile = !isNetworkUrl && !isServerPath && filePath.isNotEmpty;
    
    return Stack(
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: isImage
                ? (isNetworkUrl || isServerPath)
                    ? Image.network(
                        isNetworkUrl
                            ? filePath
                            : '$mediaBaseUrl$filePath',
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
                      )
                    : isLocalFile
                        ? Image.file(
                            File(filePath),
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                color: Colors.grey.shade200,
                                child: const Icon(Icons.broken_image, color: Colors.grey),
                              );
                            },
                          )
                        : Container(
                            color: Colors.grey.shade200,
                            child: const Icon(Icons.broken_image, color: Colors.grey),
                          )
                : Container(
                    color: Colors.grey.shade200,
                    child: const Icon(Icons.insert_drive_file, color: Colors.grey),
                  ),
          ),
        ),
        Positioned(
          top: -4,
          right: -4,
          child: GestureDetector(
            onTap: () {
              setState(() {
                _tabFiles[_selectedTab] =
                    List.of(_tabFiles[_selectedTab]!)
                      ..remove(filePath);
              });
            },
            child: Container(
              width: 24,
              height: 24,
              decoration: const BoxDecoration(
                color: Colors.red,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.close,
                color: Colors.white,
                size: 16,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
