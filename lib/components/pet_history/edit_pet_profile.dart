import 'package:flutter/material.dart';
import 'package:digitail_v1/actions/actions.dart';
import 'package:digitail_v1/generated/l10n.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../reusable/bottom_sheet_dropdown.dart';
import '../reusable/action_bottom_sheet.dart';
import '../reusable/color_picker_bottom_sheet.dart';

class EditPetProfile extends StatefulWidget {
  final String patientId;

  const EditPetProfile({
    super.key,
    required this.patientId,
  });

  @override
  State<EditPetProfile> createState() => _EditPetProfileState();
}

class _EditPetProfileState extends State<EditPetProfile> {
  Patient? _patient;
  bool _isLoading = true;
  bool _isSaving = false;
  String? _error;

  // Form fields
  final TextEditingController _nameController = TextEditingController();
  String? _selectedGender;
  String? _selectedSpeciesId;
  List<String> _selectedBreedIds = [];
  List<String> _selectedBreedNames = [];
  String? _selectedColor;
  DateTime? _birthdate;
  String? _reproductiveStatus;
  final TextEditingController _weightController = TextEditingController();
  final TextEditingController _allergiesController = TextEditingController();
  final TextEditingController _distinctiveMarksController = TextEditingController();
  final TextEditingController _microchipController = TextEditingController();
  final TextEditingController _passportController = TextEditingController();
  final TextEditingController _insuranceController = TextEditingController();

  // API data
  List<Species> _species = [];
  List<Breed> _breeds = [];
  bool _isLoadingSpecies = false;
  bool _isLoadingBreeds = false;
  
  // Image picker
  final ImagePicker _imagePicker = ImagePicker();
  File? _selectedImage;

  
  // Blood type options - same as add_pet_component
  static const List<Map<String, String>> _dogBloodGroups = [
    {'code': 'DEA_1.1_POSITIVE', 'label': 'DEA 1.1 Positive'},
    {'code': 'DEA_1.1_NEGATIVE', 'label': 'DEA 1.1 Negative'},
    {'code': 'DEA_1.2', 'label': 'DEA 1.2'},
    {'code': 'DEA_3', 'label': 'DEA 3'},
    {'code': 'DEA_4', 'label': 'DEA 4'},
    {'code': 'DEA_5', 'label': 'DEA 5'},
    {'code': 'DEA_7', 'label': 'DEA 7'},
    {'code': 'UNKNOWN', 'label': 'Unknown'},
  ];

  static const List<Map<String, String>> _catBloodGroups = [
    {'code': 'TYPE_A', 'label': 'Type A'},
    {'code': 'TYPE_B', 'label': 'Type B'},
    {'code': 'TYPE_AB', 'label': 'Type AB'},
    {'code': 'UNKNOWN', 'label': 'Unknown'},
  ];

  String? _bloodTypeCode; // Store as code, not text

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  Future<void> _initializeData() async {
    // First fetch species, then fetch patient (which will trigger breed loading)
    await _fetchSpecies();
    await _fetchPatient();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _weightController.dispose();
    _allergiesController.dispose();
    _distinctiveMarksController.dispose();
    _microchipController.dispose();
    _passportController.dispose();
    _insuranceController.dispose();
    super.dispose();
  }

  Future<void> _fetchPatient() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    final resp = await getPatientById(widget.patientId);
    if (!mounted) return;

    if (resp.success && resp.data != null) {
      final patient = resp.data!;
      setState(() {
        _patient = patient;
        _nameController.text = patient.name;
        // Normalize gender to match dropdown items (Male, Female, Unknown)
        if (patient.gender != null) {
          final genderLower = patient.gender!.toLowerCase();
          if (genderLower == 'male') {
            _selectedGender = 'Male';
          } else if (genderLower == 'female') {
            _selectedGender = 'Female';
          } else {
            _selectedGender = 'Unknown';
          }
        } else {
          _selectedGender = null;
        }
        // Store breed info - will be matched after breeds are loaded
        _selectedBreedIds = patient.breeds.map((b) => b.id).toList();
        _selectedBreedNames = patient.breeds.map((b) => b.name).toList();
        _reproductiveStatus = patient.reproductiveStatus ?? 'Unknown';
        _weightController.text = patient.weight?.toString() ?? '';
        // Store blood type as code (API returns code)
        _bloodTypeCode = patient.bloodType;
        _allergiesController.text = patient.allergies.join(', ');
        _distinctiveMarksController.text = patient.distinctiveMarks ?? '';
        _microchipController.text = patient.microchipCode ?? '';
        _passportController.text = patient.passportId ?? '';
        _insuranceController.text = patient.insuranceNumber ?? '';
        _selectedColor = patient.color;

        if (patient.birthDate != null && patient.birthDate!.isNotEmpty) {
          try {
            _birthdate = DateTime.parse(patient.birthDate!);
          } catch (_) {}
        }

        _isLoading = false;
      });

      // After patient is loaded, if species are already loaded, match species and fetch breeds
      if (_species.isNotEmpty) {
        _matchSpeciesAndFetchBreeds();
      }
    } else {
      setState(() {
        _isLoading = false;
        _error = resp.message ?? S.of(context)!.petProfileLoadFailed;
      });
    }
  }

  Future<void> _fetchSpecies() async {
    setState(() {
      _isLoadingSpecies = true;
    });

    final resp = await getAllSpecies();
    if (!mounted) return;

    if (resp.success && resp.data != null) {
      setState(() {
        _species = resp.data!;
        _isLoadingSpecies = false;
      });
      
      // After species are loaded, if patient is already loaded, match species
      if (_patient != null) {
        _matchSpeciesAndFetchBreeds();
      }
    } else {
      setState(() {
        _isLoadingSpecies = false;
      });
    }
  }

  Future<void> _fetchBreeds(String speciesId) async {
    setState(() {
      _isLoadingBreeds = true;
    });

    final resp = await getBreedsBySpeciesId(speciesId);
    if (!mounted) return;

    if (resp.success && resp.data != null) {
      final loadedBreeds = resp.data!;
      
      // Before updating state, match selected breeds with loaded breeds
      final matchedBreedIds = <String>[];
      final matchedBreedNames = <String>[];
      
      // Store current breed names before matching (in case they get cleared)
      final breedNamesToMatch = List<String>.from(_selectedBreedNames);
      
      if (breedNamesToMatch.isNotEmpty) {
        print('Matching breeds: $breedNamesToMatch against loaded breeds: ${loadedBreeds.map((b) => b.name).toList()}');
        
        // Match selected breed names with loaded breeds
        for (final breedName in breedNamesToMatch) {
          try {
            // Try to find breed by name (case-insensitive, trim whitespace)
            final breed = loadedBreeds.firstWhere(
              (b) => b.name.toLowerCase().trim() == breedName.toLowerCase().trim(),
            );
            
            if (!matchedBreedIds.contains(breed.id)) {
              matchedBreedIds.add(breed.id);
              matchedBreedNames.add(breed.name); // Use the exact name from loaded breeds
              print('Matched breed: $breedName -> ${breed.name} (ID: ${breed.id})');
            }
          } catch (e) {
            // If breed name not found in loaded breeds, skip it
            print('Breed not found in loaded breeds: "$breedName" (available: ${loadedBreeds.map((b) => b.name).join(", ")})');
          }
        }
      }
      
      setState(() {
        _breeds = loadedBreeds;
        _isLoadingBreeds = false;
        
        // Update breed selections with matched breeds (only if we found matches)
        if (matchedBreedIds.isNotEmpty) {
          _selectedBreedIds = matchedBreedIds;
          _selectedBreedNames = matchedBreedNames;
          print('Updated breed selections: $_selectedBreedNames');
        } else if (breedNamesToMatch.isNotEmpty) {
          // If we had breed names but couldn't match them, keep the original names
          // This might happen if breeds haven't loaded yet
          print('No matches found, keeping original breed names: $breedNamesToMatch');
        }
      });
    } else {
      setState(() {
        _isLoadingBreeds = false;
      });
    }
  }

  String _speciesKey(Species s) =>
      (s.speciesId != null && s.speciesId!.isNotEmpty) ? s.speciesId! : s.id;

  void _matchSpeciesAndFetchBreeds() {
    if (_patient == null || _species.isEmpty) return;
    
    final patientSpeciesId = _patient!.species.id;
    final patientSpeciesName = _patient!.species.name;
    
    // Try to find matching species by ID, speciesId, or name
    Species? matchingSpecies;
    try {
      matchingSpecies = _species.firstWhere(
        (s) => s.id == patientSpeciesId || 
               (s.speciesId != null && s.speciesId == patientSpeciesId) ||
               s.name.toLowerCase() == patientSpeciesName.toLowerCase(),
      );
    } catch (e) {
      // If not found by ID, try by name
      try {
        matchingSpecies = _species.firstWhere(
          (s) => s.name.toLowerCase() == patientSpeciesName.toLowerCase(),
        );
      } catch (e2) {
        // If still not found, use first species as fallback
        matchingSpecies = _species.isNotEmpty ? _species.first : null;
      }
    }
    
    if (matchingSpecies != null) {
      final speciesKey = _speciesKey(matchingSpecies);
      setState(() {
        _selectedSpeciesId = speciesKey;
      });
      
      // Fetch breeds for the selected species
      if (speciesKey.isNotEmpty) {
        _fetchBreeds(speciesKey);
      }
    } else {
      // Debug: Print if no match found
      print('No matching species found for: $patientSpeciesName (ID: $patientSpeciesId)');
      print('Available species: ${_species.map((s) => '${s.name} (${s.id})').join(', ')}');
    }
  }

  Future<void> _save() async {
    if (_isSaving) return;
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(S.of(context)!.editPetPleaseEnterName),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      final birthDateIso = _birthdate != null
          ? _birthdate!.toIso8601String()
          : null;

      final parsedWeight = _weightController.text.trim().isNotEmpty
          ? double.tryParse(_weightController.text.trim())
          : null;

      final allergiesList = _allergiesController.text.trim().isNotEmpty
          ? _allergiesController.text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList().cast<String>()
          : <String>[];

      final resp = await updatePatient(
        patientId: widget.patientId,
        patientImage: _selectedImage, // 🔥 ADDED: actually send image
        name: _nameController.text.trim(),
        speciesId: _selectedSpeciesId,
        breedIds: _selectedBreedIds.isNotEmpty ? _selectedBreedIds : null,
        gender: _selectedGender?.toLowerCase(),
        birthDate: birthDateIso,
        reproductiveStatus: _reproductiveStatus,
        weight: parsedWeight,
        allergies: allergiesList,
        color: _selectedColor,
        bloodType: _bloodTypeCode,
        distinctiveMarks: _distinctiveMarksController.text.trim().isNotEmpty ? _distinctiveMarksController.text.trim() : null,
        microchipCode: _microchipController.text.trim().isNotEmpty ? _microchipController.text.trim() : null,
        passportId: _passportController.text.trim().isNotEmpty ? _passportController.text.trim() : null,
        insuranceNumber: _insuranceController.text.trim().isNotEmpty ? _insuranceController.text.trim() : null,
      );

      if (!mounted) return;

      if (resp.success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(S.of(context)!.editPetUpdatedSuccess),
            backgroundColor: Colors.green,
          ),
        );
        setState(() {
          _selectedImage = null; // 🟢 Reset image after save for clean state
        });
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(resp.message ?? S.of(context)!.editPetUpdateFailed),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${S.of(context)!.editPetError}: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          children: [
            Text(
              _patient?.name ?? S.of(context)!.petProfileEditTitle,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Colors.black87,
              ),
            ),
            Text(
              S.of(context)!.petProfileEditTitle,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w400,
                color: Colors.grey,
              ),
            ),
          ],
        ),
        centerTitle: true,
        actions: [
          TextButton(
            onPressed: _isSaving ? null : _save,
            child: _isSaving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(
                    S.of(context)!.commonSave,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF00C2D1),
                    ),
                  ),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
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
                      physics: const ClampingScrollPhysics(),
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 8),
                          // Profile Picture
                          Center(
                            child: Stack(
                              children: [
                                Container(
                                  width: 120,
                                  height: 120,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: const Color(0xFF00C2D1),
                                      width: 3,
                                    ),
                                    color: Colors.white,
                                  ),
                                  child: ClipOval(
                                    child: _selectedImage != null
                                        ? Image.file(
                                            _selectedImage!,
                                            fit: BoxFit.cover,
                                          )
                                        : _patient!.photoUrl != null && _patient!.photoUrl!.isNotEmpty
                                            ? Image.network(
                                                _patient!.photoUrl!,
                                                fit: BoxFit.cover,
                                                errorBuilder: (_, __, ___) => _buildDefaultAvatar(),
                                              )
                                            : _buildDefaultAvatar(),
                                  ),
                                ),
                                Positioned(
                                  bottom: 0,
                                  right: 0,
                                  child: GestureDetector(
                                    onTap: _showPhotoOptionsBottomSheet,
                                    child: Container(
                                      width: 36,
                                      height: 36,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF00C2D1),
                                        shape: BoxShape.circle,
                                        border: Border.all(color: Colors.white, width: 3),
                                      ),
                                      child: const Icon(
                                        Icons.camera_alt,
                                        size: 18,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          // OVERVIEW Section
                          _buildSectionLabel(S.of(context)!.editPetOverview),
                          const SizedBox(height: 12),
                          _buildTextField(
                            label: S.of(context)!.editPetName,
                            controller: _nameController,
                            isRequired: true,
                          ),
                          const SizedBox(height: 12),
                          _buildGenderDropdown(),
                          const SizedBox(height: 12),
                          _buildSpeciesDropdown(),
                          const SizedBox(height: 12),
                          _buildBreedDropdown(),
                          const SizedBox(height: 12),
                          _buildColorSelector(),
                          const SizedBox(height: 12),
                          _buildBirthdateSection(),
                          const SizedBox(height: 16),
                          // HEALTH Section
                          _buildSectionLabel(S.of(context)!.editPetHealth),
                          const SizedBox(height: 12),
                          _buildReproductiveStatusDropdown(),
                          const SizedBox(height: 12),
                          _buildWeightField(),
                          const SizedBox(height: 12),
                          _buildBloodTypeDropdown(),
                          const SizedBox(height: 12),
                          _buildTextField(
                            label: S.of(context)!.editPetAllergies,
                            controller: _allergiesController,
                            hint: S.of(context)!.editPetAllergiesHint,
                            isRequired: false,
                          ),
                          const SizedBox(height: 12),
                          _buildTextField(
                            label: S.of(context)!.editPetDistinctiveMarks,
                            controller: _distinctiveMarksController,
                            hint: S.of(context)!.editPetDistinctiveMarksHint,
                            maxLines: 2,
                            isRequired: false,
                          ),
                          const SizedBox(height: 16),
                          // IDS Section
                          _buildSectionLabel(S.of(context)!.editPetIds),
                          const SizedBox(height: 12),
                          _buildTextField(
                            label: S.of(context)!.editPetMicrochipCode,
                            controller: _microchipController,
                            keyboardType: TextInputType.number,
                            isRequired: false,
                          ),
                          const SizedBox(height: 12),
                          _buildTextField(
                            label: S.of(context)!.editPetPassportId,
                            controller: _passportController,
                            isRequired: false,
                          ),
                          const SizedBox(height: 12),
                          _buildTextField(
                            label: S.of(context)!.editPetInsuranceNumber,
                            controller: _insuranceController,
                            isRequired: false,
                          ),
                          const SizedBox(height: 16),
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
        size: 60,
      ),
    );
  }

  Widget _buildSectionLabel(String label) {
    return Text(
      label,
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        color: Colors.grey.shade600,
        letterSpacing: 1.2,
      ),
    );
  }

  Widget _fieldLabel({
    required String label,
    required bool isRequired,
  }) {
    return Row(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Colors.blueGrey.shade700,
          ),
        ),
        if (isRequired) ...[
          const SizedBox(width: 4),
          const Text(
            '*',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Colors.red,
            ),
          ),
        ] else ...[
          const SizedBox(width: 4),
          Text(
            '(optional)',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w400,
              color: Colors.grey.shade600,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    String? hint,
    TextInputType? keyboardType,
    int maxLines = 1,
    bool isRequired = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _fieldLabel(label: label, isRequired: isRequired),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          style: const TextStyle(color: Colors.black87),
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: Colors.grey.shade50,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFF00C2D1), width: 2),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
        ),
      ],
    );
  }

  Widget _buildSpeciesDropdown() {
    if (_isLoadingSpecies) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            S.of(context)!.editPetSpecies,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade700,
            ),
          ),
          const SizedBox(height: 8),
          const Center(child: CircularProgressIndicator()),
        ],
      );
    }

    final speciesOptions = _species.map((s) => s.name).toList();
    String? selectedSpeciesName;
    
    // Try to get selected species name from _selectedSpeciesId
    if (_selectedSpeciesId != null && _selectedSpeciesId!.isNotEmpty) {
      try {
        final matchingSpecies = _species.firstWhere(
          (s) => _speciesKey(s) == _selectedSpeciesId,
        );
        selectedSpeciesName = matchingSpecies.name;
      } catch (e) {
        // If not found, try to match by patient's species name
        if (_patient != null) {
          try {
            final matchingSpecies = _species.firstWhere(
              (s) => s.name.toLowerCase() == _patient!.species.name.toLowerCase(),
            );
            selectedSpeciesName = matchingSpecies.name;
            // Update the selected species ID
            setState(() {
              _selectedSpeciesId = _speciesKey(matchingSpecies);
            });
          } catch (e2) {
            selectedSpeciesName = null;
          }
        }
      }
    } else if (_patient != null && _species.isNotEmpty) {
      // If species ID is not set but patient is loaded, try to match by name
      try {
        final matchingSpecies = _species.firstWhere(
          (s) => s.name.toLowerCase() == _patient!.species.name.toLowerCase(),
        );
        selectedSpeciesName = matchingSpecies.name;
        // Update the selected species ID
        setState(() {
          _selectedSpeciesId = _speciesKey(matchingSpecies);
        });
      } catch (e) {
        selectedSpeciesName = null;
      }
    }

    return BottomSheetDropdown(
      label: '${S.of(context)!.editPetSpecies} *',
      value: selectedSpeciesName,
      options: speciesOptions,
      hint: S.of(context)!.editPetSelectSpecies,
      searchHint: S.of(context)!.editPetSearchSpecies,
      onChanged: (selectedName) {
        if (selectedName != null) {
          final selectedSpecies = _species.firstWhere((s) => s.name == selectedName);
          final speciesKey = _speciesKey(selectedSpecies);
          setState(() {
            _selectedSpeciesId = speciesKey;
            _selectedBreedIds = [];
            _selectedBreedNames = [];
          });
          _fetchBreeds(speciesKey);
        }
      },
    );
  }

  Widget _buildBreedDropdown() {
    if (_isLoadingBreeds) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _fieldLabel(label: S.of(context)!.editPetBreed, isRequired: false),
          const SizedBox(height: 8),
          const Center(child: CircularProgressIndicator()),
        ],
      );
    }

    if (_breeds.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _fieldLabel(label: S.of(context)!.editPetBreed, isRequired: false),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: Text(
              S.of(context)!.editPetNoBreedsAvailable,
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ),
        ],
      );
    }

    final breedOptions = _breeds.map((b) => b.name).toList();
    // For multi-select, show selected breeds as comma-separated
    final selectedBreedText = _selectedBreedNames.isNotEmpty
        ? _selectedBreedNames.join(', ')
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        BottomSheetDropdown(
          label: S.of(context)!.editPetBreedOptional,
          value: selectedBreedText,
          options: breedOptions,
          hint: S.of(context)!.editPetSelectBreedHint,
          searchHint: S.of(context)!.editPetSearchBreed,
          onChanged: (selectedName) {
            if (selectedName != null) {
              final selectedBreed = _breeds.firstWhere((b) => b.name == selectedName);
              setState(() {
                if (!_selectedBreedIds.contains(selectedBreed.id)) {
                  if (_selectedBreedIds.length < 2) {
                    _selectedBreedIds.add(selectedBreed.id);
                    _selectedBreedNames.add(selectedBreed.name);
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(S.of(context)!.editPetMaxTwoBreeds),
                        backgroundColor: Colors.orange,
                      ),
                    );
                  }
                } else {
                  // Deselect if already selected
                  _selectedBreedIds.remove(selectedBreed.id);
                  _selectedBreedNames.remove(selectedBreed.name);
                }
              });
            }
          },
        ),
        if (_selectedBreedNames.isNotEmpty) ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _selectedBreedNames.map((name) {
              return Chip(
                label: Text(name),
                onDeleted: () {
                  final breed = _breeds.firstWhere((b) => b.name == name);
                  setState(() {
                    _selectedBreedIds.remove(breed.id);
                    _selectedBreedNames.remove(name);
                  });
                },
                deleteIcon: const Icon(Icons.close, size: 16),
                backgroundColor: const Color(0xFF00C2D1).withOpacity(0.2),
              );
            }).toList(),
          ),
        ],
      ],
    );
  }

  Widget _buildColorSelector() {
    return ColorPickerField(
      label: S.of(context)!.editPetColourOptional,
      selectedColorKey: _selectedColor != null && _selectedColor!.isNotEmpty ? _selectedColor : null,
      onColorSelected: (colorKey) => setState(() => _selectedColor = colorKey),
    );
  }
  
  Widget _buildGenderDropdown() {
    return BottomSheetDropdown(
      label: S.of(context)!.editPetGenderOptional,
      value: _selectedGender,
      options: ['Male', 'Female', 'Unknown'],
      hint: S.of(context)!.editPetSelectGender,
      onChanged: (selectedGender) {
        setState(() {
          _selectedGender = selectedGender;
        });
      },
    );
  }
  
  Widget _buildReproductiveStatusDropdown() {
    return BottomSheetDropdown(
      label: S.of(context)!.editPetReproductiveStatusOptional,
      value: _reproductiveStatus,
      options: ['Unknown', 'Spayed', 'Neutered', 'Intact'],
      hint: S.of(context)!.editPetSelectReproductiveStatus,
      onChanged: (selectedStatus) {
        setState(() {
          _reproductiveStatus = selectedStatus;
        });
      },
    );
  }
  
  List<String> _getBloodGroupLabels() {
    if (_patient == null || _patient!.species.name.isEmpty) {
      // Default to dog blood groups if species not loaded yet
      return _dogBloodGroups.map((bg) => bg['label']!).toList();
    }
    
    final speciesName = _patient!.species.name.toLowerCase();
    final isDog = speciesName.contains('dog');
    final isCat = speciesName.contains('cat');
    
    if (isDog) {
      return _dogBloodGroups.map((bg) => bg['label']!).toList();
    } else if (isCat) {
      return _catBloodGroups.map((bg) => bg['label']!).toList();
    }
    // Default to dog blood groups
    return _dogBloodGroups.map((bg) => bg['label']!).toList();
  }

  String? _getBloodGroupCodeByLabel(String? label) {
    if (label == null || label.isEmpty) return null;
    
    if (_patient == null || _patient!.species.name.isEmpty) {
      return null;
    }
    
    final speciesName = _patient!.species.name.toLowerCase();
    final isDog = speciesName.contains('dog');
    final isCat = speciesName.contains('cat');
    
    if (isDog) {
      final group = _dogBloodGroups.firstWhere(
        (bg) => bg['label'] == label,
        orElse: () => {'code': '', 'label': ''},
      );
      return group['code']?.isEmpty == true ? null : group['code'];
    } else if (isCat) {
      final group = _catBloodGroups.firstWhere(
        (bg) => bg['label'] == label,
        orElse: () => {'code': '', 'label': ''},
      );
      return group['code']?.isEmpty == true ? null : group['code'];
    }
    return null;
  }

  String? _getBloodGroupLabelByCode(String? code) {
    if (code == null || code.isEmpty) return null;
    
    if (_patient == null || _patient!.species.name.isEmpty) {
      return null;
    }
    
    final speciesName = _patient!.species.name.toLowerCase();
    final isDog = speciesName.contains('dog');
    final isCat = speciesName.contains('cat');
    
    if (isDog) {
      final group = _dogBloodGroups.firstWhere(
        (bg) => bg['code'] == code,
        orElse: () => {'code': '', 'label': ''},
      );
      return group['label']?.isEmpty == true ? null : group['label'];
    } else if (isCat) {
      final group = _catBloodGroups.firstWhere(
        (bg) => bg['code'] == code,
        orElse: () => {'code': '', 'label': ''},
      );
      return group['label']?.isEmpty == true ? null : group['label'];
    }
    return null;
  }

  Widget _buildBloodTypeDropdown() {
    return BottomSheetDropdown(
      label: S.of(context)!.editPetBloodTypeOptional,
      value: _getBloodGroupLabelByCode(_bloodTypeCode),
      options: _getBloodGroupLabels(),
      hint: S.of(context)!.editPetSelectBloodType,
      onChanged: (label) {
        final code = _getBloodGroupCodeByLabel(label);
        setState(() {
          _bloodTypeCode = code;
        });
      },
    );
  }

  Widget _buildBirthdateSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _fieldLabel(label: S.of(context)!.editPetDateOfBirth, isRequired: false),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: () async {
            final now = DateTime.now();
            final picked = await showDatePicker(
              context: context,
              initialDate: _birthdate ?? now.subtract(const Duration(days: 365)),
              firstDate: DateTime(now.year - 30),
              lastDate: now,
            );
            if (picked != null) {
              setState(() => _birthdate = picked);
            }
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _birthdate == null
                      ? S.of(context)!.addPetSelectDate
                      : '${_getMonthName(_birthdate!.month)} ${_birthdate!.day}, ${_birthdate!.year}',
                  style: TextStyle(
                    color: _birthdate == null ? Colors.grey.shade600 : Colors.black87,
                  ),
                ),
                Icon(Icons.calendar_today, color: Colors.grey.shade600, size: 20),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildWeightField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _fieldLabel(label: S.of(context)!.editPetWeight, isRequired: false),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _weightController,
                keyboardType: TextInputType.numberWithOptions(decimal: true),
                style: const TextStyle(color: Colors.black87),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.grey.shade50,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFF00C2D1), width: 2),
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    S.of(context)!.editPetKg,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Icon(Icons.lock_outline, size: 16, color: Colors.grey.shade600),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  String _getMonthName(int month) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December'
    ];
    return months[month - 1];
  }

  void _showPhotoOptionsBottomSheet() {
    ActionBottomSheet.show(
      context: context,
      actions: [
        ActionItem(
          label: S.of(context)!.editPetTakePhoto,
          icon: Icons.camera_alt,
          iconColor: const Color(0xFF00C2D1),
          onTap: () => _pickImage(ImageSource.camera),
        ),
        ActionItem(
          label: S.of(context)!.editPetChooseFromLibrary,
          icon: Icons.photo_library,
          iconColor: const Color(0xFF00C2D1),
          onTap: () => _pickImage(ImageSource.gallery),
        ),
        ActionItem(
          label: S.of(context)!.commonCancel,
          icon: Icons.cancel,
          iconColor: Colors.grey,
          onTap: () {},
        ),
      ],
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 800,
        maxHeight: 800,
      );

      if (image != null) {
        setState(() {
          _selectedImage = File(image.path);
        });
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${S.of(context)!.editPetErrorPickingImage}: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}
