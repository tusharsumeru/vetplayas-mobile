import 'dart:io';
import 'package:image_picker/image_picker.dart';

import 'package:flutter/material.dart';
import 'package:digitail_v1/actions/actions.dart';
import 'package:digitail_v1/generated/l10n.dart';
import '../reusable/bottom_sheet_dropdown.dart';
import '../reusable/color_picker_bottom_sheet.dart';

class AddPetComponent extends StatefulWidget {
  const AddPetComponent({super.key});

  @override
  State<AddPetComponent> createState() => _AddPetComponentState();
}

class _AddPetComponentState extends State<AddPetComponent> {
  static const _primary = Color(0xFF00C2D1);
  final PageController _pageController = PageController();
  int _currentStep = 0;

  // Captured data
  // ignore: unused_field
  String _petName = '';
  String _petType = '';
  String _petGender = '';
  // ignore: unused_field
  String _manualBreed = '';
  List<String> _selectedBreeds = [];
  List<String> _selectedBreedIds = [];
  bool _useBirthdate = true;
  DateTime? _birthdate;
  // ignore: unused_field
  int _ageYears = 0;
  // ignore: unused_field
  int _ageMonths = 0;
  // ignore: unused_field
  int _ageDays = 0;
  String _reproStatus = 'Unknown';
  // ignore: unused_field
  String _weight = '';
  // ignore: unused_field
  String _allergies = '';

  // Extra medical / identification details
  String _color = '';
  String _bloodType = '';
  String _distinctiveMarks = '';
  String _microchipCode = '';
  String _passportId = '';
  String _insuranceNumber = '';

  // Field error states
  String? _nameError;
  String? _speciesSelectionError;
  String? _breedError;

  // API data
  List<Species> _species = [];
  List<Breed> _breeds = [];
  bool _isLoadingSpecies = false;
  bool _isLoadingBreeds = false;
  bool _isSubmitting = false;
  String? _speciesError;
  String? _selectedSpeciesId;
  String _breedSearchQuery = '';

  // Image picking state
  final ImagePicker _imagePicker = ImagePicker();
  File? _patientImage;

  // Blood group options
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

  List<String> _getBloodGroupLabels() {
    final isDog = _petType.toLowerCase().contains('dog');
    final isCat = _petType.toLowerCase().contains('cat');
    
    if (isDog) {
      return _dogBloodGroups.map((bg) => bg['label']!).toList();
    } else if (isCat) {
      return _catBloodGroups.map((bg) => bg['label']!).toList();
    }
    // Default to dog blood groups if species not selected yet
    return _dogBloodGroups.map((bg) => bg['label']!).toList();
  }

  String? _getBloodGroupCodeByLabel(String? label) {
    if (label == null || label.isEmpty) return null;
    
    final isDog = _petType.toLowerCase().contains('dog');
    final isCat = _petType.toLowerCase().contains('cat');
    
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
    
    final isDog = _petType.toLowerCase().contains('dog');
    final isCat = _petType.toLowerCase().contains('cat');
    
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

  Future<void> _pickFromCamera() async {
    final XFile? file = await _imagePicker.pickImage(
      source: ImageSource.camera,
      imageQuality: 80,
    );
    if (file != null) {
      setState(() {
        _patientImage = File(file.path);
      });
    }
  }

  Future<void> _pickFromGallery() async {
    final XFile? file = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (file != null) {
      setState(() {
        _patientImage = File(file.path);
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _fetchSpecies();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  int get _totalSteps => 7;

  String _speciesKey(Species s) =>
      (s.speciesId != null && s.speciesId!.isNotEmpty) ? s.speciesId! : s.id;

  // _fullImageUrl() removed – NOT needed anymore

  Future<void> _fetchSpecies() async {
    setState(() {
      _isLoadingSpecies = true;
      _speciesError = null;
    });

    final resp = await getAllSpecies();
    if (!mounted) return;

    if (resp.success && resp.data != null && resp.data!.isNotEmpty) {
      setState(() {
        _species = resp.data!;
        _isLoadingSpecies = false;
      });
    } else {
      setState(() {
        _isLoadingSpecies = false;
        _speciesError = resp.message ?? 'Unable to load species';
      });
    }
  }

  Future<void> _fetchBreeds(String speciesId) async {
    setState(() {
      _isLoadingBreeds = true;
      _breeds = [];
      _selectedBreeds = [];
      _manualBreed = '';
    });

    final resp = await getBreedsBySpeciesId(speciesId);
    if (!mounted) return;

    if (resp.success && resp.data != null && resp.data!.isNotEmpty) {
      setState(() {
        _breeds = resp.data!;
        _isLoadingBreeds = false;
      });
    } else {
      setState(() {
        _isLoadingBreeds = false;
      });
    }
  }

  void _goNext() {
    // Step-level validation – don't allow moving forward with missing data
    final isValid = _validateCurrentStep();
    if (!isValid) {
      // Show error message to user
      String errorMessage = '';
      switch (_currentStep) {
        case 0:
          errorMessage = 'Please fill in all required fields';
          break;
        case 1:
          errorMessage = 'Please select a pet type';
          break;
        case 2:
          errorMessage = 'Please select or enter a breed';
          break;
      }
      if (errorMessage.isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 2),
          ),
        );
      }
      return; // Prevent navigation
    }

    if (_currentStep < _totalSteps - 1) {
      setState(() => _currentStep++);
      _pageController.animateToPage(
        _currentStep,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
      );
    } else {
      _submit();
    }
  }

  void _goBack() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
      _pageController.animateToPage(
        _currentStep,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
      );
    }
  }

  bool _validateCurrentStep() {
    bool isValid = true;
    
    // Clear previous errors first
    _nameError = null;
    _speciesSelectionError = null;
    _breedError = null;

    switch (_currentStep) {
      case 0:
        // Name is required
        if (_petName.trim().isEmpty) {
          _nameError = 'Pet name is required';
          isValid = false;
        }
        break;
      case 1:
        // Species/Type is required
        if (_petType.isEmpty || _selectedSpeciesId == null || _selectedSpeciesId!.isEmpty) {
          _speciesSelectionError = 'Please select a pet type';
          isValid = false;
        }
        break;
      case 2:
        // Breed is required: either at least one selected breed (from API) or manual breed text
        final hasApiBreeds = _breeds.isNotEmpty;
        final hasSelectedBreeds = _selectedBreedIds.isNotEmpty;
        final hasManual = _manualBreed.trim().isNotEmpty;
        
        if (hasApiBreeds) {
          // If API has breeds, must select at least one
          if (!hasSelectedBreeds) {
            _breedError = 'Please select at least one breed';
            isValid = false;
          }
        } else {
          // If no API breeds, must enter manual breed
          if (!hasManual) {
            _breedError = 'Please enter your pet\'s breed';
            isValid = false;
          }
        }
        break;
      default:
        // Later steps are optional - no validation needed
        break;
    }

    // Update state with errors
    setState(() {});

    return isValid;
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;
    
    // Validate all required fields before submission
    bool allValid = true;
    String? errorMessage;
    
    // Validate name
    if (_petName.trim().isEmpty) {
      _nameError = 'Pet name is required';
      allValid = false;
      errorMessage = 'Please fill in all required fields';
    }
    
    // Validate species
    if (_selectedSpeciesId == null || _selectedSpeciesId!.isEmpty || _petType.isEmpty) {
      _speciesSelectionError = 'Please select a pet type';
      allValid = false;
      if (errorMessage == null) errorMessage = 'Please select a pet type';
    }
    
    // Validate breed
    final hasApiBreeds = _breeds.isNotEmpty;
    final hasSelectedBreeds = _selectedBreedIds.isNotEmpty;
    final hasManual = _manualBreed.trim().isNotEmpty;
    if (hasApiBreeds && !hasSelectedBreeds) {
      _breedError = 'Please select at least one breed';
      allValid = false;
      if (errorMessage == null) errorMessage = 'Please select a breed';
    } else if (!hasApiBreeds && !hasManual) {
      _breedError = 'Please enter your pet\'s breed';
      allValid = false;
      if (errorMessage == null) errorMessage = 'Please enter a breed';
    }
    
    setState(() {});
    
    if (!allValid) {
      if (errorMessage != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 2),
          ),
        );
      }
      // Navigate to the first step with error
      if (_nameError != null) {
        _currentStep = 0;
      } else if (_speciesSelectionError != null) {
        _currentStep = 1;
      } else if (_breedError != null) {
        _currentStep = 2;
      }
      _pageController.animateToPage(
        _currentStep,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      final birthDateIso = _useBirthdate && _birthdate != null
          ? _birthdate!.toIso8601String()
          : null;

      final parsedWeight = _weight.trim().isNotEmpty
          ? double.tryParse(_weight.trim()) ?? _weight.trim()
          : null;

      final resp = await createPatient(
        name: _petName.trim(),
        speciesId: _selectedSpeciesId!,
        patientImage: _patientImage, // 🔥 THIS LINE
        breedIds: _selectedBreedIds,
        gender: _petGender.isNotEmpty ? _petGender : null,
        birthDate: birthDateIso,
        reproductiveStatus: _reproStatus,
        weight: parsedWeight,
        allergies: _allergies.trim().isNotEmpty ? [_allergies.trim()] : [],
        owner: null,
        color: _color.trim().isNotEmpty ? _color.trim() : null,
        bloodType: _bloodType.trim().isNotEmpty ? _bloodType.trim() : null,
        distinctiveMarks:
            _distinctiveMarks.trim().isNotEmpty ? _distinctiveMarks.trim() : null,
        microchipCode:
            _microchipCode.trim().isNotEmpty ? _microchipCode.trim() : null,
        passportId: _passportId.trim().isNotEmpty ? _passportId.trim() : null,
        insuranceNumber:
            _insuranceNumber.trim().isNotEmpty ? _insuranceNumber.trim() : null,
      );

      if (!mounted) return;

      if (resp.success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(resp.message ?? S.of(context)!.addPetPetAddedSuccess),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(resp.message ?? S.of(context)!.addPetFailedToAdd),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${S.of(context)!.addPetError}: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        color: Colors.white,
        child: Column(
          children: [
            _buildHeader(),
            const SizedBox(height: 16),
            _buildStepper(),
            const SizedBox(height: 24),
            Expanded(
              child: PageView(
                controller: _pageController,
                // Disable swipe between steps; navigation is controlled by Next/Back buttons
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _buildNameStep(),
                  _buildTypeStep(),
                  _buildBreedStep(),
                  _buildGenderStep(),
                  _buildBirthStep(),
                  _buildDetailsStep(),
                  _buildPhotoStep(),
                ],
              ),
            ),
            _buildBottomButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.arrow_back, color: Colors.black87),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
          ),
          Text(
            S.of(context)!.addPetTitle,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepper() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: List.generate(_totalSteps, (index) {
          final isCurrent = index == _currentStep;
          final isDone = index < _currentStep;
          return Expanded(
            child: Row(
              children: [
                _StepDot(active: isDone || isCurrent, showIcon: isDone || isCurrent, icon: Icons.pets),
                if (index != _totalSteps - 1)
                  Expanded(
                    child: Container(
                      height: 4,
                      color: index < _currentStep ? _primary : Colors.grey.shade300,
                    ),
                  ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildNameStep() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 12),
          Text(
            S.of(context)!.addPetNameQuestion,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 24),
          _textField(
            label: S.of(context)!.addPetNameHint,
            hint: S.of(context)!.addPetNameHint,
            isRequired: true,
            errorText: _nameError,
            onChanged: (v) {
              setState(() {
                _petName = v;
                if (_nameError != null && v.trim().isNotEmpty) {
                  _nameError = null;
                }
              });
            },
          ),
          const Spacer(),
          _buildNavRow(showBack: false, backLabel: S.of(context)!.addPetBack, nextLabel: S.of(context)!.addPetContinue),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  List<String> _petTypes(BuildContext context) => [
        S.of(context)!.petTypeDog,
        S.of(context)!.petTypeCat,
        S.of(context)!.petTypeHorse,
        S.of(context)!.petTypeBovine,
        S.of(context)!.petTypeOvine,
        S.of(context)!.petTypeCaprine,
        S.of(context)!.petTypePorcine,
        S.of(context)!.petTypeAvian,
        S.of(context)!.petTypeParrot,
        S.of(context)!.petTypeHamster,
        S.of(context)!.petTypeGuineaPig,
        S.of(context)!.petTypeRabbit,
        S.of(context)!.petTypeTurtle,
        S.of(context)!.petTypeSnake,
        S.of(context)!.petTypeFish,
        S.of(context)!.petTypeCanary,
        S.of(context)!.petTypePigeon,
        S.of(context)!.petTypeGerbil,
        S.of(context)!.petTypeOthers,
        S.of(context)!.petTypeFerret,
        S.of(context)!.petTypeChinchilla,
        S.of(context)!.petTypeTarantula,
        S.of(context)!.petTypeCommonDegu,
        S.of(context)!.petTypeUndefined,
        S.of(context)!.petTypeCamelid,
        S.of(context)!.petTypeDonkey,
        S.of(context)!.petTypeLizard,
        S.of(context)!.petTypeHedgehog,
        S.of(context)!.petTypeCorvidae,
        S.of(context)!.petTypeRat,
      ];

  Widget _buildTypeStep() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          Row(
            children: [
              Text(
                S.of(context)!.addPetTypeQuestion,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(width: 4),
              const Text(
                '*',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: Colors.red,
                ),
              ),
            ],
          ),
          if (_speciesSelectionError != null) ...[
            const SizedBox(height: 8),
            Text(
              _speciesSelectionError!,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.red,
              ),
            ),
          ],
          const SizedBox(height: 16),
          Expanded(
            child: Builder(
              builder: (context) {
                if (_isLoadingSpecies) {
                  return const Center(child: CircularProgressIndicator());
                }

                final hasApiSpecies = _species.isNotEmpty;

                if (hasApiSpecies) {
                  return GridView.builder(
                    padding: const EdgeInsets.only(bottom: 12),
                    physics: const ClampingScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 1.3,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemCount: _species.length,
                    itemBuilder: (context, index) {
                      final species = _species[index];
                      final type = species.name;
                      final selected = _petType == type;
                      final imageUrl = species.image; 
                      debugPrint('SPECIES IMAGE URL => $imageUrl');
                      return _SelectableCard(
                        label: type,
                        selected: selected,
                        imageUrl: imageUrl,
                        onTap: () {
                          final key = _speciesKey(species);
                          final previousType = _petType;
                          setState(() {
                            _petType = type;
                            _selectedSpeciesId = key;
                            _speciesSelectionError = null; // Clear error when selected
                            // Reset blood type if species changed (dog <-> cat)
                            if (previousType.isNotEmpty && 
                                ((previousType.toLowerCase().contains('dog') && type.toLowerCase().contains('cat')) ||
                                 (previousType.toLowerCase().contains('cat') && type.toLowerCase().contains('dog')))) {
                              _bloodType = '';
                            }
                          });
                          if (key.isNotEmpty) {
                            _fetchBreeds(key);
                          }
                        },
                      );
                    },
                  );
                }

                final fallbackTypes = _petTypes(context);
                return Column(
                  children: [
                    if (_speciesError != null) ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        margin: const EdgeInsets.only(bottom: 12),
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.orange.shade50,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.orange.shade200),
                        ),
                        child: Text(
                          _speciesError!,
                          style: TextStyle(
                            color: Colors.orange.shade900,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                    Expanded(
                      child: GridView.builder(
                        padding: const EdgeInsets.only(bottom: 12),
                        physics: const ClampingScrollPhysics(),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 1.3,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                        ),
                        itemCount: fallbackTypes.length,
                        itemBuilder: (context, index) {
                          final type = fallbackTypes[index];
                          final selected = _petType == type;
                          return _SelectableCard(
                            label: type,
                            selected: selected,
                            onTap: () {
                              setState(() {
                                _petType = type;
                                _speciesSelectionError = null; // Clear error when selected
                              });
                            },
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          _buildNavRow(
            showBack: true,
            backLabel: S.of(context)!.addPetBack,
            nextLabel: S.of(context)!.addPetContinue,
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _buildBreedStep() {
    final hasSelectedSpecies = _selectedSpeciesId != null && _petType.isNotEmpty;
    final filteredBreeds = _breeds
        .where((b) => b.name.toLowerCase().contains(_breedSearchQuery.toLowerCase()))
        .toList();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 12),
          Row(
            children: [
              Text(
                S.of(context)!.addPetBreedQuestion,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(width: 4),
              const Text(
                '*',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: Colors.red,
                ),
              ),
            ],
          ),
          if (_breedError != null) ...[
            const SizedBox(height: 8),
            Text(
              _breedError!,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.red,
              ),
            ),
          ],
          const SizedBox(height: 16),
          if (!hasSelectedSpecies)
            Expanded(
              child: Center(
                child: Text(
                  S.of(context)!.addPetTypeQuestion,
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.black54,
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            )
          else if (_isLoadingBreeds)
            const Expanded(
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_breeds.isNotEmpty)
            Expanded(
              child: Column(
                children: [
                  TextField(
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.search),
                      hintText: S.of(context)!.addPetSearchBreed,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                    ),
                    onChanged: (v) => setState(() => _breedSearchQuery = v.trim()),
                    style: const TextStyle(color: Colors.black),
                  ),
                  if (_selectedBreeds.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: _selectedBreeds.map((b) {
                        return Chip(
                          label: Text(b, style: const TextStyle(color: Colors.black)),
                          deleteIcon: const Icon(Icons.close, size: 16),
                          onDeleted: () {
                            setState(() {
                              _selectedBreeds.remove(b);
                            });
                          },
                        );
                      }).toList(),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Expanded(
                    child: ListView.separated(
                      physics: const ClampingScrollPhysics(),
                      itemCount: filteredBreeds.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final breed = filteredBreeds[index];
                        final label = breed.name;
                        final selected = _selectedBreedIds.contains(breed.id);
                        return ListTile(
                          title: Text(
                            label,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              color: Colors.black87,
                            ),
                          ),
                          trailing: selected ? const Icon(Icons.check, color: _primary) : null,
                          onTap: () {
                            setState(() {
                              if (selected) {
                                _selectedBreeds.remove(label);
                                _selectedBreedIds.remove(breed.id);
                              } else if (_selectedBreeds.length < 2) {
                                _selectedBreeds.add(label);
                                _selectedBreedIds.add(breed.id);
                                _breedError = null; // Clear error when selected
                              }
                            });
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            )
          else
            Expanded(
              child: SingleChildScrollView(
                child: _textField(
                  label: S.of(context)!.addPetBreedLabel,
                  hint: S.of(context)!.addPetBreedHint,
                  isRequired: true,
                  errorText: _breedError,
                  onChanged: (v) {
                    setState(() {
                      _manualBreed = v;
                      if (_breedError != null && v.trim().isNotEmpty) {
                        _breedError = null;
                      }
                    });
                  },
                ),
              ),
            ),
          const SizedBox(height: 12),
          _buildNavRow(
            showBack: true,
            backLabel: S.of(context)!.addPetBack,
            nextLabel: S.of(context)!.addPetContinue,
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _buildGenderStep() {
    final genders = [
      S.of(context)!.addPetMale,
      S.of(context)!.addPetFemale,
      S.of(context)!.addPetGenderUnknown,
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          Row(
            children: [
              Text(
                S.of(context)!.addPetGenderQuestion,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                '(optional)',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: Colors.grey.shade600,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: genders.asMap().entries.map((entry) {
              final index = entry.key;
              final g = entry.value;
              final selected = _petGender == g;
              IconData icon;
              if (g == S.of(context)!.addPetMale) {
                icon = Icons.male;
              } else if (g == S.of(context)!.addPetFemale) {
                icon = Icons.female;
              } else {
                icon = Icons.pets;
              }
              return Expanded(
                flex: 1,
                child: Padding(
                  padding: EdgeInsets.only(
                    right: index < genders.length - 1 ? 12 : 0,
                  ),
                  child: _SelectableCard(
                    label: g,
                    icon: icon,
                    selected: selected,
                    onTap: () => setState(() => _petGender = g),
                    height: 120,
                  ),
                ),
              );
            }).toList(),
          ),
          const Spacer(),
          _buildNavRow(
            showBack: true,
            backLabel: S.of(context)!.addPetBack,
            nextLabel: S.of(context)!.addPetContinue,
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _buildBirthStep() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          Row(
            children: [
              Text(
                S.of(context)!.addPetBirthQuestion,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                '(optional)',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: Colors.grey.shade600,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _radioChip(
                label: S.of(context)!.addPetBirthdate,
                selected: _useBirthdate,
                onTap: () => setState(() => _useBirthdate = true),
              ),
              const SizedBox(width: 12),
              _radioChip(
                label: S.of(context)!.addPetAge,
                selected: !_useBirthdate,
                onTap: () => setState(() => _useBirthdate = false),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_useBirthdate) _buildBirthdatePicker() else _buildAgeInputs(),
          const SizedBox(height: 20),
          Row(
            children: [
              Text(
                S.of(context)!.addPetStateQuestion,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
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
          ),
          const SizedBox(height: 12),
          BottomSheetDropdown(
            label: S.of(context)!.addPetReproStatusLabel,
            value: _reproStatus,
            options: [
              S.of(context)!.addPetReproUnknown,
              S.of(context)!.addPetReproSpayed,
              S.of(context)!.addPetReproNeutered,
              S.of(context)!.addPetReproIntact,
            ],
            hint: S.of(context)!.addPetReproStatusLabel,
            onChanged: (v) => setState(() => _reproStatus = v ?? _reproStatus),
          ),
          const SizedBox(height: 16),
          _textField(
            label: S.of(context)!.addPetWeightLabel,
            hint: '0',
            suffix: S.of(context)!.addPetWeightSuffix,
            keyboardType: TextInputType.number,
            isRequired: false,
            onChanged: (v) => _weight = v,
          ),
          const SizedBox(height: 12),
          _textField(
            label: S.of(context)!.addPetAllergiesLabel,
            hint: S.of(context)!.addPetAllergiesHint,
            maxLines: 2,
            isRequired: false,
            onChanged: (v) => _allergies = v,
          ),
          const Spacer(),
          _buildNavRow(
            showBack: true,
            backLabel: S.of(context)!.addPetBack,
            nextLabel: S.of(context)!.addPetContinue,
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _buildPhotoStep() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          Row(
            children: [
              Text(
                S.of(context)!.addPetPhotoQuestion,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                '(optional)',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: Colors.grey.shade600,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          if (_patientImage != null) ...[
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.file(
                  _patientImage!,
                  width: 160,
                  height: 160,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],

          Row(
            children: [
              _squareButton(
                icon: Icons.photo_camera_outlined,
                label: S.of(context)!.addPetTakePhoto,
                onTap: _pickFromCamera,
              ),
              const SizedBox(width: 16),
              _squareButton(
                icon: Icons.photo_library_outlined,
                label: S.of(context)!.addPetGallery,
                onTap: _pickFromGallery,
              ),
            ],
          ),
          const Spacer(),
          _buildNavRow(
            showBack: true,
            backLabel: S.of(context)!.addPetBack,
            nextLabel: S.of(context)!.addPetDone,
            isLast: true,
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  /// Extra health / identification details step (step 6)
  Widget _buildDetailsStep() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8),
                  Text(
                    'Health & identification',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ColorPickerField(
                    label: S.of(context)!.addPetColourOptional,
                    selectedColorKey: _color.isNotEmpty ? _color : null,
                    onColorSelected: (colorKey) => setState(() => _color = colorKey),
                  ),
                  const SizedBox(height: 12),
                  BottomSheetDropdown(
                    label: S.of(context)!.addPetBloodTypeOptional,
                    value: _getBloodGroupLabelByCode(_bloodType.isNotEmpty ? _bloodType : null),
                    options: _getBloodGroupLabels(),
                    hint: S.of(context)!.addPetSelectBloodType,
                    onChanged: (label) {
                      final code = _getBloodGroupCodeByLabel(label);
                      setState(() => _bloodType = code ?? '');
                    },
                  ),
                  const SizedBox(height: 12),
                  _textField(
                    label: S.of(context)!.addPetDistinctiveMarks,
                    hint: S.of(context)!.addPetDistinctiveMarksHint,
                    maxLines: 2,
                    isRequired: false,
                    onChanged: (v) => _distinctiveMarks = v,
                  ),
                  const SizedBox(height: 12),
                  _textField(
                    label: S.of(context)!.addPetMicrochipCode,
                    hint: S.of(context)!.addPetMicrochipHint,
                    isRequired: false,
                    onChanged: (v) => _microchipCode = v,
                  ),
                  const SizedBox(height: 12),
                  _textField(
                    label: S.of(context)!.addPetPassportId,
                    hint: S.of(context)!.addPetPassportHint,
                    isRequired: false,
                    onChanged: (v) => _passportId = v,
                  ),
                  const SizedBox(height: 12),
                  _textField(
                    label: S.of(context)!.addPetInsuranceNumber,
                    hint: S.of(context)!.addPetInsuranceHint,
                    isRequired: false,
                    onChanged: (v) => _insuranceNumber = v,
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          _buildNavRow(
            showBack: true,
            backLabel: S.of(context)!.addPetBack,
            nextLabel: S.of(context)!.addPetContinue,
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _squareButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 18),
          side: BorderSide(color: Colors.grey.shade400),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.grey.shade800, size: 28),
            const SizedBox(height: 6),
            Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBirthdatePicker() {
    return OutlinedButton(
      onPressed: () async {
        final now = DateTime.now();
        final picked = await showDatePicker(
          context: context,
          initialDate: now.subtract(const Duration(days: 30)),
          firstDate: DateTime(now.year - 30),
          lastDate: now,
        );
        if (picked != null) {
          setState(() => _birthdate = picked);
        }
      },
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
        side: BorderSide(color: Colors.grey.shade400),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        backgroundColor: Colors.white,
      ),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          _birthdate == null
              ? S.of(context)!.addPetSelectDate
              : '${_birthdate!.year}-${_birthdate!.month}-${_birthdate!.day}',
          style: const TextStyle(fontSize: 14, color: Colors.black87),
        ),
      ),
    );
  }

  Widget _buildAgeInputs() {
    return Row(
      children: [
        Expanded(
          child: _textField(
            label: S.of(context)!.addPetYears,
            hint: '0',
            keyboardType: TextInputType.number,
            onChanged: (v) => _ageYears = int.tryParse(v) ?? 0,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _textField(
            label: S.of(context)!.addPetMonths,
            hint: '0',
            keyboardType: TextInputType.number,
            onChanged: (v) => _ageMonths = int.tryParse(v) ?? 0,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _textField(
            label: S.of(context)!.addPetDays,
            hint: '0',
            keyboardType: TextInputType.number,
            onChanged: (v) => _ageDays = int.tryParse(v) ?? 0,
          ),
        ),
      ],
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
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.blueGrey.shade700,
          ),
        ),
        if (isRequired) ...[
          const SizedBox(width: 4),
          const Text(
            '*',
            style: TextStyle(
              fontSize: 14,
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

  Widget _textField({
    required String label,
    required String hint,
    int maxLines = 1,
    String? suffix,
    TextInputType? keyboardType,
    required ValueChanged<String> onChanged,
    bool isRequired = false,
    String? errorText,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _fieldLabel(label: label, isRequired: isRequired),
        const SizedBox(height: 6),
        TextField(
          maxLines: maxLines,
          keyboardType: keyboardType,
          style: const TextStyle(color: Colors.black),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Colors.black54),
            suffixText: suffix,
            errorText: errorText,
            errorStyle: const TextStyle(color: Colors.red, fontSize: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                color: errorText != null ? Colors.red : Colors.grey.shade400,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                color: errorText != null ? Colors.red : Colors.grey.shade400,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                color: errorText != null ? Colors.red : const Color(0xFF4E6BDF),
                width: 2,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Colors.red, width: 1.5),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Colors.red, width: 2),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 12,
            ),
            filled: true,
            fillColor: Colors.white,
          ),
          onChanged: (value) {
            onChanged(value);
            // Clear error when user starts typing
            if (errorText != null) {
              setState(() {
                if (label == 'Pet name' || label.contains('name')) {
                  _nameError = null;
                }
              });
            }
          },
        ),
      ],
    );
  }

  Widget _radioChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: selected ? _primary : Colors.grey.shade400,
                width: 2,
              ),
              color: selected ? _primary : Colors.transparent,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(
              fontSize: 15,
              color: Colors.black87,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  bool _isCurrentStepValid() {
    switch (_currentStep) {
      case 0:
        // Name is required
        return _petName.trim().isNotEmpty;
      case 1:
        // Species/Type is required
        return _petType.isNotEmpty && 
               _selectedSpeciesId != null && 
               _selectedSpeciesId!.isNotEmpty;
      case 2:
        // Breed is required: either at least one selected breed (from API) or manual breed text
        final hasApiBreeds = _breeds.isNotEmpty;
        final hasSelectedBreeds = _selectedBreedIds.isNotEmpty;
        final hasManual = _manualBreed.trim().isNotEmpty;
        if (hasApiBreeds) {
          return hasSelectedBreeds;
        } else {
          return hasManual;
        }
      default:
        // Later steps are optional
        return true;
    }
  }

  Widget _buildNavRow({
    required bool showBack,
    required String backLabel,
    required String nextLabel,
    bool isLast = false,
  }) {
    final isStepValid = _isCurrentStepValid();
    final canProceed = !_isSubmitting && isStepValid;

    return Row(
      children: [
        if (showBack)
          Expanded(
            child: OutlinedButton(
              onPressed: _goBack,
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                side: BorderSide(color: Colors.grey.shade400),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                backLabel,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
              ),
            ),
          ),
        if (showBack) const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton(
            onPressed: canProceed ? _goNext : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: canProceed ? _primary : Colors.grey.shade300,
              disabledBackgroundColor: Colors.grey.shade300,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: _isSubmitting && isLast
                ? const SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : Text(
                    nextLabel,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: canProceed ? Colors.white : Colors.grey.shade600,
                    ),
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildBottomButtons() {
    if (_currentStep == 0) return const SizedBox.shrink();
    return const SizedBox(height: 0);
  }
}

class _StepDot extends StatelessWidget {
  const _StepDot({required this.active, required this.showIcon, this.icon});
  final bool active;
  final bool showIcon;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        color: active ? const Color(0xFF00C2D1) : Colors.white,
        border: Border.all(
          color: active ? const Color(0xFF00C2D1) : Colors.grey.shade400,
          width: 2,
        ),
        shape: BoxShape.circle,
      ),
      child: !showIcon || icon == null
          ? null
          : Icon(
              icon,
              size: 14,
              color: active ? Colors.white : Colors.grey.shade500,
            ),
    );
  }
}

class _SelectableCard extends StatelessWidget {
  const _SelectableCard({
    required this.label,
    required this.selected,
    required this.onTap,
    this.imageUrl,
    this.icon,
    this.width,
    this.height,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final String? imageUrl;
  final IconData? icon;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    Widget button = OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          side: BorderSide(
            color: selected ? const Color(0xFF00C2D1) : Colors.grey.shade400,
            width: 1.5,
          ),
          backgroundColor: selected ? const Color(0xFFE5FBFD) : Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (imageUrl != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.network(
                  imageUrl!,
                  height: 64,
                  width: 64,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Icon(
                    Icons.pets,
                    size: 32,
                    color: Colors.grey.shade700,
                  ),
                ),
              )
            else if (icon != null) ...[
              Icon(icon, size: 32, color: Colors.grey.shade700),
              const SizedBox(height: 8),
            ] else ...[
              Icon(Icons.pets, size: 32, color: Colors.grey.shade700),
              const SizedBox(height: 8),
            ],
            Flexible(
              child: Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ),
          ],
        ),
      );
    
    if (width != null || height != null) {
      return SizedBox(
        width: width,
        height: height,
        child: button,
      );
    }
    return button;
  }
} 
