import 'package:flutter/material.dart';

import 'package:digitail_v1/actions/actions.dart';
import 'package:digitail_v1/generated/l10n.dart';
import '../../main_screen/add_new_screen.dart';
import 'pet_profile_view.dart';
import '../diary/diary_details.dart';
import '../appointment/appointment_booking_screen.dart';

/// Helper for consistent pet image URL handling (see core prompt).
String resolveImage(String? url) {
  if (url == null || url.isEmpty) return '';
  return url.startsWith('http') ? url : '$mediaBaseUrl$url';
}

// === [STEP 1] Helper functions: category icon and weekday ===
IconData? _categoryIcon(String category) {
  switch (category.toLowerCase()) {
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
      return Icons.note;
  }
}

String _weekdayName(DateTime d) =>
    ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'][d.weekday - 1];

class PetHistoryComponent extends StatefulWidget {
  const PetHistoryComponent({super.key});

  @override
  State<PetHistoryComponent> createState() => _PetHistoryComponentState();
}

class _PetHistoryComponentState extends State<PetHistoryComponent> {
  int _selectedTab = 0; // 0: Profile, 1: Diary, 2: Records
  int _selectedPetIndex = 0;
  bool _showAllPets = true;

  List<String> _tabs(BuildContext context) => [
        S.of(context)!.petHistoryTabProfile,
        S.of(context)!.petHistoryTabDiary,
        S.of(context)!.petHistoryTabRecords,
      ];

  // API data
  List<Patient> _patients = [];
  bool _isLoading = false;
  String? _error;

  // Diary state
  List<Map<String, dynamic>> _diaries = [];
  bool _isDiaryLoading = false;
  String? _diaryError;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Rebuild whenever the locale changes
  }

  @override
  void initState() {
    super.initState();
    _fetchPatients();
  }

  Future<void> _fetchPatients() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    final resp = await getAllPatientsApi();
    if (!mounted) return;

    if (resp.success && resp.data != null) {
      setState(() {
        // Sort by createdAt (newest first)
        _patients = sortPetsByCreatedDate(resp.data!);
        _isLoading = false;
        if (_patients.isNotEmpty) {
          _selectedPetIndex = 0;
        }
      });
    } else {
      setState(() {
        _isLoading = false;
        _error = resp.message ?? S.of(context)!.petHistoryUnableToLoadPets;
      });
    }
  }

  // Diary API hookup
  Future<void> _fetchDiaries() async {
    setState(() {
      _isDiaryLoading = true;
      _diaryError = null;
    });

    final selectedPetId = _showAllPets ? null : _patients[_selectedPetIndex].id;

    final resp = await getAllDiaryEntriesApi(
      petId: selectedPetId,
    );

    if (!mounted) return;

    if (resp.success && resp.data != null) {
      setState(() {
        _diaries = resp.data!;
        _isDiaryLoading = false;
      });
    } else {
      setState(() {
        _isDiaryLoading = false;
        _diaryError = resp.message ?? S.of(context)!.petHistoryFailedToLoadDiary;
      });
    }
  }

  // Fetch a single diary entry detail by ID and navigate to details screen
  Future<void> _openDiaryDetail(BuildContext context, String diaryId) async {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DiaryDetailScreen(diaryId: diaryId),
      ),
    );
  }

  // DRY helper for pet selection changes
  void _onPetChanged({required bool allPets, int? index}) {
    setState(() {
      _showAllPets = allPets;
      if (index != null) _selectedPetIndex = index;
    });

    if (_selectedTab == 1) {
      _fetchDiaries();
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          const SizedBox(height: 16),
          _buildPetSelector(),
          const SizedBox(height: 20),
          _buildTabs(),
          const SizedBox(height: 16),
          Expanded(child: _buildContent()),
        ],
      ),
    );
  }

  Widget _buildPetSelector() {
    if (_isLoading) {
      return SizedBox(
        height: 85,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          physics: const ClampingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: 4, // Show 4 skeleton loaders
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

    if (_error != null) {
      return SizedBox(
        height: 85,
        child: Center(
          child: Text(
            _error!,
            style: const TextStyle(color: Colors.red),
          ),
        ),
      );
    }

    if (_patients.isEmpty) {
      return SizedBox(
        height: 85,
        child: Center(
          child: Text(
            S.of(context)!.petHistoryNoPetsFound,
            style: TextStyle(
              color: Colors.grey.shade700,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      );
    }

    final colors = <Color>[
      Colors.orange,
      Colors.purple,
      Colors.blue,
      Colors.green,
      Colors.teal,
      Colors.pink,
    ];

    return SizedBox(
      height: 85,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const ClampingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        // "All Pets" chip + each pet + "Add" button
        itemCount: _patients.length + 2,
        itemBuilder: (context, index) {
          // Last item -> Add button
          if (index == _patients.length + 1) {
            // Add button
            return GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const Scaffold(body: AddNewScreen()),
                  ),
                ).then((result) {
                  // Reload pets when returning from add pet screen
                  if (result == true && mounted) {
                    _fetchPatients();
                  }
                });
              },
              child: Container(
                margin: const EdgeInsets.only(right: 12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color.fromRGBO(0, 194, 209, 1),
                      ),
                      child: const Icon(
                        Icons.add,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      S.of(context)!.commonAdd,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          // First item -> "All Pets" chip
          if (index == 0) {
            final isSelected = _showAllPets;
            final color = const Color.fromRGBO(0, 194, 209, 1);
            return GestureDetector(
              onTap: () {
                _onPetChanged(allPets: true);
              },
              child: Container(
                margin: const EdgeInsets.only(right: 12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: color,
                          width: 2.5,
                        ),
                        color: Colors.white,
                      ),
                      child: ClipOval(
                        child: Container(
                          color: color.withOpacity(0.15),
                          child: Icon(
                            Icons.pets,
                            color: color,
                            size: 30,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      S.of(context)!.petHistoryAllPets,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: isSelected ? color : Colors.grey.shade700,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          // Pet chips start from index 1
          final patient = _patients[index - 1];
          final isSelected = !_showAllPets && _selectedPetIndex == (index - 1);
          final color = colors[(index - 1) % colors.length];
          return GestureDetector(
            onTap: () {
              _onPetChanged(allPets: false, index: index - 1);
            },
            child: Container(
              margin: const EdgeInsets.only(right: 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: color, width: 2.5),
                      color: Colors.white,
                    ),
                    child: ClipOval(
                      child: patient.photoUrl != null && patient.photoUrl!.isNotEmpty
                          ? Image.network(
                              resolveImage(patient.photoUrl),
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(
                                color: color.withOpacity(0.2),
                                child: Icon(Icons.pets, color: color, size: 30),
                              ),
                            )
                          : Container(
                              color: color.withOpacity(0.2),
                              child: Icon(Icons.pets, color: color, size: 30),
                            ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    patient.name,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: isSelected ? color : Colors.grey.shade700,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTabs() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: _tabs(context).asMap().entries.map((entry) {
          final index = entry.key;
          final tab = entry.value;
          final isSelected = _selectedTab == index;
          return Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() => _selectedTab = index);
                if (index == 1) {
                  _fetchDiaries(); // 🔥 CALL DIARY API
                }
              },
              child: Container(
                margin: EdgeInsets.only(
                  right: index < _tabs(context).length - 1 ? 8 : 0,
                ),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected
                      ? const Color.fromRGBO(0, 194, 209, 1)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  tab,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: isSelected ? Colors.white : Colors.grey.shade600,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return ListView.builder(
        physics: const ClampingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount: 2, // Show 2 skeleton health cards
        itemBuilder: (context, index) {
          return _buildSkeletonHealthCard();
        },
      );
    }

    if (_error != null) {
      return Center(
        child: Text(
          _error!,
          style: const TextStyle(color: Colors.red),
        ),
      );
    }

    if (_patients.isEmpty) {
      return Center(
        child: Text(
          S.of(context)!.petHistoryNoPetsToShow,
          style: const TextStyle(fontSize: 16, color: Colors.grey),
        ),
      );
    }

    if (_selectedTab == 0) {
      // Profile tab - show health cards
      if (_showAllPets) {
        return ListView.builder(
          physics: const ClampingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          itemCount: _patients.length,
          itemBuilder: (context, index) {
            return _HealthCard(
              patient: _patients[index],
              onPatientDeleted: _fetchPatients,
            );
          },
        );
      } else {
        final selectedPatient = _patients[_selectedPetIndex];
        return ListView(
          physics: const ClampingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          children: [
            _HealthCard(
              patient: selectedPatient,
              onPatientDeleted: _fetchPatients,
            ),
          ],
        );
      }
    } else if (_selectedTab == 1) {
      // Diary tab
      if (_isDiaryLoading) {
        // Skeleton list instead of CircularProgressIndicator
        return ListView.builder(
          physics: const ClampingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          itemCount: 3,
          itemBuilder: (_, __) => _buildDiarySkeletonCard(),
        );
      }

      if (_diaryError != null) {
        return Center(
          child: Text(
            _diaryError!,
            style: const TextStyle(color: Colors.red),
          ),
        );
      }

      if (_diaries.isEmpty) {
        return Center(
          child: Text(
            S.of(context)!.petHistoryUpToDate,
            style: const TextStyle(fontSize: 16, color: Colors.grey),
          ),
        );
      }

      // SIMPLE: ListView, each card shows its own date at left, no grouping, no slivers, no sticky
      return ListView.builder(
        physics: const ClampingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount: _diaries.length,
        itemBuilder: (context, index) {
          final diary = _diaries[index];

          final date = DateTime.tryParse(diary['entryDate'] ?? '');
          final pet = diary['petId'];
          final petName = pet is Map ? pet['name'] ?? '' : '';
          final petPhotoUrl = pet is Map ? pet['photoUrl'] ?? '' : '';

          String valueText = '';
          if (diary['numericValue'] != null) {
            final n = diary['numericValue'];
            var decimal = n['decimal'];
            if (decimal is double && decimal == decimal.toInt()) {
              decimal = decimal.toInt();
            }
            valueText =
                '${n['integer']}.${decimal}${n['unit'] != null && n['unit'].toString().isNotEmpty ? ' ${n['unit']}' : ''}';
          }

          return GestureDetector(
            onTap: () {
              final id = diary['_id']?.toString();
              if (id != null && id.isNotEmpty) {
                _openDiaryDetail(context, id);
              }
            },
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _DateColumn(date: date),
                const SizedBox(width: 12),
                Expanded(
                  child: _DiaryCard(
                    date: date,
                    category: diary['category'] ?? '',
                    title: diary['title'] ?? '',
                    notes: diary['notes'] ?? '',
                    time: diary['entryTime'] ?? '',
                    valueText: valueText,
                    petName: petName,
                    petPhotoUrl: petPhotoUrl,
                  ),
                ),
              ],
            ),
          );
        },
      );
    } else {
      // Records tab
      return Center(
        child: Text(
          S.of(context)!.petHistoryRecordsContent,
          style: const TextStyle(fontSize: 16, color: Colors.grey),
        ),
      );
    }
  }

  Widget _buildSkeletonHealthCard() {
    return Column(
        children: [
          // Top main card skeleton
          Container(
            margin: const EdgeInsets.only(bottom: 4),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 20,
                  offset: const Offset(0, 4),
                  spreadRadius: 0,
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.grey.shade300,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Container(
                                    height: 18,
                                    decoration: BoxDecoration(
                                      color: Colors.grey.shade300,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  width: 60,
                                  height: 28,
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade300,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Container(
                              height: 12,
                              width: 120,
                              decoration: BoxDecoration(
                                color: Colors.grey.shade300,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    height: 15,
                    width: 150,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    height: 14,
                    width: 200,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Bottom actions card skeleton
          Container(
            margin: const EdgeInsets.only(bottom: 20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 20,
                  offset: const Offset(0, 4),
                  spreadRadius: 0,
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: List.generate(3, (index) {
                  return Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 22,
                          height: 22,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.grey.shade300,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          height: 11,
                          width: 60,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade300,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ),
            ),
          ),
        ],
      );
  }

  // SKELETON FOR DIARY CARD LIST (matches timeline style)
  Widget _buildDiarySkeletonCard() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Left column (vertical date typography)
        Container(
          width: 48,
          height: 74,
          decoration: BoxDecoration(
            color: Colors.grey.shade300,
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        const SizedBox(width: 12),
        // Right card
        Expanded(
          child: Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                )
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Icon row
                Row(
                  children: [
                    Container(
                      width: 18,
                      height: 18,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      height: 10,
                      width: 60,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Container(
                  height: 20,
                  width: 60,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  height: 14,
                  width: 120,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(height: 10),
                Divider(height: 1, color: Colors.grey.shade200),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Container(
                      height: 12,
                      width: 60,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const Spacer(),
                    Container(
                      width: 36,
                      height: 28,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                )
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _HealthCard extends StatelessWidget {
  const _HealthCard({
    required this.patient,
    required this.onPatientDeleted,
  });

  final Patient patient;
  final VoidCallback onPatientDeleted;

  String _computeAge(String? birthDateIso) {
    if (birthDateIso == null || birthDateIso.isEmpty) return '—';
    try {
      final birth = DateTime.parse(birthDateIso);
      final now = DateTime.now();
      int years = now.year - birth.year;
      int months = now.month - birth.month;
      if (now.day < birth.day) {
        months -= 1;
      }
      if (months < 0) {
        years -= 1;
        months += 12;
      }
      if (years <= 0 && months <= 0) {
        return '0 months';
      } else if (years <= 0) {
        return '$months months';
      } else if (months <= 0) {
        return '$years years';
      } else {
        return '$years years $months months';
      }
    } catch (_) {
      return '—';
    }
  }

  @override
  Widget build(BuildContext context) {
    final String speciesName = patient.species.name.toUpperCase();
    final String breedsNames = patient.breeds.isNotEmpty
        ? patient.breeds.map((b) => b.name.toUpperCase()).join(' × ')
        : '';
    final String genderShort =
        (patient.gender ?? '').toLowerCase() == 'male' ? ' M' : ((
                    (patient.gender ?? '').toLowerCase() == 'female')
                ? ' F'
                : '');

    final String speciesBreedText = breedsNames.isNotEmpty
        ? '$speciesName ($breedsNames)$genderShort'
        : speciesName + genderShort;

    DateTime? birth;
    String birthFormatted = '';
    if (patient.birthDate != null && patient.birthDate!.isNotEmpty) {
      try {
        birth = DateTime.parse(patient.birthDate!);
        birthFormatted =
            '${birth.month.toString().padLeft(2, '0')}/${birth.day.toString().padLeft(2, '0')}/${birth.year}';
      } catch (_) {
        birthFormatted = '';
      }
    }

    final String ageText = birthFormatted.isNotEmpty
        ? '${_computeAge(patient.birthDate)} ($birthFormatted)'
        : _computeAge(patient.birthDate);

    final l10n = S.of(context)!;
    final String allergyText = (patient.allergies.isNotEmpty)
        ? '${l10n.petHistoryAllergicTo}: ${patient.allergies.join(', ')}'
        : l10n.petHistoryNoKnownAllergies;

    final String weightText =
        patient.weight != null ? '${patient.weight} Kg' : '-- Kg';

    return Column(
      children: [
        // Top main card
        Container(
          margin: const EdgeInsets.only(bottom: 4),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 20,
                offset: const Offset(0, 4),
                spreadRadius: 0,
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color(0xFF00C2D1),
                          width: 2.5,
                        ),
                        color: Colors.white,
                      ),
                      child: ClipOval(
                        child: patient.photoUrl != null && patient.photoUrl!.isNotEmpty
                            ? Image.network(
                                resolveImage(patient.photoUrl),
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Container(
                                  color: const Color(0xFF00C2D1).withOpacity(0.15),
                                  child: const Icon(
                                    Icons.pets,
                                    color: Color(0xFF00C2D1),
                                    size: 24,
                                  ),
                                ),
                              )
                            : Container(
                                color: const Color(0xFF00C2D1).withOpacity(0.15),
                                child: const Icon(
                                  Icons.pets,
                                  color: Color(0xFF00C2D1),
                                  size: 24,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  patient.name,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.black,
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE8F3FF),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  weightText,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black87,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            speciesBreedText,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey.shade500,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  ageText,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  allergyText,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFFFF3366),
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
        // Bottom actions card
        Container(
          margin: const EdgeInsets.only(bottom: 20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 20,
                offset: const Offset(0, 4),
                spreadRadius: 0,
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => AppointmentBookingScreen(
                            preSelectedPatientId: patient.id,
                          ),
                        ),
                      );
                    },
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.calendar_month_rounded,
                          color: Color(0xFF3B6FF5),
                          size: 22,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          S.of(context)!.petHistoryAddAppointment,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w400,
                            color: Colors.black87,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: InkWell(
                    onTap: () async {
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => PetProfileView(patientId: patient.id),
                        ),
                      );
                      // If pet was deleted, refetch the patients list
                      if (result == true) {
                        onPatientDeleted();
                      }
                    },
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.pets_rounded,
                          color: Color(0xFF3B6FF5),
                          size: 22,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          S.of(context)!.petHistoryViewProfile,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w400,
                            color: Colors.black87,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.medication_liquid_rounded,
                        color: Colors.grey.shade400,
                        size: 22,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        S.of(context)!.petHistoryNoMedications,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w400,
                          color: Colors.grey.shade400,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: TextStyle(
            fontSize: 11,
            color: Colors.grey.shade600,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: Colors.black87,
            letterSpacing: 0.1,
          ),
        ),
      ],
    );
  }
}

/// Date column shown for each diary event (NOT sticky/grouped!)
class _DateColumn extends StatelessWidget {
  final DateTime? date;
  const _DateColumn({this.date});

  static const _days = ['MON','TUE','WED','THU','FRI','SAT','SUN'];
  static const _months = ['JAN','FEB','MAR','APR','MAY','JUN','JUL','AUG','SEP','OCT','NOV','DEC'];

  @override
  Widget build(BuildContext context) {
    if (date == null) return const SizedBox(width: 48);

    return SizedBox(
      width: 48,
      child: Column(
        children: [
          Text(_days[date!.weekday - 1],
              style: const TextStyle(fontSize: 11, color: Colors.grey)),
          const SizedBox(height: 4),
          Text(
            date!.day.toString().padLeft(2, '0'),
            style: const TextStyle(fontSize: 22, color: Colors.black, fontWeight: FontWeight.bold),
          ),
          Text(
            _months[date!.month - 1],
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
          Text(
            date!.year.toString(),
            style: const TextStyle(
              fontSize: 10,
              color: Colors.black, // Changed color to black as requested
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// Timeline-style Diary Card (shows only the right side)
class _DiaryCard extends StatelessWidget {
  const _DiaryCard({
    required this.date,
    required this.category,
    required this.title,
    required this.notes,
    required this.time,
    required this.valueText,
    this.petName = '',
    this.petPhotoUrl = '',
  });

  final DateTime? date;
  final String category;
  final String title;
  final String notes;
  final String time;
  final String valueText;
  final String petName;
  final String petPhotoUrl;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top icon & category
          Row(
            children: [
              Icon(
                _categoryIcon(category),
                size: 18,
                color: const Color(0xFF3B6FF5),
              ),
              const SizedBox(width: 6),
              Text(
                category.toUpperCase(),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          if (title.isNotEmpty)
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Colors.black,
              ),
            ),

          if (valueText.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              valueText,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Colors.black,
              ),
            ),
          ],

          if (notes.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              notes,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.black87,
              ),
            ),
          ],

          const SizedBox(height: 10),
          const Divider(height: 1),
          const SizedBox(height: 8),

          // Time + pet image
          Row(
            children: [
              Text(
                time,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                ),
              ),
              const Spacer(),
              if (petPhotoUrl.isNotEmpty)
                CircleAvatar(
                  radius: 14,
                  backgroundImage: NetworkImage(
                    petPhotoUrl.startsWith('http')
                        ? petPhotoUrl
                        : '$mediaBaseUrl$petPhotoUrl',
                  ),
                )
              else if (petName.isNotEmpty)
                CircleAvatar(
                  radius: 14,
                  backgroundColor: Colors.grey.shade300,
                  child: Text(
                    petName[0].toUpperCase(),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.black54,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
