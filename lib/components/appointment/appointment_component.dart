import 'package:flutter/material.dart';
import '../../generated/l10n.dart';
import '../../actions/actions.dart';
import 'appointments_screen.dart';
import 'appointment_booking_screen.dart';
import '../reusable/bottom_sheet_dropdown.dart';

class AppointmentComponent extends StatefulWidget {
  const AppointmentComponent({super.key});

  @override
  State<AppointmentComponent> createState() => _AppointmentComponentState();
}

class _AppointmentComponentState extends State<AppointmentComponent> {
  String _selectedPetId = 'all';
  List<Patient> _pets = [];
  bool _isLoadingPets = false;

  // 🟦 FILTER STATE
  DateTime? _filterDate;
  String _filterStatus = 'all'; // all | active | past | cancelled

  @override
  void initState() {
    super.initState();
    _fetchPets();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Rebuild whenever the locale changes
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
      });
    } else {
      setState(() {
        _isLoadingPets = false;
      });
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
          _buildActionRow(),
          const SizedBox(height: 0),
          Expanded(child: _buildContent()),
        ],
      ),
    );
  }

  Widget _buildPetSelector() {
    if (_isLoadingPets) {
      return SizedBox(
        height: 85,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          physics: const ClampingScrollPhysics(), // Prevent stretching/overscroll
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
                    height: 12,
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
          physics: const ClampingScrollPhysics(), // Prevent stretching/overscroll
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: _pets.length + 1, // +1 for "All Pets"
        itemBuilder: (context, index) {
          // First item is "All Pets"
          if (index == 0) {
            final isSelected = _selectedPetId == 'all';
            return GestureDetector(
              onTap: () => setState(() => _selectedPetId = 'all'),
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
                          color: isSelected
                              ? const Color(0xFF3B6FF5)
                              : Colors.grey.shade300,
                          width: isSelected ? 2.5 : 1.5,
                        ),
                        color: Colors.white,
                      ),
                      child: Center(
                        child: Text(
                          S.of(context)!.appointmentsAll,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: isSelected
                                ? const Color(0xFF3B6FF5)
                                : Colors.grey.shade600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      S.of(context)!.appointmentsAllPets,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: isSelected
                            ? const Color(0xFF3B6FF5)
                            : Colors.grey.shade700,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          // Pet items
          final pet = _pets[index - 1];
          final isSelected = _selectedPetId == pet.id;
          final color = colors[(index - 1) % colors.length];
          final hasPhoto = pet.photoUrl != null && pet.photoUrl!.isNotEmpty;

          return GestureDetector(
            onTap: () => setState(() => _selectedPetId = pet.id),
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
                        color: isSelected
                            ? const Color(0xFF3B6FF5)
                            : Colors.grey.shade300,
                        width: isSelected ? 2.5 : 1.5,
                      ),
                      color: Colors.white,
                    ),
                    child: ClipOval(
                      child: hasPhoto
                          ? Image.network(
                              pet.photoUrl!.startsWith('http') || pet.photoUrl!.startsWith('https')
                                ? pet.photoUrl!
                                : '$mediaBaseUrl${pet.photoUrl!}',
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
                  const SizedBox(height: 4),
                  Text(
                    pet.name,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: isSelected
                          ? const Color(0xFF3B6FF5)
                          : Colors.grey.shade700,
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

  // 🟦 REPLACEMENT: Compact row with Add + Filter
  Widget _buildActionRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          // ADD APPOINTMENT BUTTON
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AppointmentBookingScreen(),
                  ),
                );
              },
              icon: const Icon(Icons.add, size: 20),
              label: Text(
                S.of(context)!.appointmentsAddAppointment,
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF3B6FF5),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          // FILTER BUTTON
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: _openFilterSheet,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(12),
                color: Colors.white,
              ),
              child: const Icon(
                Icons.filter_list,
                color: Color(0xFF3B6FF5),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 🟦 FILTER BOTTOM SHEET
  void _openFilterSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        DateTime? tempDate = _filterDate;
        String tempStatus = _filterStatus;

        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: Container(
                color: Colors.white, // Guarantee pure white background for the bottom sheet
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Filter Appointments',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 20),
                    // DATE PICKER
                    OutlinedButton.icon(
                      icon: const Icon(Icons.calendar_today, color: Colors.black),
                      label: Text(
                        tempDate == null
                            ? 'Select date'
                            : '${tempDate!.day.toString().padLeft(2, '0')}/${tempDate!.month.toString().padLeft(2, '0')}/${tempDate!.year}',
                        style: const TextStyle(color: Colors.black),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.black,
                        backgroundColor: Colors.white,
                        side: BorderSide(color: Colors.grey.shade300),
                      ),
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: tempDate ?? DateTime.now(),
                          firstDate: DateTime(2023),
                          lastDate: DateTime(2035),
                        );
                        if (picked != null) {
                          setModalState(() => tempDate = picked);
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                    // STATUS — BottomSheetDropdown with enforced white bg + black text
                    BottomSheetDropdown(
                      label: S.of(context)!.appointmentStatus,
                      hint: S.of(context)!.appointmentSelectStatus,
                      value: tempStatus == 'all'
                          ? null
                          : {
                              'active': S.of(context)!.appointmentUpcoming,
                              'past': S.of(context)!.appointmentsPast,
                              'cancelled': S.of(context)!.appointmentsCancelled,
                            }[tempStatus],
                      options: [S.of(context)!.appointmentsAll, S.of(context)!.appointmentUpcoming, S.of(context)!.appointmentsPast, S.of(context)!.appointmentsCancelled],
                      onChanged: (value) {
                        setModalState(() {
                          tempStatus =                         value == S.of(context)!.appointmentUpcoming
                              ? 'active'
                              : value == S.of(context)!.appointmentsPast
                                  ? 'past'
                                  : value == S.of(context)!.appointmentsCancelled
                                      ? 'cancelled'
                                      : 'all';
                        });
                      },
                    ),
                    const SizedBox(height: 24),
                    // ACTION BUTTONS
                    Row(
                      children: [
                        Expanded(
                          child: TextButton(
                            onPressed: () {
                              setState(() {
                                _filterDate = null;
                                _filterStatus = 'all';
                              });
                              Navigator.pop(context);
                            },
                            child: Text(S.of(context)!.appointmentClear, style: const TextStyle(color: Colors.black)),
                          ),
                        ),
                        Expanded(
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: Colors.black,
                              elevation: 0,
                              side: const BorderSide(color: Colors.black12),
                            ),
                            onPressed: () {
                              setState(() {
                                _filterDate = tempDate;
                                _filterStatus = tempStatus;
                              });
                              Navigator.pop(context);
                            },
                            child: Text(S.of(context)!.appointmentApply, style: const TextStyle(color: Colors.black)),
                          ),
                        ),
                      ],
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

  Widget _buildContent() {
    // Display the AppointmentsScreen which handles all the appointment cards
    // Use Key to force widget recreation when petId changes
    return AppointmentsScreen(
      key: ValueKey('appointments_${_selectedPetId}_${_filterDate}_${_filterStatus}'),
      petId: _selectedPetId == 'all' ? null : _selectedPetId,
      filterDate: _filterDate,
      filterStatus: _filterStatus,
    );
  }
}
