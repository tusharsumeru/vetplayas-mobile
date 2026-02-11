import 'package:flutter/material.dart';

class AppointmentModel {
  final String id;
  final String petId;
  final String petName;
  final String petSpecies;
  final String? petPhotoUrl; // NEW: Add this field for pet photo URL
  final String? petBreed; // For backward compatibility
  final List<String>? petBreeds; // List of breeds
  final String? petGender;
  final String? veterinarianName;
  final String clinic;
  final DateTime appointmentDate;
  final TimeOfDay appointmentTime;
  final String type;
  final String mode;
  final String status; // 'active', 'past', 'cancelled'
  final String symptoms;
  final String duration;
  final String urgency;
  final String? previousTreatment;
  final String? treatmentDetails;
  final String vaccinationStatus;
  final String? conditions;
  final String? medications;
  final String? surgeries;
  final DateTime createdAt;
  final DateTime? completedAt;

  AppointmentModel({
    required this.id,
    required this.petId,
    required this.petName,
    required this.petSpecies,
    this.petPhotoUrl,
    this.petBreed,
    this.petBreeds,
    this.petGender,
    this.veterinarianName,
    required this.clinic,
    required this.appointmentDate,
    required this.appointmentTime,
    required this.type,
    required this.mode,
    required this.status,
    required this.symptoms,
    required this.duration,
    required this.urgency,
    this.previousTreatment,
    this.treatmentDetails,
    required this.vaccinationStatus,
    this.conditions,
    this.medications,
    this.surgeries,
    required this.createdAt,
    this.completedAt,
  });

  factory AppointmentModel.fromJson(Map<String, dynamic> json) {
    // Parse appointment date - handle both 'appointmentDate' and 'preferredDate'
    DateTime appointmentDate;
    try {
      final dateStr = json['appointmentDate'] ?? json['preferredDate'];
      if (dateStr != null) {
        appointmentDate = DateTime.parse(dateStr.toString());
      } else {
        appointmentDate = DateTime.now();
      }
    } catch (e) {
      appointmentDate = DateTime.now();
    }

    // Parse appointment time - handle both 'appointmentTime' and 'preferredTimeSlot'
    TimeOfDay appointmentTime;
    final timeValue = json['appointmentTime'] ?? json['preferredTimeSlot'];
    if (timeValue != null) {
      final timeStr = timeValue.toString();
      final parts = timeStr.split(':');
      if (parts.length >= 2) {
        appointmentTime = TimeOfDay(
          hour: int.tryParse(parts[0]) ?? 0,
          minute: int.tryParse(parts[1]) ?? 0,
        );
      } else {
        appointmentTime = const TimeOfDay(hour: 0, minute: 0);
      }
    } else {
      appointmentTime = const TimeOfDay(hour: 0, minute: 0);
    }

    // Parse created at
    DateTime createdAt;
    try {
      final createdAtStr = json['createdAt'];
      if (createdAtStr != null) {
        createdAt = DateTime.parse(createdAtStr.toString());
      } else {
        createdAt = DateTime.now();
      }
    } catch (e) {
      createdAt = DateTime.now();
    }

    // Parse completed at
    DateTime? completedAt;
    if (json['completedAt'] != null) {
      try {
        completedAt = DateTime.parse(json['completedAt'].toString());
      } catch (e) {
        completedAt = null;
      }
    }

    // Get pet info - handle both nested object (patientID) and direct fields
    String petId = '';
    String petName = '';
    String petSpecies = '';
    String? petPhotoUrl;
    String? petBreed;
    List<String>? breedsList;
    String? petGender;
    
    // Backend sends patientID as populated object
    if (json['patientID'] != null) {
      if (json['patientID'] is Map<String, dynamic>) {
        final patient = json['patientID'] as Map<String, dynamic>;

        petId = patient['_id'] ?? patient['id'] ?? '';
        petName = patient['name'] ?? '';

        // ✅ FIXED IMAGE LOGIC
        if (patient['photoUrl'] != null && patient['photoUrl'].toString().isNotEmpty) {
          petPhotoUrl = patient['photoUrl'];
        } else if (patient['species'] is Map<String, dynamic>) {
          petPhotoUrl = patient['species']['image'];
        }

        // Handle species - could be object or string
        if (patient['species'] != null) {
          if (patient['species'] is Map<String, dynamic>) {
            petSpecies = patient['species']?['name'] ?? '';
          } else {
            petSpecies = patient['species'].toString();
          }
        }

        // Handle breeds - could be array of objects or array of strings
        if (patient['breeds'] != null && patient['breeds'] is List) {
          final breeds = patient['breeds'] as List;
          if (breeds.isNotEmpty) {
            final breedNames = breeds.map<String>((b) {
              if (b is Map<String, dynamic>) {
                return b['name'] ?? '';
              }
              return b.toString();
            }).where((name) => name.isNotEmpty).toList();
            
            if (breedNames.isNotEmpty) {
              breedsList = breedNames;
              // For backward compatibility, set petBreed
              petBreed = breedNames.length == 1 
                  ? breedNames[0] 
                  : breedNames.join(', ');
            }
          }
        }

        // Handle gender
        if (patient['gender'] != null) {
          petGender = patient['gender'].toString();
        }
      } else {
        petId = json['patientID'].toString();
      }
    } else {
      // Fallback to old format
      petId = json['petId'] ?? json['pet']?['_id'] ?? json['pet']?['id'] ?? '';
      petName = json['petName'] ?? json['pet']?['name'] ?? '';
      petSpecies = json['petSpecies'] ?? json['pet']?['species']?['name'] ?? json['pet']?['species'] ?? '';
      petPhotoUrl = json['petPhotoUrl'] ?? json['pet']?['photo'] ?? '';
      petBreed = json['petBreed'] ?? json['pet']?['breed']?.toString();
      petGender = json['petGender'] ?? json['pet']?['gender']?.toString();
    }

    // Handle symptoms/problem
    final symptoms = json['symptoms'] ?? json['problem'] ?? '';

    // Handle duration/sinceWhen
    final duration = json['duration'] ?? json['sinceWhen'] ?? '';

    // Handle urgency/urgencyLevel
    final urgency = json['urgency'] ?? json['urgencyLevel'] ?? 'Normal';

    // Handle previousTreatment/previousTreatmentTaken
    String? previousTreatment;
    if (json['previousTreatment'] != null) {
      previousTreatment = json['previousTreatment'].toString();
    } else if (json['previousTreatmentTaken'] != null) {
      previousTreatment = json['previousTreatmentTaken'] == true ? 'yes' : 'no';
    }

    // Handle treatmentDetails/treatmentDetail
    final treatmentDetails = json['treatmentDetails'] ?? json['treatmentDetail'];

    // Handle conditions - could be string or array
    String? conditions;
    if (json['conditions'] != null) {
      conditions = json['conditions'].toString();
    } else if (json['existingConditions'] != null) {
      if (json['existingConditions'] is List) {
        conditions = (json['existingConditions'] as List).join(', ');
      } else {
        conditions = json['existingConditions'].toString();
      }
    }

    // Handle medications - could be string or array
    String? medications;
    if (json['medications'] != null) {
      medications = json['medications'].toString();
    } else if (json['currentMedication'] != null) {
      if (json['currentMedication'] is List) {
        medications = (json['currentMedication'] as List).join(', ');
      } else {
        medications = json['currentMedication'].toString();
      }
    }

    // Handle surgeries - could be string or array
    String? surgeries;
    if (json['surgeries'] != null) {
      surgeries = json['surgeries'].toString();
    } else if (json['pastSurgeries'] != null) {
      if (json['pastSurgeries'] is List) {
        surgeries = (json['pastSurgeries'] as List).join(', ');
      } else {
        surgeries = json['pastSurgeries'].toString();
      }
    }

    // 🔥 NORMALIZE BACKEND STATUS → UI STATUS
    String rawStatus = json['status']?.toString().toLowerCase() ?? 'scheduled';
    String normalizedStatus;
    final now = DateTime.now();

    switch (rawStatus) {
      case 'scheduled':
      case 'upcoming':
        normalizedStatus = appointmentDate.isBefore(now) ? 'past' : 'active';
        break;

      case 'completed':
        normalizedStatus = 'past';
        break;

      case 'cancelled':
        normalizedStatus = 'cancelled';
        break;

      default:
        normalizedStatus = appointmentDate.isBefore(now) ? 'past' : 'active';
        break;
    }

    // Handle clinic/vetclinic
    String clinic = '';

    if (json['clinic'] != null && json['clinic'] is String) {
      clinic = json['clinic'];
    } else if (json['vetclinic'] != null && json['vetclinic'] is Map<String, dynamic>) {
      clinic = json['vetclinic']['clinic_name'] ?? '';
    }

    // Handle type/appointmentType
    final type = json['type'] ?? json['appointmentType'] ?? '';

    // Handle mode - might not be in backend response, default to empty
    final mode = json['mode'] ?? '';

    // Handle veterinarianName - might not be in backend, try to extract from vetclinic or default
    String? veterinarianName = json['veterinarianName'] ?? json['veterinarian']?['name'] ?? '';
    if (veterinarianName != null && veterinarianName!.isEmpty && clinic.isNotEmpty) {
      // Try to extract from clinic name if it contains doctor info
      veterinarianName = clinic;
    }

    return AppointmentModel(
      id: json['_id'] ?? json['id'] ?? '',
      petId: petId,
      petName: petName,
      petSpecies: petSpecies,
      petPhotoUrl: petPhotoUrl,
      petBreed: petBreed,
      petBreeds: breedsList,
      petGender: petGender,
      veterinarianName: veterinarianName,
      clinic: clinic,
      appointmentDate: appointmentDate,
      appointmentTime: appointmentTime,
      type: type,
      mode: mode,
      status: normalizedStatus,
      symptoms: symptoms,
      duration: duration,
      urgency: urgency,
      previousTreatment: previousTreatment,
      treatmentDetails: treatmentDetails,
      vaccinationStatus: json['vaccinationStatus'] ?? '',
      conditions: conditions,
      medications: medications,
      surgeries: surgeries,
      createdAt: createdAt,
      completedAt: completedAt,
    );
  }
}
