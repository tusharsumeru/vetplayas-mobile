  import 'package:flutter/material.dart';
  import 'package:digitail_v1/generated/l10n.dart';
  import 'package:digitail_v1/models/appointment_model.dart';
  import 'package:digitail_v1/components/reusable/appointment_card.dart';
  import 'package:digitail_v1/actions/actions.dart';
  import 'package:digitail_v1/components/appointment/appointment_booking_screen.dart';
  import 'package:digitail_v1/components/reusable/bottom_sheet_dropdown.dart';

  class AppointmentsScreen extends StatefulWidget {
    final int initialTabIndex; // exists, but not used anymore
    final String? petId;
    final DateTime? filterDate;
    final String filterStatus; // all | active | past | cancelled

    const AppointmentsScreen({
      super.key,
      this.initialTabIndex = 0,
      this.petId,
      this.filterDate,
      this.filterStatus = 'all',
    });

    @override
    State<AppointmentsScreen> createState() => _AppointmentsScreenState();
  }

  class _AppointmentsScreenState extends State<AppointmentsScreen> {
    List<AppointmentModel> _appointments = [];
    bool _isLoading = false;
    String? _errorMessage;

    final Map<String, String> _statusMap = const {
      'All': 'all',
      'Upcoming': 'active',
      'Past': 'past',
      'Cancelled': 'cancelled',
    };

    String _statusLabelFromValue(String value) {
      return _statusMap.entries
          .firstWhere(
            (e) => e.value == value,
            orElse: () => const MapEntry('All', 'all'),
          )
          .key;
    }

    @override
    void initState() {
      super.initState();
      _fetchAppointments();
    }

    @override
    void didUpdateWidget(covariant AppointmentsScreen oldWidget) {
      super.didUpdateWidget(oldWidget);
      // REFRESH APPOINTMENTS if petId, filterDate, or filterStatus changed
      if (oldWidget.petId != widget.petId ||
          oldWidget.filterDate != widget.filterDate ||
          oldWidget.filterStatus != widget.filterStatus) {
        _fetchAppointments();
      }
    }

    Future<void> _fetchAppointments() async {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });

      try {
        // Use the dedicated endpoint when a specific patient is selected
        final response = widget.petId != null && widget.petId!.isNotEmpty
            ? await getAppointmentsByPatientId(patientId: widget.petId!)
            : await getAllAppointmentsApi();
        print(response);

        if (!mounted) return;

        if (response.success && response.data != null) {
          setState(() {
            _appointments = response.data!
                .map((json) => AppointmentModel.fromJson(json))
                .toList();
            _isLoading = false;
          });
        } else {
          setState(() {
            _errorMessage = response.message ?? S.of(context)!.appointmentsFailedToFetch;
            _isLoading = false;
          });
        }
      } catch (e) {
        if (!mounted) return;
        setState(() {
          _errorMessage = '${S.of(context)!.appointmentsErrorFetching}: ${e.toString()}';
          _isLoading = false;
        });
      }
    }

    // FILTER LOGIC (LOCAL ONLY) - relies on widget.filterStatus and widget.filterDate (controlled by parent)
    List<AppointmentModel> _filteredAppointments() {
      return _appointments.where((apt) {
        if (widget.filterStatus != 'all' && apt.status != widget.filterStatus) {
          return false;
        }
        if (widget.filterDate != null) {
          final d = apt.appointmentDate;
          final f = widget.filterDate!;
          if (d.year != f.year || d.month != f.month || d.day != f.day) {
            return false;
          }
        }
        return true;
      }).toList();
    }

    @override
    Widget build(BuildContext context) {
      return Scaffold(
        backgroundColor: Colors.white,
        body: _buildAppointmentsList(),
      );
    }

    Widget _buildAppointmentsList() {
      if (_isLoading) {
        return _buildSkeletonLoading();
      }

      if (_errorMessage != null) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 64, color: Colors.red.shade300),
              const SizedBox(height: 16),
              Text(
                S.of(context)!.appointmentsErrorLoading,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _errorMessage!,
                style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _fetchAppointments,
                child: Text(S.of(context)!.commonRetry),
              ),
            ],
          ),
        );
      }

      final appointments = _filteredAppointments();

      if (appointments.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.calendar_today, size: 64, color: Colors.grey.shade300),
              const SizedBox(height: 16),
              Text(
                S.of(context)!.appointmentsNoAppointmentsTitle,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                widget.filterStatus == 'active'
                    ? S.of(context)!.appointmentsNoUpcoming
                    : widget.filterStatus == 'past'
                        ? S.of(context)!.appointmentsNoPast
                        : widget.filterStatus == 'cancelled'
                            ? S.of(context)!.appointmentsNoCancelled
                            : S.of(context)!.appointmentsNoMatchFilters,
                style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
              ),
            ],
          ),
        );
      }

      return ListView.builder(
        padding: const EdgeInsets.all(16),
        physics: const ClampingScrollPhysics(),
        itemCount: appointments.length,
        itemBuilder: (context, index) {
          final appointment = appointments[index];
          return AppointmentCard(
            appointment: appointment,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      AppointmentDetailScreen(appointment: appointment),
                ),
              );
            },
            onEdit: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => AppointmentBookingScreen(
                    appointmentToEdit: appointment,
                  ),
                ),
              ).then((_) {
                _fetchAppointments();
              });
            },
          );
        },
      );
    }

    Widget _buildSkeletonLoading() {
      return ListView.builder(
        padding: const EdgeInsets.all(16),
        physics: const ClampingScrollPhysics(),
        itemCount: 3,
        itemBuilder: (context, index) {
          return _buildSkeletonCard();
        },
      );
    }

    Widget _buildSkeletonCard() {
      return Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(12),
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Row: Pet Info + Status Badge
            Row(
              children: [
                // Pet Icon Skeleton
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.grey.shade300,
                  ),
                ),
                const SizedBox(width: 12),
                // Pet Name and Species Skeleton
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 120,
                        height: 16,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        width: 80,
                        height: 12,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ],
                  ),
                ),
                // Status Badge Skeleton
                Container(
                  width: 70,
                  height: 24,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Divider
            Container(height: 1, color: Colors.grey.shade200),
            const SizedBox(height: 12),
            // Date and Time Skeleton
            Row(
              children: [
                Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  width: 100,
                  height: 13,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const Spacer(),
                Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  width: 60,
                  height: 13,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Veterinarian and Clinic Skeleton
            Row(
              children: [
                Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(width: 8),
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
            const SizedBox(height: 8),
            Row(
              children: [
                Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(width: 8),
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
            const SizedBox(height: 12),
            // Type and Mode Skeleton
            Row(
              children: [
                Expanded(
                  child: Container(
                    height: 28,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Container(
                    height: 28,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(6),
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

  class AppointmentDetailScreen extends StatelessWidget {
    final AppointmentModel appointment;

    const AppointmentDetailScreen({super.key, required this.appointment});

    @override
    Widget build(BuildContext context) {
      return Scaffold(
        backgroundColor: const Color(0xFFF6F6F8),
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          title: Text(
            S.of(context)!.appointmentDetailsTitle,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Colors.black87,
            ),
          ),
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(
              Icons.arrow_back_ios,
              size: 20,
              color: Colors.black87,
            ),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          physics: const ClampingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Pet and Status Card
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade200),
                  borderRadius: BorderRadius.circular(12),
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.03),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      width: 70,
                      height: 70,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.brown.shade100,
                      ),
                      child: appointment.petPhotoUrl != null &&
                              appointment.petPhotoUrl!.isNotEmpty
                          ? ClipOval(
                              child: Image.network(
                                appointment.petPhotoUrl!.startsWith('http')
                                    ? appointment.petPhotoUrl!
                                    : '${mediaBaseUrl}${appointment.petPhotoUrl!}',
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => const Icon(
                                  Icons.pets,
                                  size: 40,
                                  color: Color(0xFF4E6BDF),
                                ),
                              ),
                            )
                          : const Icon(
                              Icons.pets,
                              size: 40,
                              color: Color(0xFF4E6BDF),
                            ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            appointment.petName,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: Colors.black87,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          _buildPetInfoText(appointment),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      // decoration: BoxDecoration(
                      //   color: _getStatusColor().withOpacity(0.15),
                      //   borderRadius: BorderRadius.circular(20),
                      // ),
                      // child: Text(
                      //   _getStatusLabel(),
                      //   style: TextStyle(
                      //     fontSize: 12,
                      //     fontWeight: FontWeight.w600,
                      //     color: _getStatusColor(),
                      //   ),
                      // ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              // Appointment Details Section
              _buildSectionCard(
                title: S.of(context)!.appointmentDetailsTitle,
                children: [
                  _buildDetailRow(
                    S.of(context)!.appointmentLabelDate,
                    '${appointment.appointmentDate.day}/${appointment.appointmentDate.month}/${appointment.appointmentDate.year}',
                  ),
                  const SizedBox(height: 8),
                  _buildDetailRow(
                    S.of(context)!.appointmentLabelTime,
                    appointment.appointmentTime.format(context),
                  ),
                  const SizedBox(height: 8),
                  _buildDetailRow(S.of(context)!.appointmentLabelType, appointment.type),
                ],
              ),
              const SizedBox(height: 16),
              // Clinic Details Section
              _buildSectionCard(
                title: S.of(context)!.appointmentClinicInfo,
                children: [
                  _buildDetailRow(S.of(context)!.appointmentLabelVetClinic, appointment.clinic),
                ],
              ),
              const SizedBox(height: 16),
              // Reason for Visit Section
              _buildSectionCard(
                title: S.of(context)!.appointmentReasonForVisit,
                children: [
                  _buildDetailRow(S.of(context)!.appointmentLabelSymptoms, appointment.symptoms),
                  const SizedBox(height: 8),
                  _buildDetailRow(S.of(context)!.appointmentLabelDuration, appointment.duration),
                  const SizedBox(height: 8),
                  _buildDetailRow(S.of(context)!.appointmentLabelUrgency, appointment.urgency),
                  if (appointment.previousTreatment != null) ...[
                    const SizedBox(height: 8),
                    _buildDetailRow(
                      S.of(context)!.appointmentLabelPreviousTreatment,
                      appointment.previousTreatment == 'yes' ? S.of(context)!.reasonForVisitPreviousTreatmentYes : S.of(context)!.reasonForVisitPreviousTreatmentNo,
                    ),
                  ],
                  if (appointment.treatmentDetails != null) ...[
                    const SizedBox(height: 8),
                    _buildDetailRow(
                      S.of(context)!.appointmentLabelTreatmentDetails,
                      appointment.treatmentDetails ?? '',
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 16),
              // Medical History Section
              _buildSectionCard(
                title: S.of(context)!.appointmentMedicalHistorySection,
                children: [
                  _buildDetailRow(
                    S.of(context)!.appointmentLabelVaccinationStatus,
                    appointment.vaccinationStatus,
                  ),
                  if (appointment.conditions != null) ...[
                    const SizedBox(height: 8),
                    _buildDetailRow(S.of(context)!.appointmentLabelConditions, appointment.conditions ?? ''),
                  ],
                  if (appointment.medications != null) ...[
                    const SizedBox(height: 8),
                    _buildDetailRow(S.of(context)!.appointmentLabelMedications, appointment.medications ?? ''),
                  ],
                  if (appointment.surgeries != null) ...[
                    const SizedBox(height: 8),
                    _buildDetailRow(S.of(context)!.appointmentLabelSurgeries, appointment.surgeries ?? ''),
                  ],
                ],
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      );
    }

    Widget _buildSectionCard({
      required String title,
      required List<Widget> children,
    }) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      );
    }

    Widget _buildDetailRow(String label, String value) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 2.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$label:',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Colors.black87,
                ),
              ),
            ),
          ],
        ),
      );
    }

    Widget _buildPetInfoText(AppointmentModel appointment) {
      if (appointment.petSpecies.isEmpty) {
        return const SizedBox.shrink();
      }

      // Build breed part
      String breedPart = '';
      if (appointment.petBreeds != null && appointment.petBreeds!.isNotEmpty) {
        if (appointment.petBreeds!.length == 1) {
          breedPart = appointment.petBreeds![0];
        } else if (appointment.petBreeds!.length == 2) {
          breedPart = '${appointment.petBreeds![0]} × ${appointment.petBreeds![1]}';
        } else {
          breedPart = appointment.petBreeds!.join(', ');
        }
      } else if (appointment.petBreed != null && appointment.petBreed!.isNotEmpty) {
        breedPart = appointment.petBreed!;
      }

      // Build gender part
      String genderPart = '';
      if (appointment.petGender != null && appointment.petGender!.isNotEmpty) {
        final gender = appointment.petGender!.toUpperCase();
        if (gender == 'MALE' || gender == 'M') {
          genderPart = 'M';
        } else if (gender == 'FEMALE' || gender == 'F') {
          genderPart = 'F';
        } else {
          genderPart = appointment.petGender!;
        }
      }

      String finalText = appointment.petSpecies;
      if (breedPart.isNotEmpty) {
        finalText += '($breedPart)';
      }
      if (genderPart.isNotEmpty) {
        finalText += genderPart;
      }

      return Text(
        finalText,
        style: TextStyle(
          fontSize: 12,
          color: Colors.grey.shade600,
        ),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      );
    }
  }