import 'package:flutter/material.dart';
import 'package:digitail_v1/generated/l10n.dart';
import 'package:digitail_v1/models/appointment_model.dart';
import 'package:digitail_v1/actions/actions.dart';

// TODO: Move to config if needed // TODO: <--- Change this if needed

class AppointmentCard extends StatelessWidget {
  final AppointmentModel appointment;
  final VoidCallback onTap;
  final VoidCallback? onEdit;

  const AppointmentCard({
    super.key,
    required this.appointment,
    required this.onTap,
    this.onEdit,
  });

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  Widget _buildPetInfoText() {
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
        // More than 2 breeds, join with comma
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

    // Build final text: species(breed)F/M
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

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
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
            // Top Row: Pet Info
            Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.brown.shade100,
                  ),
                  // --- PATCH START: Render pet image if available, else fallback ---
                  child: appointment.petPhotoUrl != null &&
                          appointment.petPhotoUrl!.isNotEmpty
                      ? ClipOval(
                          child: Image.network(
                            appointment.petPhotoUrl!.startsWith('http')
                                ? appointment.petPhotoUrl!
                                : '${mediaBaseUrl}${appointment.petPhotoUrl!}',
                            width: 50,
                            height: 50,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => const Icon(
                              Icons.pets,
                              size: 28,
                              color: Color(0xFF4E6BDF),
                            ),
                          ),
                        )
                      : const Icon(
                          Icons.pets,
                          size: 28,
                          color: Color(0xFF4E6BDF),
                        ),
                  // --- PATCH END ---
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        appointment.petName,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 4),
                      _buildPetInfoText(),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Divider
            Container(height: 1, color: Colors.grey.shade200),
            const SizedBox(height: 12),
            // Appointment Details
            Row(
              children: [
                Icon(
                  Icons.calendar_today,
                  size: 16,
                  color: Colors.grey.shade600,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _formatDate(appointment.appointmentDate),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey.shade700,
                    ),
                  ),
                ),
                Icon(Icons.access_time, size: 16, color: Colors.grey.shade600),
                const SizedBox(width: 8),
                Text(
                  appointment.appointmentTime.format(context),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey.shade700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Vet Clinic
            Row(
              children: [
                Icon(
                  Icons.location_on_outlined,
                  size: 16,
                  color: Colors.grey.shade600,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    appointment.clinic,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey.shade700,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // View and Edit Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: onTap,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      side: BorderSide(color: Colors.grey.shade300),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      S.of(context)!.commonView,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: onEdit ?? onTap,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF4E6BDF),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      S.of(context)!.commonEdit,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
