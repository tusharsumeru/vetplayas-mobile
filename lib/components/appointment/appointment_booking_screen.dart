import 'package:flutter/material.dart';
import 'package:digitail_v1/generated/l10n.dart';
import 'package:digitail_v1/components/reusable/bottom_sheet_dropdown.dart';
import 'package:digitail_v1/actions/actions.dart';
import 'package:digitail_v1/models/appointment_model.dart';

// User Model
class UserModel {
  final String id;
  final String fullName;
  final String email;
  final String mobileNumber;
  final String address;

  UserModel({
    required this.id,
    required this.fullName,
    required this.email,
    required this.mobileNumber,
    required this.address,
  });
}

class AppointmentBookingScreen extends StatefulWidget {
  final AppointmentModel? appointmentToEdit;
  final String? preSelectedPatientId;

  const AppointmentBookingScreen({
    super.key,
    this.appointmentToEdit,
    this.preSelectedPatientId,
  });

  @override
  State<AppointmentBookingScreen> createState() =>
      _AppointmentBookingScreenState();
}

class _AppointmentBookingScreenState extends State<AppointmentBookingScreen> {
  // User and Pet Data
  UserModel? _currentUser;
  List<Patient> _userPets = [];
  String? _selectedPetId;
  bool _isLoadingPets = false;
  bool _isLoadingUser = false;
  String? _userError;

  // Clinics
  List<Clinic> _clinics = [];
  bool _isLoadingClinics = false;
  String? _selectedClinicId;

  // Appointment Details
  final TextEditingController _clinicController = TextEditingController();
  String? _selectedAppointmentType;
  DateTime? _appointmentDate;
  TimeOfDay? _appointmentTime;

  // Reason for Visit
  final TextEditingController _symptomsController = TextEditingController();
  final TextEditingController _durationController = TextEditingController();
  String? _selectedUrgency;
  String? _previousTreatment;
  final TextEditingController _treatmentDetailsController =
      TextEditingController();

  // Medical History
  String? _vaccinationStatus;
  final TextEditingController _conditionsController = TextEditingController();
  final TextEditingController _medicationsController = TextEditingController();
  final TextEditingController _surgeriesController = TextEditingController();

  List<String> _appointmentTypes = [];

  final List<String> _urgencyOptions = ['Normal', 'Urgent', 'Emergency'];

  // Field error states
  String? _petError;
  String? _clinicError;
  String? _appointmentTypeError;
  String? _dateError;
  String? _timeError;
  String? _problemError;
  String? _durationError;

  // Scroll controllers
  final ScrollController _mainScrollController = ScrollController();
  final ScrollController _petListScrollController = ScrollController();
  final GlobalKey _petSelectionKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _initializeUserAndPets();
  }

  void _initializeUserAndPets() {
    _fetchUser();
    _fetchPets().then((_) {
      // Populate edit data after pets are loaded
      if (widget.appointmentToEdit != null && mounted) {
        _populateEditData();
      }
    });
    _fetchClinics();
  }

  void _populateEditData() {
    final appointment = widget.appointmentToEdit!;
    setState(() {
      // Set pet ID
      _selectedPetId = appointment.petId;

      // Set clinic (we only get the clinic name from appointment model)
      _clinicController.text = appointment.clinic;

      // Try to resolve clinic id and appointment types from loaded clinics (if any)
      if (_clinics.isNotEmpty && appointment.clinic.isNotEmpty) {
        final clinicName = appointment.clinic.trim().toLowerCase();
        final match = _clinics
            .where((c) => c.name.trim().toLowerCase() == clinicName)
            .toList();
        if (match.isNotEmpty) {
          final clinic = match.first;
          _selectedClinicId = clinic.id;
          _appointmentTypes = List<String>.from(clinic.services);
          if (appointment.type != null &&
              appointment.type!.isNotEmpty &&
              !_appointmentTypes.any((s) => s.trim().toLowerCase() == appointment.type!.trim().toLowerCase())) {
            _appointmentTypes.insert(0, appointment.type!);
          }
        }
      }
      // Fallback: if no clinic match but we have a type, show it in dropdown so it's visible
      if (_appointmentTypes.isEmpty && appointment.type != null && appointment.type!.isNotEmpty) {
        _appointmentTypes = [appointment.type!];
      }

      // Set appointment type (use exact string from options so dropdown shows it)
      if (appointment.type != null && appointment.type!.isNotEmpty && _appointmentTypes.isNotEmpty) {
        final typeLower = appointment.type!.trim().toLowerCase();
        final match = _appointmentTypes.where((s) => s.trim().toLowerCase() == typeLower);
        _selectedAppointmentType = match.isNotEmpty ? match.first : appointment.type;
      } else {
        _selectedAppointmentType = appointment.type;
      }

      // Set date and time
      _appointmentDate = appointment.appointmentDate;
      _appointmentTime = appointment.appointmentTime;

      // Set reason for visit
      _symptomsController.text = appointment.symptoms;
      _durationController.text = appointment.duration;
      _selectedUrgency = appointment.urgency;

      // Set previous treatment
      if (appointment.previousTreatment != null) {
        _previousTreatment = appointment.previousTreatment;
        if (appointment.previousTreatment == 'yes' && appointment.treatmentDetails != null) {
          _treatmentDetailsController.text = appointment.treatmentDetails!;
        }
      }

      // Set medical history
      _vaccinationStatus = appointment.vaccinationStatus;
      if (appointment.conditions != null) {
        _conditionsController.text = appointment.conditions!;
      }
      if (appointment.medications != null) {
        _medicationsController.text = appointment.medications!;
      }
      if (appointment.surgeries != null) {
        _surgeriesController.text = appointment.surgeries!;
      }
    });
  }

  Future<void> _fetchUser() async {
    setState(() {
      _isLoadingUser = true;
      _userError = null;
    });

    try {
      final response = await getUser();
      if (!mounted) return;

      if (response.success && response.data != null) {
        final user = response.data!.user;

        // Try to get additional fields from raw response if available
        // Note: We need to make another call or parse raw data to get phone/address
        // For now, we'll use the User model fields and show empty for missing ones
        setState(() {
          _currentUser = UserModel(
            id: user.id,
            fullName: user.name,
            email: user.email,
            mobileNumber: '', // Will be empty if not in API response
            address: '', // Will be empty if not in API response
          );
          _isLoadingUser = false;
        });
      } else {
        setState(() {
          _userError = response.message ?? S.of(context)!.appointmentFailedToFetchUser;
          _isLoadingUser = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _userError = '${S.of(context)!.appointmentErrorFetchingUser}: ${e.toString()}';
        _isLoadingUser = false;
      });
    }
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
        _userPets = sortPetsByCreatedDate(resp.data!);
        _isLoadingPets = false;
        
        // Priority: preSelectedPatientId > appointmentToEdit > first pet
        if (widget.preSelectedPatientId != null) {
          // If a patient ID was pre-selected, use it
          final petExists = _userPets.any((pet) => pet.id == widget.preSelectedPatientId);
          if (petExists) {
            _selectedPetId = widget.preSelectedPatientId;
            // Scroll to show the selected pet
            Future.delayed(const Duration(milliseconds: 300), () {
              _scrollToSelectedPet();
            });
          } else if (_userPets.isNotEmpty) {
            _selectedPetId = _userPets.first.id;
          }
        } else if (widget.appointmentToEdit != null) {
          // If editing, use the pet from the appointment
          _selectedPetId = widget.appointmentToEdit!.petId;
          final petExists = _userPets.any((pet) => pet.id == _selectedPetId);
          if (!petExists && _userPets.isNotEmpty) {
            _selectedPetId = _userPets.first.id;
          }
        } else if (_userPets.isNotEmpty) {
          // Default: select first pet
          _selectedPetId = _userPets.first.id;
        }
      });
    } else {
      setState(() {
        _isLoadingPets = false;
      });
    }
  }

  Future<void> _fetchClinics() async {
    setState(() {
      _isLoadingClinics = true;
    });

    final resp = await getAllClinicsApi();
    if (!mounted) return;

    if (resp.success && resp.data != null) {
      setState(() {
        _clinics = resp.data!;
        _isLoadingClinics = false;

        // ✅ EDIT MODE FIX: Only prefill services AFTER clinics are loaded
        if (widget.appointmentToEdit != null &&
            _clinicController.text.isNotEmpty) {
          final match = _clinics
              .where((c) => c.name.trim().toLowerCase() ==
                  _clinicController.text.trim().toLowerCase())
              .toList();

          if (match.isNotEmpty) {
            final clinic = match.first;
            _selectedClinicId = clinic.id;

            // Assign appointment types from clinic; ensure edit value is in list
            _appointmentTypes = List<String>.from(clinic.services);
            final editType = widget.appointmentToEdit!.type;
            if (editType != null &&
                editType.isNotEmpty &&
                !_appointmentTypes.any((s) => s.trim().toLowerCase() == editType.trim().toLowerCase())) {
              _appointmentTypes.insert(0, editType);
            }
            // Use exact string from options so dropdown shows the selection
            if (_selectedAppointmentType != null && _selectedAppointmentType!.isNotEmpty && _appointmentTypes.isNotEmpty) {
              final typeLower = _selectedAppointmentType!.trim().toLowerCase();
              final match = _appointmentTypes.where((s) => s.trim().toLowerCase() == typeLower);
              _selectedAppointmentType = match.isNotEmpty ? match.first : _selectedAppointmentType;
            }
          }
        }
      });
    } else {
      setState(() {
        _isLoadingClinics = false;
      });
    }
  }

  void _scrollToSelectedPet() {
    // Wait for the next frame to ensure the widget is rendered
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // First, scroll the main scroll view to show the pet selection section
      if (_petSelectionKey.currentContext != null) {
        Scrollable.ensureVisible(
          _petSelectionKey.currentContext!,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          alignment: 0.0,
        );
      }
      
      // Then, scroll the horizontal pet list to show the selected pet
      if (_selectedPetId != null && _userPets.isNotEmpty) {
        final selectedIndex = _userPets.indexWhere((pet) => pet.id == _selectedPetId);
        if (selectedIndex >= 0 && _petListScrollController.hasClients) {
          // Calculate scroll position: each pet card is 120px wide + 12px padding
          final cardWidth = 120.0;
          final padding = 12.0;
          final scrollPosition = (selectedIndex * (cardWidth + padding)) - 50; // Offset to show card better
          
          Future.delayed(const Duration(milliseconds: 400), () {
            if (_petListScrollController.hasClients) {
              _petListScrollController.animateTo(
                scrollPosition.clamp(0.0, _petListScrollController.position.maxScrollExtent),
                duration: const Duration(milliseconds: 500),
                curve: Curves.easeInOut,
              );
            }
          });
        }
      }
    });
  }

  @override
  void dispose() {
    _mainScrollController.dispose();
    _petListScrollController.dispose();
    _clinicController.dispose();
    _symptomsController.dispose();
    _durationController.dispose();
    _treatmentDetailsController.dispose();
    _conditionsController.dispose();
    _medicationsController.dispose();
    _surgeriesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: SingleChildScrollView(
                controller: _mainScrollController,
                physics: const ClampingScrollPhysics(),
                padding: const EdgeInsets.only(
                  left: 16,
                  right: 16,
                  top: 0,
                  bottom: 0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Pet Selection Section
                    Container(
                      key: _petSelectionKey,
                      child: _buildPetSelectionSection(),
                    ),
                    const SizedBox(height: 16),
                    // Owner Details Card
                    _buildOwnerDetailsCard(),
                    const SizedBox(height: 16),
                    // Appointment Details Section
                    _buildAppointmentDetailsSection(),
                    const SizedBox(height: 16),
                    // Reason for Visit Section
                    _buildReasonForVisitSection(),
                    const SizedBox(height: 16),
                    // Medical History Section
                    _buildMedicalHistorySection(),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
            _buildSubmitButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(
              Icons.arrow_back_ios,
              size: 20,
              color: Colors.black87,
            ),
            onPressed: () => Navigator.pop(context),
          ),
          Expanded(
            child: Text(
              widget.appointmentToEdit != null
                  ? S.of(context)!.appointmentEditTitle
                  : S.of(context)!.appointmentBookingTitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Colors.black87,
              ),
            ),
          ),
          const SizedBox(width: 48),
        ],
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
            S.of(context)!.commonOptional,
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

  Widget _buildPetSelectionSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              S.of(context)!.appointmentSelectYourPet,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Colors.black87,
              ),
            ),
            const SizedBox(width: 4),
            const Text(
              '*',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Colors.red,
              ),
            ),
          ],
        ),
        if (_petError != null) ...[
          const SizedBox(height: 8),
          Text(
            _petError!,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.red,
            ),
          ),
        ],
        const SizedBox(height: 16),
        if (_isLoadingPets)
          _petSkeletonList()
        else if (_userPets.isNotEmpty)
          SizedBox(
            height: 140,
            child: ListView.builder(
              controller: _petListScrollController,
              scrollDirection: Axis.horizontal,
              physics: const ClampingScrollPhysics(), // Prevent stretching/overscroll
              itemCount: _userPets.length,
              itemBuilder: (context, index) {
                final pet = _userPets[index];
                final isSelected = _selectedPetId == pet.id;
                return Padding(
                  padding: EdgeInsets.only(
                    right: index == _userPets.length - 1 ? 0 : 12,
                  ),
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedPetId = pet.id;
                        _petError = null; // Clear error when selected
                      });
                    },
                    child: Container(
                      width: 120,
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: isSelected
                              ? const Color(0xFF4E6BDF)
                              : Colors.grey.shade300,
                          width: isSelected ? 2.5 : 1.5,
                        ),
                        borderRadius: BorderRadius.circular(12),
                        color: isSelected
                            ? const Color(0xFFF0F4FF)
                            : Colors.white,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isSelected
                                    ? const Color(0xFF3B6FF5)
                                    : Colors.grey.shade300,
                                width: isSelected ? 2.5 : 1.5,
                              ),
                              color: Colors.white,
                            ),
                            child: ClipOval(
                              child: (pet.photoUrl != null && pet.photoUrl!.isNotEmpty)
                                  ? Image.network(
                                      pet.photoUrl!.startsWith('http') || pet.photoUrl!.startsWith('https')
                                          ? pet.photoUrl!
                                          : '$mediaBaseUrl${pet.photoUrl!}',
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => Container(
                                        color: Colors.brown.shade100.withOpacity(0.2),
                                        child: Icon(
                                          Icons.pets,
                                          color: Colors.brown,
                                          size: 30,
                                        ),
                                      ),
                                    )
                                  : Container(
                                      color: Colors.brown.shade100.withOpacity(0.2),
                                      child: Icon(
                                        Icons.pets,
                                        color: Colors.brown,
                                        size: 30,
                                      ),
                                    ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            pet.name,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: Colors.black87,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            pet.species.name,
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey.shade600,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          )
        else
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Icon(Icons.pets, size: 48, color: Colors.grey.shade400),
                const SizedBox(height: 12),
                Text(
                  S.of(context)!.appointmentNoPetsFound,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade700,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  // 🧱 Step 1: Add a reusable Pet Skeleton Card
  Widget _petSkeletonCard() {
    return Container(
      width: 120,
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
        color: Colors.white,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Avatar skeleton
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.grey.shade300,
            ),
          ),
          const SizedBox(height: 10),

          // Name skeleton
          Container(
            width: 60,
            height: 12,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(height: 6),

          // Species skeleton
          Container(
            width: 40,
            height: 10,
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ],
      ),
    );
  }

  // 🧱 Step 2: Skeleton list for loading state
  Widget _petSkeletonList() {
    return SizedBox(
      height: 140,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const ClampingScrollPhysics(), // Prevent stretching/overscroll
        itemCount: 4, // number of skeleton cards
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, index) => _petSkeletonCard(),
      ),
    );
  }

  Widget _buildOwnerDetailsCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(12),
        color: Colors.grey.shade50,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.person_outline,
                size: 24,
                color: Color(0xFF4E6BDF),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  S.of(context)!.ownerDetailsTitle,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Colors.black87,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_isLoadingUser)
            _buildOwnerDetailsSkeleton()
          else if (_userError != null)
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Icon(Icons.error_outline, color: Colors.red.shade300, size: 32),
                  const SizedBox(height: 8),
                  Text(
                    _userError!,
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: _fetchUser,
                    child: Text(S.of(context)!.commonRetry),
                  ),
                ],
              ),
            )
          else if (_currentUser != null) ...[
            _buildOwnerDetailRow(S.of(context)!.appointmentOwnerName, _currentUser!.fullName),
            const SizedBox(height: 12),
            _buildOwnerDetailRow(S.of(context)!.appointmentOwnerMobile, _currentUser!.mobileNumber.isNotEmpty 
                ? _currentUser!.mobileNumber 
                : S.of(context)!.commonNotProvided),
            const SizedBox(height: 12),
            _buildOwnerDetailRow(S.of(context)!.appointmentOwnerEmail, _currentUser!.email),
            const SizedBox(height: 12),
            _buildOwnerDetailRow(S.of(context)!.appointmentOwnerAddress, _currentUser!.address.isNotEmpty 
                ? _currentUser!.address 
                : S.of(context)!.commonNotProvided),
          ]
          else
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                S.of(context)!.appointmentUserInfoNotAvailable,
                style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildOwnerDetailRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 80,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade600,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: Colors.black87,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOwnerDetailsSkeleton() {
    return Column(
      children: [
        _buildSkeletonRow(),
        const SizedBox(height: 12),
        _buildSkeletonRow(),
        const SizedBox(height: 12),
        _buildSkeletonRow(),
        const SizedBox(height: 12),
        _buildSkeletonRow(),
      ],
    );
  }

  Widget _buildSkeletonRow() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 80,
          height: 16,
          decoration: BoxDecoration(
            color: Colors.grey.shade300,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Container(
            height: 16,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAppointmentDetailsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          S.of(context)!.appointmentDetailsTitle,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 16),
        if (_isLoadingClinics)
          Container(
            height: 48,
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: const Center(
              child: SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          )
        else
          BottomSheetDropdown(
            label: '${S.of(context)!.appointmentDetailsClinic} *',
            value: _clinicController.text.isNotEmpty
                ? _clinicController.text
                : null,
            options: _clinics.map((c) => c.name).toList(),
            onChanged: (value) {
              if (value == null) {
                setState(() {
                  _clinicController.clear();
                  _selectedClinicId = null;
                });
                return;
              }

              final match =
                  _clinics.where((c) => c.name == value).toList();
              setState(() {
                _clinicController.text = value;
                _selectedClinicId =
                    match.isNotEmpty ? match.first.id : null;
                _clinicError = null; // Clear error when selected

                // ✅ LOAD SERVICES DYNAMICALLY
                _appointmentTypes =
                    match.isNotEmpty ? match.first.services : [];

                _selectedAppointmentType = null;
                _appointmentTypeError = null; // Clear type error when clinic changes
              });
            },
            hint: S.of(context)!.appointmentDetailsClinicHint,
          ),
        if (_clinicError != null) ...[
          const SizedBox(height: 4),
          Text(
            _clinicError!,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.red,
            ),
          ),
        ],
        const SizedBox(height: 16),
        // FIX: Use key to force recreation & disable until loaded
        BottomSheetDropdown(
          key: ValueKey(_selectedClinicId),
          label: '${S.of(context)!.appointmentDetailsType} *',
          value: _selectedAppointmentType,
          options: _appointmentTypes,
          onChanged: _appointmentTypes.isEmpty
              ? (value) {}
              : (value) {
                  setState(() {
                    _selectedAppointmentType = value;
                    _appointmentTypeError = null; // Clear error when selected
                  });
                },
          hint: _appointmentTypes.isEmpty
              ? S.of(context)!.appointmentSelectClinicFirst
              : S.of(context)!.appointmentDetailsType,
        ),
        if (_appointmentTypeError != null) ...[
          const SizedBox(height: 4),
          Text(
            _appointmentTypeError!,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.red,
            ),
          ),
        ],
        const SizedBox(height: 16),
        _buildDatePicker(
          S.of(context)!.appointmentDetailsDate,
          _appointmentDate,
          (date) => setState(() {
            _appointmentDate = date;
            _dateError = null; // Clear error when selected
          }),
          errorText: _dateError,
          isRequired: true,
        ),
        const SizedBox(height: 16),
        _buildTimePicker(
          S.of(context)!.appointmentDetailsTime,
          _appointmentTime,
          (time) => setState(() {
            _appointmentTime = time;
            _timeError = null; // Clear error when selected
          }),
          errorText: _timeError,
          isRequired: true,
        ),
      ],
    );
  }

  Widget _buildReasonForVisitSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          S.of(context)!.reasonForVisitTitle,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 16),
        _buildTextField(
          S.of(context)!.reasonForVisitProblem,
          _symptomsController,
          S.of(context)!.reasonForVisitProblemHint,
          maxLines: 3,
          isRequired: true,
          errorText: _problemError,
          onClearError: () => _problemError = null,
        ),
        const SizedBox(height: 16),
        _buildTextField(
          S.of(context)!.reasonForVisitDuration,
          _durationController,
          S.of(context)!.reasonForVisitDurationHint,
          isRequired: true,
          errorText: _durationError,
          onClearError: () => _durationError = null,
        ),
        const SizedBox(height: 16),
        BottomSheetDropdown(
          label: '${S.of(context)!.reasonForVisitUrgency} ${S.of(context)!.commonOptional}',
          value: _selectedUrgency,
          options: _urgencyOptions,
          onChanged: (value) => setState(() => _selectedUrgency = value),
          hint: S.of(context)!.reasonForVisitUrgency,
        ),
        const SizedBox(height: 16),
        _fieldLabel(
          label: S.of(context)!.reasonForVisitPreviousTreatment,
          isRequired: false,
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _buildRadioOption(
                S.of(context)!.reasonForVisitPreviousTreatmentYes,
                'yes',
                _previousTreatment,
                (value) => setState(() => _previousTreatment = value),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildRadioOption(
                S.of(context)!.reasonForVisitPreviousTreatmentNo,
                'no',
                _previousTreatment,
                (value) => setState(() => _previousTreatment = value),
              ),
            ),
          ],
        ),
        if (_previousTreatment == 'yes') ...[
          const SizedBox(height: 16),
          _buildTextField(
            S.of(context)!.reasonForVisitPreviousTreatmentDetails,
            _treatmentDetailsController,
            S.of(context)!.reasonForVisitPreviousTreatmentDetails,
            maxLines: 3,
          ),
        ],
      ],
    );
  }

  Widget _buildMedicalHistorySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          S.of(context)!.medicalHistoryTitle,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 16),
        BottomSheetDropdown(
          label: '${S.of(context)!.medicalHistoryVaccination} ${S.of(context)!.commonOptional}',
          value: _vaccinationStatus,
          options: [
            S.of(context)!.medicalHistoryVaccinationUpToDate,
            S.of(context)!.medicalHistoryVaccinationNotSure,
          ],
          onChanged: (value) => setState(() => _vaccinationStatus = value),
          hint: S.of(context)!.medicalHistoryVaccination,
        ),
        const SizedBox(height: 16),
        _buildTextField(
          S.of(context)!.medicalHistoryConditions,
          _conditionsController,
          S.of(context)!.medicalHistoryConditionsHint,
          maxLines: 3,
          isRequired: false,
        ),
        const SizedBox(height: 16),
        _buildTextField(
          S.of(context)!.medicalHistoryMedications,
          _medicationsController,
          S.of(context)!.medicalHistoryMedicationsHint,
          maxLines: 3,
          isRequired: false,
        ),
        const SizedBox(height: 16),
        _buildTextField(
          S.of(context)!.medicalHistorySurgeries,
          _surgeriesController,
          S.of(context)!.medicalHistorySurgeriesHint,
          maxLines: 3,
          isRequired: false,
        ),
      ],
    );
  }

  Widget _buildTextField(
    String label,
    TextEditingController controller,
    String hint, {
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    bool isRequired = false,
    String? errorText,
    void Function()? onClearError,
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
          style: const TextStyle(color: Colors.black87, fontSize: 14),
          onChanged: (value) {
            if (errorText != null && value.isNotEmpty && onClearError != null) {
              setState(onClearError);
            }
          },
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Colors.grey.shade400),
            errorText: errorText,
            errorStyle: const TextStyle(color: Colors.red, fontSize: 12),
            filled: true,
            fillColor: Colors.grey.shade50,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                color: errorText != null ? Colors.red : Colors.grey.shade300,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                color: errorText != null ? Colors.red : Colors.grey.shade300,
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
          ),
        ),
      ],
    );
  }

  Widget _buildDatePicker(
    String label,
    DateTime? selectedDate,
    Function(DateTime?) onDateChanged, {
    String? errorText,
    bool isRequired = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _fieldLabel(label: label, isRequired: isRequired),
        if (errorText != null) ...[
          const SizedBox(height: 4),
          Text(
            errorText,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.red,
            ),
          ),
        ],
        const SizedBox(height: 8),
        GestureDetector(
          onTap: () async {
            final date = await showDatePicker(
              context: context,
              initialDate: selectedDate ?? DateTime.now(),
              firstDate: DateTime.now(),
              lastDate: DateTime.now().add(const Duration(days: 365)),
            );
            if (date != null) {
              onDateChanged(date);
            }
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              border: Border.all(
                color: errorText != null ? Colors.red : Colors.grey.shade300,
                width: errorText != null ? 1.5 : 1,
              ),
              borderRadius: BorderRadius.circular(8),
              color: Colors.grey.shade50,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  selectedDate != null
                      ? '${selectedDate.day}/${selectedDate.month}/${selectedDate.year}'
                      : S.of(context)!.addPetSelectDate,
                  style: TextStyle(
                    color: selectedDate != null
                        ? Colors.black87
                        : Colors.grey.shade400,
                    fontSize: 14,
                  ),
                ),
                Icon(
                  Icons.calendar_today,
                  color: errorText != null ? Colors.red : Colors.grey.shade600,
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTimePicker(
    String label,
    TimeOfDay? selectedTime,
    Function(TimeOfDay?) onTimeChanged, {
    String? errorText,
    bool isRequired = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _fieldLabel(label: label, isRequired: isRequired),
        if (errorText != null) ...[
          const SizedBox(height: 4),
          Text(
            errorText,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.red,
            ),
          ),
        ],
        const SizedBox(height: 8),
        GestureDetector(
          onTap: () async {
            final time = await showTimePicker(
              context: context,
              initialTime: selectedTime ?? TimeOfDay.now(),
            );
            if (time != null) {
              onTimeChanged(time);
            }
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              border: Border.all(
                color: errorText != null ? Colors.red : Colors.grey.shade300,
                width: errorText != null ? 1.5 : 1,
              ),
              borderRadius: BorderRadius.circular(8),
              color: Colors.grey.shade50,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  selectedTime != null
                      ? selectedTime.format(context)
                      : S.of(context)!.appointmentDetailsTime,
                  style: TextStyle(
                    color: selectedTime != null
                        ? Colors.black87
                        : Colors.grey.shade400,
                    fontSize: 14,
                  ),
                ),
                Icon(
                  Icons.access_time,
                  color: errorText != null ? Colors.red : Colors.grey.shade600,
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRadioOption(
    String label,
    String value,
    String? groupValue,
    Function(String?) onChanged,
  ) {
    return GestureDetector(
      onTap: () => onChanged(value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          border: Border.all(
            color: groupValue == value
                ? const Color(0xFF4E6BDF)
                : Colors.grey.shade300,
            width: groupValue == value ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(8),
          color: groupValue == value ? const Color(0xFFF0F4FF) : Colors.white,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 16,
              height: 16,
              child: Radio<String>(
                value: value,
                groupValue: groupValue,
                onChanged: onChanged,
                activeColor: const Color(0xFF4E6BDF),
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                visualDensity: VisualDensity.compact,
              ),
            ),
            const SizedBox(width: 10),
            Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubmitButton() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: Colors.grey.shade200)),
      ),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF4E6BDF),
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          onPressed: _isFormValid() ? _submitAppointment : null,
          child: Text(
            widget.appointmentToEdit != null 
                ? S.of(context)!.appointmentUpdateSubmit 
                : S.of(context)!.appointmentBookingSubmit,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 16,
            ),
          ),
        ),
      ),
    );
  }

  bool _validateForm() {
    bool isValid = true;
    setState(() {
      // Clear all errors first
      _petError = null;
      _clinicError = null;
      _appointmentTypeError = null;
      _dateError = null;
      _timeError = null;
      _problemError = null;
      _durationError = null;

      // Validate required fields
      if (_selectedPetId == null) {
        _petError = S.of(context)!.appointmentPleaseSelectPet;
        isValid = false;
      }
      if (_clinicController.text.isEmpty || _selectedClinicId == null) {
        _clinicError = S.of(context)!.appointmentPleaseSelectClinic;
        isValid = false;
      }
      if (_selectedAppointmentType == null) {
        _appointmentTypeError = S.of(context)!.appointmentPleaseSelectType;
        isValid = false;
      }
      if (_appointmentDate == null) {
        _dateError = S.of(context)!.appointmentPleaseSelectDate;
        isValid = false;
      }
      if (_appointmentTime == null) {
        _timeError = S.of(context)!.appointmentPleaseSelectTime;
        isValid = false;
      }
      if (_symptomsController.text.isEmpty) {
        _problemError = S.of(context)!.appointmentPleaseDescribeProblem;
        isValid = false;
      }
      if (_durationController.text.isEmpty) {
        _durationError = S.of(context)!.appointmentPleaseSpecifyDuration;
        isValid = false;
      }
    });
    return isValid;
  }

  bool _isFormValid() {
    return _selectedPetId != null &&
        _clinicController.text.isNotEmpty &&
        _selectedClinicId != null &&
        _selectedAppointmentType != null &&
        _appointmentDate != null &&
        _appointmentTime != null &&
        _symptomsController.text.isNotEmpty &&
        _durationController.text.isNotEmpty;
  }

  Future<void> _submitAppointment() async {
    // Validate all required fields
    if (!_validateForm()) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(S.of(context)!.appointmentBookingValidation),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Ensure we have a clinic id to send to backend
    if (_selectedClinicId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(S.of(context)!.appointmentPleaseSelectClinic),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Show loading indicator
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(),
      ),
    );

    try {
      // Format time as HH:mm
      final timeStr = '${_appointmentTime!.hour.toString().padLeft(2, '0')}:${_appointmentTime!.minute.toString().padLeft(2, '0')}';

      // Convert arrays from strings if needed
      List<String>? existingConditionsList;
      if (_conditionsController.text.isNotEmpty) {
        existingConditionsList = _conditionsController.text
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList();
      }

      List<String>? currentMedicationList;
      if (_medicationsController.text.isNotEmpty) {
        currentMedicationList = _medicationsController.text
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList();
      }

      List<String>? pastSurgeriesList;
      if (_surgeriesController.text.isNotEmpty) {
        pastSurgeriesList = _surgeriesController.text
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList();
      }

      // Submit or update appointment to backend
      final response = widget.appointmentToEdit != null
          ? await updateAppointmentApi(
              appointmentId: widget.appointmentToEdit!.id,
              patientID: _selectedPetId,
              vetclinic: _selectedClinicId,
              appointmentType: _selectedAppointmentType,
              preferredDate: _appointmentDate,
              preferredTimeSlot: timeStr,
              problem: _symptomsController.text,
              sinceWhen: _durationController.text.isNotEmpty 
                  ? _durationController.text 
                  : 'N/A',
              urgencyLevel: _selectedUrgency,
              previousTreatmentTaken: _previousTreatment == 'yes',
              treatmentDetail: _previousTreatment == 'yes' 
                  ? _treatmentDetailsController.text 
                  : null,
              vaccinationStatus: _vaccinationStatus,
              existingConditions: existingConditionsList?.isNotEmpty == true 
                  ? existingConditionsList 
                  : null,
              currentMedication: currentMedicationList?.isNotEmpty == true 
                  ? currentMedicationList 
                  : null,
              pastSurgeries: pastSurgeriesList?.isNotEmpty == true 
                  ? pastSurgeriesList 
                  : null,
            )
          : await createAppointmentApi(
              patientID: _selectedPetId!,
              vetclinic: _selectedClinicId!,
              appointmentType: _selectedAppointmentType!,
              preferredDate: _appointmentDate!,
              preferredTimeSlot: timeStr,
              problem: _symptomsController.text,
              sinceWhen: _durationController.text.isNotEmpty 
                  ? _durationController.text 
                  : 'N/A',
              urgencyLevel: _selectedUrgency,
              previousTreatmentTaken: _previousTreatment == 'yes',
              treatmentDetail: _previousTreatment == 'yes' 
                  ? _treatmentDetailsController.text 
                  : null,
              vaccinationStatus: _vaccinationStatus,
              existingConditions: existingConditionsList?.isNotEmpty == true 
                  ? existingConditionsList 
                  : null,
              currentMedication: currentMedicationList?.isNotEmpty == true 
                  ? currentMedicationList 
                  : null,
              pastSurgeries: pastSurgeriesList?.isNotEmpty == true 
                  ? pastSurgeriesList 
                  : null,
            );

      // Close loading indicator
      if (mounted) {
        Navigator.pop(context);
      }

      if (response.success) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                response.message ?? 
                (widget.appointmentToEdit != null 
                    ? S.of(context)!.appointmentUpdatedSuccess 
                    : S.of(context)!.appointmentBookingSuccess),
              ),
              backgroundColor: Colors.green,
            ),
          );
        }

        // Navigate back after a short delay
        Future.delayed(const Duration(seconds: 1), () {
          if (mounted) {
            Navigator.pop(context);
          }
        });
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(response.message ?? S.of(context)!.appointmentFailedToCreate),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      // Close loading indicator
      if (mounted) {
        Navigator.pop(context);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${S.of(context)!.appointmentErrorCreating}: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
