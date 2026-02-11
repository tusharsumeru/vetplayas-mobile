import 'package:flutter/material.dart';
import 'package:digitail_v1/actions/actions.dart';
import 'package:digitail_v1/generated/l10n.dart';
import 'package:share_plus/share_plus.dart';
import 'edit_pet_profile.dart';
import '../reusable/action_bottom_sheet.dart';

class PetProfileView extends StatefulWidget {
  final String patientId;

  const PetProfileView({
    super.key,
    required this.patientId,
  });

  @override
  State<PetProfileView> createState() => _PetProfileViewState();
}

class _PetProfileViewState extends State<PetProfileView> {
  Patient? _patient;
  bool _isLoading = true;
  String? _error;
  int _selectedTab = 0; // 0: Overview, 1: Preventive, 2: Medications, 3: Plans

  @override
  void initState() {
    super.initState();
    _fetchPatient();
  }

  Future<void> _fetchPatient() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    final resp = await getPatientById(widget.patientId);
    if (!mounted) return;

    if (resp.success && resp.data != null) {
      setState(() {
        _patient = resp.data;
        _isLoading = false;
      });
    } else {
      setState(() {
        _isLoading = false;
        _error = resp.message ?? S.of(context)!.petProfileLoadFailed;
      });
    }
  }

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
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          S.of(context)!.petProfileHealthCard,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert, color: Colors.black87),
            onPressed: _showOptionsBottomSheet,
          ),
        ],
      ),
      body: _isLoading
          ? _buildSkeletonLoader()
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _error!,
                        style: const TextStyle(color: Colors.red),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _fetchPatient,
                        child: Text(S.of(context)!.commonRetry),
                      ),
                    ],
                  ),
                )
              : _patient == null
                  ? Center(child: Text(S.of(context)!.petProfileNoPatientData))
                  : SingleChildScrollView(
                      child: Column(
                        children: [
                          const SizedBox(height: 16),
                          // Pet Profile Card
                          _buildProfileCard(),
                          const SizedBox(height: 12),
                          // Navigation Tabs Card
                          _buildTabsCard(),
                          const SizedBox(height: 12),
                          // Health Details Card
                          _buildHealthCard(),
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
    );
  }

  Widget _buildSkeletonLoader() {
    return SingleChildScrollView(
      child: Column(
        children: [
          const SizedBox(height: 16),
          // Pet Profile Card Skeleton
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.grey.shade300,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              height: 22,
                              width: 150,
                              decoration: BoxDecoration(
                                color: Colors.grey.shade300,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              height: 14,
                              width: 120,
                              decoration: BoxDecoration(
                                color: Colors.grey.shade300,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        height: 11,
                                        width: 50,
                                        decoration: BoxDecoration(
                                          color: Colors.grey.shade300,
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Container(
                                        height: 15,
                                        width: 60,
                                        decoration: BoxDecoration(
                                          color: Colors.grey.shade300,
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 24),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        height: 11,
                                        width: 40,
                                        decoration: BoxDecoration(
                                          color: Colors.grey.shade300,
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Container(
                                        height: 15,
                                        width: 80,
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
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          // Navigation Tabs Card Skeleton
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                children: List.generate(4, (index) {
                  return Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.grey.shade300,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          height: 10,
                          width: 50,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade300,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          height: 2,
                          width: double.infinity,
                          color: Colors.transparent,
                        ),
                      ],
                    ),
                  );
                }),
              ),
            ),
          ),
          const SizedBox(height: 12),
          // Health Details Card Skeleton
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 12,
                    width: 60,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(height: 20),
                  ...List.generate(3, (index) {
                    return Column(
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              width: 120,
                              child: Container(
                                height: 13,
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade300,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                            ),
                            Expanded(
                              child: Container(
                                height: 13,
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade300,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (index < 2) const SizedBox(height: 20),
                      ],
                    );
                  }),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildProfileCard() {
    final patient = _patient!;
    final speciesBreedText = patient.breeds.isNotEmpty
        ? '${patient.species.name.toUpperCase()} (${patient.breeds.map((b) => b.name.toUpperCase()).join(' × ')})'
        : patient.species.name.toUpperCase();

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Avatar with camera icon
                Stack(
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color(0xFF00C2D1),
                          width: 3,
                        ),
                        color: Colors.white,
                      ),
                      child: ClipOval(
                        child: patient.photoUrl != null && patient.photoUrl!.isNotEmpty
                            ? Image.network(
                                patient.photoUrl!,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => _buildDefaultAvatar(),
                              )
                            : _buildDefaultAvatar(),
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: const Color(0xFF00C2D1),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: const Icon(
                          Icons.camera_alt,
                          size: 12,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 16),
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
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                color: Colors.black87,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => EditPetProfile(patientId: patient.id),
                                ),
                              ).then((updated) {
                                if (updated == true) {
                                  _fetchPatient();
                                }
                              });
                            },
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: Text(
                              S.of(context)!.petProfileEdit,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF3B6FF5),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        speciesBreedText,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: Colors.grey.shade600,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _buildInfoRow(S.of(context)!.petProfileGender, patient.gender ?? '—'),
                          ),
                          const SizedBox(width: 24),
                          Expanded(
                            child: _buildInfoRow(S.of(context)!.petProfileAge, _computeAge(patient.birthDate)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDefaultAvatar() {
    return Container(
      color: const Color(0xFF00C2D1).withOpacity(0.15),
      child: const Icon(
        Icons.pets,
        color: Color(0xFF00C2D1),
        size: 40,
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: Colors.grey.shade600,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }

  Widget _buildTabsCard() {
    final s = S.of(context)!;
    final tabs = [
      {'label': s.petProfileOverview, 'icon': Icons.description_outlined},
      {'label': s.petProfilePreventive, 'icon': Icons.medical_services_outlined},
      {'label': s.petProfileMedications, 'icon': Icons.medication_outlined},
      {'label': s.petProfilePlans, 'icon': Icons.favorite_border},
    ];

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: tabs.asMap().entries.map((entry) {
            final index = entry.key;
            final tab = entry.value;
            final isSelected = _selectedTab == index;
            return Expanded(
              child: InkWell(
                onTap: () => setState(() => _selectedTab = index),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      tab['icon'] as IconData,
                      color: isSelected ? const Color(0xFF3B6FF5) : Colors.grey.shade400,
                      size: 24,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      tab['label'] as String,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: isSelected ? const Color(0xFF3B6FF5) : Colors.grey.shade400,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      height: 2,
                      width: double.infinity,
                      color: isSelected ? const Color(0xFF3B6FF5) : Colors.transparent,
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildHealthCard() {
    final patient = _patient!;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              S.of(context)!.petProfileHealth,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: Color(0xFF3B6FF5),
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 20),
            _buildHealthRow(S.of(context)!.editPetReproductiveStatusOptional.replaceAll(' (optional)', ''), patient.reproductiveStatus ?? '—'),
            const SizedBox(height: 20),
            _buildHealthRow(
              S.of(context)!.petProfileWeight,
              patient.weight != null ? '${patient.weight} Kg' : '—',
            ),
            const SizedBox(height: 20),
            _buildHealthRow(
              S.of(context)!.petProfileAllergies,
              patient.allergies.isNotEmpty ? patient.allergies.join(', ') : S.of(context)!.petProfileNone,
              isAllergy: patient.allergies.isNotEmpty,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHealthRow(String label, String value, {bool isAllergy = false}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 120,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade700,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: isAllergy ? const Color(0xFFFF3366) : Colors.black87,
            ),
          ),
        ),
      ],
    );
  }

  void _showOptionsBottomSheet() {
    final s = S.of(context)!;
    ActionBottomSheet.show(
      context: context,
      actions: [
        ActionItem(
          label: s.petProfileShare,
          icon: Icons.share,
          iconColor: const Color(0xFF00C2D1),
          onTap: _sharePatient,
        ),
        ActionItem(
          label: s.petProfileRemove,
          icon: Icons.delete_outline,
          iconColor: Colors.red,
          textColor: Colors.red,
          onTap: _confirmDeletePatient,
        ),
        ActionItem(
          label: s.commonCancel,
          icon: Icons.cancel,
          iconColor: Colors.grey,
          onTap: () {},
        ),
      ],
    );
  }

  void _sharePatient() {
    if (_patient == null) return;
    
    final shareText = '''
Pet Profile: ${_patient!.name}
Species: ${_patient!.species.name}
${_patient!.breeds.isNotEmpty ? 'Breeds: ${_patient!.breeds.map((b) => b.name).join(', ')}\n' : ''}${_patient!.gender != null ? 'Gender: ${_patient!.gender}\n' : ''}${_patient!.birthDate != null ? 'Age: ${_computeAge(_patient!.birthDate)}\n' : ''}${_patient!.weight != null ? 'Weight: ${_patient!.weight} Kg\n' : ''}${_patient!.allergies.isNotEmpty ? 'Allergies: ${_patient!.allergies.join(', ')}\n' : ''}
''';
    
    Share.share(shareText);
  }

  void _confirmDeletePatient() {
    final s = S.of(context)!;
    final name = _patient?.name ?? s.commonThisPet;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        title: Text(
          s.petProfileRemovePet,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Colors.black87,
          ),
        ),
        content: Text(
          s.petProfileRemoveConfirm(name),
          style: const TextStyle(
            fontSize: 14,
            color: Colors.black87,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              s.commonCancel,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.grey,
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _deletePatient();
            },
            child: Text(
              s.petProfileRemove,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.red,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _deletePatient() async {
    if (_patient == null) return;

    // Show loading
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(),
      ),
    );

    final resp = await deletePatient(_patient!.id);
    
    if (!mounted) return;
    Navigator.pop(context); // Close loading dialog

    if (resp.success) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(S.of(context)!.petProfileRemovedSuccess),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context, true); // Return to previous screen
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(resp.message ?? S.of(context)!.petProfileRemoveFailed),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}

