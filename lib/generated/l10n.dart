import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'l10n_en.dart';
import 'l10n_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of S
/// returned by `S.of(context)`.
///
/// Applications need to include `S.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/l10n.dart';
///
/// return MaterialApp(
///   localizationsDelegates: S.localizationsDelegates,
///   supportedLocales: S.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the S.supportedLocales
/// property.
abstract class S {
  S(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static S? of(BuildContext context) {
    return Localizations.of<S>(context, S);
  }

  static const LocalizationsDelegate<S> delegate = _SDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Digitail'**
  String get appTitle;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navPets.
  ///
  /// In en, this message translates to:
  /// **'Pets'**
  String get navPets;

  /// No description provided for @navAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get navAdd;

  /// No description provided for @navAppointments.
  ///
  /// In en, this message translates to:
  /// **'Appointments'**
  String get navAppointments;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @settingsAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get settingsAccount;

  /// No description provided for @settingsPreferences.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get settingsPreferences;

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAbout;

  /// No description provided for @settingsLogout.
  ///
  /// In en, this message translates to:
  /// **'Log Out'**
  String get settingsLogout;

  /// No description provided for @settingsActivity.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get settingsActivity;

  /// No description provided for @settingsPets.
  ///
  /// In en, this message translates to:
  /// **'Pets'**
  String get settingsPets;

  /// No description provided for @settingsPersonalDetails.
  ///
  /// In en, this message translates to:
  /// **'Personal details'**
  String get settingsPersonalDetails;

  /// No description provided for @settingsChangePassword.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get settingsChangePassword;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageSpanish.
  ///
  /// In en, this message translates to:
  /// **'Spanish'**
  String get languageSpanish;

  /// No description provided for @settingsFormats.
  ///
  /// In en, this message translates to:
  /// **'Formats'**
  String get settingsFormats;

  /// No description provided for @settingsNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get settingsNotifications;

  /// No description provided for @settingsDiscoverClinics.
  ///
  /// In en, this message translates to:
  /// **'Discover clinics'**
  String get settingsDiscoverClinics;

  /// No description provided for @settingsPayment.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get settingsPayment;

  /// No description provided for @settingsShareDigitail.
  ///
  /// In en, this message translates to:
  /// **'Share Digitail'**
  String get settingsShareDigitail;

  /// No description provided for @settingsEmailUs.
  ///
  /// In en, this message translates to:
  /// **'Email us'**
  String get settingsEmailUs;

  /// No description provided for @settingsAccountDeletion.
  ///
  /// In en, this message translates to:
  /// **'Account deletion request'**
  String get settingsAccountDeletion;

  /// No description provided for @settingsPrivacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get settingsPrivacyPolicy;

  /// No description provided for @versionNumber.
  ///
  /// In en, this message translates to:
  /// **'VERSION NUMBER 2.7.26'**
  String get versionNumber;

  /// No description provided for @greetingHello.
  ///
  /// In en, this message translates to:
  /// **'Hello Alex'**
  String get greetingHello;

  /// No description provided for @greetingGoodMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning!'**
  String get greetingGoodMorning;

  /// No description provided for @homeUpcomingAppointments.
  ///
  /// In en, this message translates to:
  /// **'Upcoming Appointments'**
  String get homeUpcomingAppointments;

  /// No description provided for @homeRequiresAttention.
  ///
  /// In en, this message translates to:
  /// **'Requires Attention'**
  String get homeRequiresAttention;

  /// No description provided for @homeLatestVisit.
  ///
  /// In en, this message translates to:
  /// **'Latest Visit'**
  String get homeLatestVisit;

  /// No description provided for @homeMoreToDo.
  ///
  /// In en, this message translates to:
  /// **'More to Do'**
  String get homeMoreToDo;

  /// No description provided for @homeLearning.
  ///
  /// In en, this message translates to:
  /// **'Learning'**
  String get homeLearning;

  /// No description provided for @homeViewAll.
  ///
  /// In en, this message translates to:
  /// **'View All'**
  String get homeViewAll;

  /// No description provided for @homeAddAppointment.
  ///
  /// In en, this message translates to:
  /// **'+ Add appointment'**
  String get homeAddAppointment;

  /// No description provided for @homeRecords.
  ///
  /// In en, this message translates to:
  /// **'Records'**
  String get homeRecords;

  /// No description provided for @homeProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get homeProfile;

  /// No description provided for @homeDiary.
  ///
  /// In en, this message translates to:
  /// **'Diary'**
  String get homeDiary;

  /// No description provided for @homeGeneralHealth.
  ///
  /// In en, this message translates to:
  /// **'General Health'**
  String get homeGeneralHealth;

  /// No description provided for @homeNoUpcomingAppointments.
  ///
  /// In en, this message translates to:
  /// **'Currently you have no upcoming appointments'**
  String get homeNoUpcomingAppointments;

  /// No description provided for @homeRequiresAttentionDescription.
  ///
  /// In en, this message translates to:
  /// **'Once you have clinic visits, due dates for vaccines and medication will be visible here.'**
  String get homeRequiresAttentionDescription;

  /// No description provided for @homeLatestVisitDescription.
  ///
  /// In en, this message translates to:
  /// **'Once you and your pet visit your doctor, all your visit summaries will be visible here.'**
  String get homeLatestVisitDescription;

  /// No description provided for @homeSummariesSuffix.
  ///
  /// In en, this message translates to:
  /// **'SUMMARIES'**
  String get homeSummariesSuffix;

  /// No description provided for @homeAddDiaryUpdates.
  ///
  /// In en, this message translates to:
  /// **'Add updates to your pet diary'**
  String get homeAddDiaryUpdates;

  /// No description provided for @homeDiscoverLearningSpace.
  ///
  /// In en, this message translates to:
  /// **'Discover your learning space'**
  String get homeDiscoverLearningSpace;

  /// No description provided for @homeLessonsAvailable.
  ///
  /// In en, this message translates to:
  /// **'2 lessons available for you'**
  String get homeLessonsAvailable;

  /// No description provided for @homeDiaryQuickGeneral.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get homeDiaryQuickGeneral;

  /// No description provided for @homeDiaryQuickMedical.
  ///
  /// In en, this message translates to:
  /// **'Medical'**
  String get homeDiaryQuickMedical;

  /// No description provided for @homeDiaryQuickBehaviour.
  ///
  /// In en, this message translates to:
  /// **'Behavior'**
  String get homeDiaryQuickBehaviour;

  /// No description provided for @homeDiaryQuickMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get homeDiaryQuickMore;

  /// No description provided for @diaryGeneral.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get diaryGeneral;

  /// No description provided for @diaryMedical.
  ///
  /// In en, this message translates to:
  /// **'Medical'**
  String get diaryMedical;

  /// No description provided for @diaryWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get diaryWeight;

  /// No description provided for @diaryTemperature.
  ///
  /// In en, this message translates to:
  /// **'Temperature'**
  String get diaryTemperature;

  /// No description provided for @diaryWater.
  ///
  /// In en, this message translates to:
  /// **'Water'**
  String get diaryWater;

  /// No description provided for @diaryFood.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get diaryFood;

  /// No description provided for @diaryPotty.
  ///
  /// In en, this message translates to:
  /// **'Potty'**
  String get diaryPotty;

  /// No description provided for @diaryGrooming.
  ///
  /// In en, this message translates to:
  /// **'Grooming'**
  String get diaryGrooming;

  /// No description provided for @diaryBehaviour.
  ///
  /// In en, this message translates to:
  /// **'Behaviour'**
  String get diaryBehaviour;

  /// No description provided for @diaryOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get diaryOther;

  /// No description provided for @diaryWhoIsItFor.
  ///
  /// In en, this message translates to:
  /// **'Who is it for?'**
  String get diaryWhoIsItFor;

  /// No description provided for @diaryAppointmentType.
  ///
  /// In en, this message translates to:
  /// **'Appointment Type'**
  String get diaryAppointmentType;

  /// No description provided for @diaryVaccination.
  ///
  /// In en, this message translates to:
  /// **'Vaccination'**
  String get diaryVaccination;

  /// No description provided for @diaryDeworming.
  ///
  /// In en, this message translates to:
  /// **'Deworming'**
  String get diaryDeworming;

  /// No description provided for @diaryCheckUp.
  ///
  /// In en, this message translates to:
  /// **'Check-up'**
  String get diaryCheckUp;

  /// No description provided for @diarySurgery.
  ///
  /// In en, this message translates to:
  /// **'Surgery'**
  String get diarySurgery;

  /// No description provided for @diaryDental.
  ///
  /// In en, this message translates to:
  /// **'Dental'**
  String get diaryDental;

  /// No description provided for @appointmentsPast.
  ///
  /// In en, this message translates to:
  /// **'Past'**
  String get appointmentsPast;

  /// No description provided for @appointmentsCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get appointmentsCancelled;

  /// No description provided for @appointmentsAllPets.
  ///
  /// In en, this message translates to:
  /// **'ALL PETS'**
  String get appointmentsAllPets;

  /// No description provided for @appointmentsAll.
  ///
  /// In en, this message translates to:
  /// **'ALL'**
  String get appointmentsAll;

  /// No description provided for @appointmentsNoAppointments.
  ///
  /// In en, this message translates to:
  /// **'You currently have no appointments'**
  String get appointmentsNoAppointments;

  /// No description provided for @appointmentsAddAppointment.
  ///
  /// In en, this message translates to:
  /// **'Add appointment'**
  String get appointmentsAddAppointment;

  /// No description provided for @appointmentsErrorLoading.
  ///
  /// In en, this message translates to:
  /// **'Error loading appointments'**
  String get appointmentsErrorLoading;

  /// No description provided for @appointmentsFailedToFetch.
  ///
  /// In en, this message translates to:
  /// **'Failed to fetch appointments'**
  String get appointmentsFailedToFetch;

  /// No description provided for @appointmentsErrorFetching.
  ///
  /// In en, this message translates to:
  /// **'Error fetching appointments'**
  String get appointmentsErrorFetching;

  /// No description provided for @appointmentsNoAppointmentsTitle.
  ///
  /// In en, this message translates to:
  /// **'No appointments'**
  String get appointmentsNoAppointmentsTitle;

  /// No description provided for @appointmentsNoUpcoming.
  ///
  /// In en, this message translates to:
  /// **'You have no upcoming appointments'**
  String get appointmentsNoUpcoming;

  /// No description provided for @appointmentsNoPast.
  ///
  /// In en, this message translates to:
  /// **'You have no past appointments'**
  String get appointmentsNoPast;

  /// No description provided for @appointmentsNoCancelled.
  ///
  /// In en, this message translates to:
  /// **'You have no cancelled appointments'**
  String get appointmentsNoCancelled;

  /// No description provided for @appointmentsNoMatchFilters.
  ///
  /// In en, this message translates to:
  /// **'No appointments match your filters'**
  String get appointmentsNoMatchFilters;

  /// No description provided for @appointmentsUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get appointmentsUpcoming;

  /// No description provided for @changePasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Change Password'**
  String get changePasswordTitle;

  /// No description provided for @changePasswordCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current Password'**
  String get changePasswordCurrent;

  /// No description provided for @changePasswordNew.
  ///
  /// In en, this message translates to:
  /// **'New Password'**
  String get changePasswordNew;

  /// No description provided for @changePasswordConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm New Password'**
  String get changePasswordConfirm;

  /// No description provided for @changePasswordStrength.
  ///
  /// In en, this message translates to:
  /// **'Password Strength'**
  String get changePasswordStrength;

  /// No description provided for @changePasswordWeak.
  ///
  /// In en, this message translates to:
  /// **'Weak'**
  String get changePasswordWeak;

  /// No description provided for @changePasswordFair.
  ///
  /// In en, this message translates to:
  /// **'Fair'**
  String get changePasswordFair;

  /// No description provided for @changePasswordStrong.
  ///
  /// In en, this message translates to:
  /// **'Strong'**
  String get changePasswordStrong;

  /// No description provided for @changePasswordRequirement8Chars.
  ///
  /// In en, this message translates to:
  /// **'8+ chars'**
  String get changePasswordRequirement8Chars;

  /// No description provided for @changePasswordRequirementUppercase.
  ///
  /// In en, this message translates to:
  /// **'Uppercase'**
  String get changePasswordRequirementUppercase;

  /// No description provided for @changePasswordRequirementLowercase.
  ///
  /// In en, this message translates to:
  /// **'Lowercase'**
  String get changePasswordRequirementLowercase;

  /// No description provided for @changePasswordRequirementNumber.
  ///
  /// In en, this message translates to:
  /// **'Number'**
  String get changePasswordRequirementNumber;

  /// No description provided for @changePasswordRequirementSpecial.
  ///
  /// In en, this message translates to:
  /// **'Special char'**
  String get changePasswordRequirementSpecial;

  /// No description provided for @changePasswordButton.
  ///
  /// In en, this message translates to:
  /// **'CHANGE PASSWORD'**
  String get changePasswordButton;

  /// No description provided for @changePasswordForgot.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get changePasswordForgot;

  /// No description provided for @changePasswordRecover.
  ///
  /// In en, this message translates to:
  /// **'RECOVER PASSWORD'**
  String get changePasswordRecover;

  /// No description provided for @changePasswordMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get changePasswordMatch;

  /// No description provided for @changePasswordHintCurrent.
  ///
  /// In en, this message translates to:
  /// **'Enter current password'**
  String get changePasswordHintCurrent;

  /// No description provided for @changePasswordHintNew.
  ///
  /// In en, this message translates to:
  /// **'Create new password'**
  String get changePasswordHintNew;

  /// No description provided for @changePasswordHintConfirm.
  ///
  /// In en, this message translates to:
  /// **'Re-enter password'**
  String get changePasswordHintConfirm;

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @notificationsStayUpdated.
  ///
  /// In en, this message translates to:
  /// **'Stay Updated'**
  String get notificationsStayUpdated;

  /// No description provided for @notificationsNotGetting.
  ///
  /// In en, this message translates to:
  /// **'You are not getting important updates about your pet'**
  String get notificationsNotGetting;

  /// No description provided for @notificationsEnable.
  ///
  /// In en, this message translates to:
  /// **'Enable notifications'**
  String get notificationsEnable;

  /// No description provided for @notificationsPreferences.
  ///
  /// In en, this message translates to:
  /// **'Notification Preferences'**
  String get notificationsPreferences;

  /// No description provided for @notificationsAppointments.
  ///
  /// In en, this message translates to:
  /// **'Appointment Reminders'**
  String get notificationsAppointments;

  /// No description provided for @notificationsAppointmentsDesc.
  ///
  /// In en, this message translates to:
  /// **'Get reminded about upcoming appointments'**
  String get notificationsAppointmentsDesc;

  /// No description provided for @notificationsMedical.
  ///
  /// In en, this message translates to:
  /// **'Medical Alerts'**
  String get notificationsMedical;

  /// No description provided for @notificationsMedicalDesc.
  ///
  /// In en, this message translates to:
  /// **'Important updates about your pet\'s health'**
  String get notificationsMedicalDesc;

  /// No description provided for @notificationsVaccination.
  ///
  /// In en, this message translates to:
  /// **'Vaccination Reminders'**
  String get notificationsVaccination;

  /// No description provided for @notificationsVaccinationDesc.
  ///
  /// In en, this message translates to:
  /// **'Reminders for upcoming vaccinations'**
  String get notificationsVaccinationDesc;

  /// No description provided for @notificationsClinic.
  ///
  /// In en, this message translates to:
  /// **'Clinic Updates'**
  String get notificationsClinic;

  /// No description provided for @notificationsClinicDesc.
  ///
  /// In en, this message translates to:
  /// **'News and updates from your vet clinic'**
  String get notificationsClinicDesc;

  /// No description provided for @notificationsPromo.
  ///
  /// In en, this message translates to:
  /// **'Promotional Offers'**
  String get notificationsPromo;

  /// No description provided for @notificationsPromoDesc.
  ///
  /// In en, this message translates to:
  /// **'Special offers and promotions'**
  String get notificationsPromoDesc;

  /// No description provided for @notificationsSuccess.
  ///
  /// In en, this message translates to:
  /// **'Notifications enabled successfully!'**
  String get notificationsSuccess;

  /// No description provided for @discoverClinicTitle.
  ///
  /// In en, this message translates to:
  /// **'Connect with a Provider'**
  String get discoverClinicTitle;

  /// No description provided for @discoverClinicVet.
  ///
  /// In en, this message translates to:
  /// **'Connect with your vet practice'**
  String get discoverClinicVet;

  /// No description provided for @discoverClinicFind.
  ///
  /// In en, this message translates to:
  /// **'FIND MY CLINIC'**
  String get discoverClinicFind;

  /// No description provided for @discoverClinicQR.
  ///
  /// In en, this message translates to:
  /// **'Scan QR code to connect'**
  String get discoverClinicQR;

  /// No description provided for @discoverClinicOpenQR.
  ///
  /// In en, this message translates to:
  /// **'OPEN QR SCANNER'**
  String get discoverClinicOpenQR;

  /// No description provided for @discoverClinicCantFind.
  ///
  /// In en, this message translates to:
  /// **'Can\'t find your practice?'**
  String get discoverClinicCantFind;

  /// No description provided for @discoverClinicExplore.
  ///
  /// In en, this message translates to:
  /// **'EXPLORE CLINICS'**
  String get discoverClinicExplore;

  /// No description provided for @diaryAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Diary'**
  String get diaryAddTitle;

  /// No description provided for @diarySave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get diarySave;

  /// No description provided for @diaryPublicDesc.
  ///
  /// In en, this message translates to:
  /// **'\"Public\" makes the event visible to your practice.'**
  String get diaryPublicDesc;

  /// No description provided for @diaryTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get diaryTitleLabel;

  /// No description provided for @diaryTitleHint.
  ///
  /// In en, this message translates to:
  /// **'Enter title'**
  String get diaryTitleHint;

  /// No description provided for @diaryServiceLabel.
  ///
  /// In en, this message translates to:
  /// **'Service'**
  String get diaryServiceLabel;

  /// No description provided for @diaryServiceHint.
  ///
  /// In en, this message translates to:
  /// **'Select a service'**
  String get diaryServiceHint;

  /// No description provided for @diaryNotesLabel.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get diaryNotesLabel;

  /// No description provided for @diaryNotesHint.
  ///
  /// In en, this message translates to:
  /// **'Add notes'**
  String get diaryNotesHint;

  /// No description provided for @diaryAddFiles.
  ///
  /// In en, this message translates to:
  /// **'Add files'**
  String get diaryAddFiles;

  /// No description provided for @diaryPhotoVideo.
  ///
  /// In en, this message translates to:
  /// **'Photo & Video'**
  String get diaryPhotoVideo;

  /// No description provided for @diaryDocument.
  ///
  /// In en, this message translates to:
  /// **'Document'**
  String get diaryDocument;

  /// No description provided for @diaryDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get diaryDateLabel;

  /// No description provided for @diaryTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get diaryTimeLabel;

  /// No description provided for @diaryTypePublic.
  ///
  /// In en, this message translates to:
  /// **'Public'**
  String get diaryTypePublic;

  /// No description provided for @diaryTypePrivate.
  ///
  /// In en, this message translates to:
  /// **'Private'**
  String get diaryTypePrivate;

  /// No description provided for @addPetTitle.
  ///
  /// In en, this message translates to:
  /// **'Add New Pet'**
  String get addPetTitle;

  /// No description provided for @addPetNameQuestion.
  ///
  /// In en, this message translates to:
  /// **'What is the name of your pet?'**
  String get addPetNameQuestion;

  /// No description provided for @addPetNameHint.
  ///
  /// In en, this message translates to:
  /// **'Pet name'**
  String get addPetNameHint;

  /// No description provided for @addPetBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get addPetBack;

  /// No description provided for @addPetContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get addPetContinue;

  /// No description provided for @addPetDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get addPetDone;

  /// No description provided for @addPetTypeQuestion.
  ///
  /// In en, this message translates to:
  /// **'What kind of pet is your pet?'**
  String get addPetTypeQuestion;

  /// No description provided for @addPetBreedQuestion.
  ///
  /// In en, this message translates to:
  /// **'What kind of breed is your pet?'**
  String get addPetBreedQuestion;

  /// No description provided for @addPetBreedLabel.
  ///
  /// In en, this message translates to:
  /// **'Breed'**
  String get addPetBreedLabel;

  /// No description provided for @addPetBreedHint.
  ///
  /// In en, this message translates to:
  /// **'Type breed here'**
  String get addPetBreedHint;

  /// No description provided for @addPetGenderQuestion.
  ///
  /// In en, this message translates to:
  /// **'What gender is your pet?'**
  String get addPetGenderQuestion;

  /// No description provided for @addPetMale.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get addPetMale;

  /// No description provided for @addPetFemale.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get addPetFemale;

  /// No description provided for @addPetGenderUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get addPetGenderUnknown;

  /// No description provided for @addPetBirthQuestion.
  ///
  /// In en, this message translates to:
  /// **'When was your pet born?'**
  String get addPetBirthQuestion;

  /// No description provided for @addPetBirthdate.
  ///
  /// In en, this message translates to:
  /// **'Birthdate'**
  String get addPetBirthdate;

  /// No description provided for @addPetAge.
  ///
  /// In en, this message translates to:
  /// **'Age'**
  String get addPetAge;

  /// No description provided for @addPetSelectDate.
  ///
  /// In en, this message translates to:
  /// **'Select date'**
  String get addPetSelectDate;

  /// No description provided for @addPetYears.
  ///
  /// In en, this message translates to:
  /// **'Years'**
  String get addPetYears;

  /// No description provided for @addPetMonths.
  ///
  /// In en, this message translates to:
  /// **'Months'**
  String get addPetMonths;

  /// No description provided for @addPetDays.
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get addPetDays;

  /// No description provided for @addPetStateQuestion.
  ///
  /// In en, this message translates to:
  /// **'How is your pet\'s state now?'**
  String get addPetStateQuestion;

  /// No description provided for @addPetReproStatusLabel.
  ///
  /// In en, this message translates to:
  /// **'Reproductive Status'**
  String get addPetReproStatusLabel;

  /// No description provided for @addPetReproUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get addPetReproUnknown;

  /// No description provided for @addPetReproSpayed.
  ///
  /// In en, this message translates to:
  /// **'Spayed'**
  String get addPetReproSpayed;

  /// No description provided for @addPetReproNeutered.
  ///
  /// In en, this message translates to:
  /// **'Neutered'**
  String get addPetReproNeutered;

  /// No description provided for @addPetReproIntact.
  ///
  /// In en, this message translates to:
  /// **'Intact'**
  String get addPetReproIntact;

  /// No description provided for @addPetWeightLabel.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get addPetWeightLabel;

  /// No description provided for @addPetWeightSuffix.
  ///
  /// In en, this message translates to:
  /// **'lbs'**
  String get addPetWeightSuffix;

  /// No description provided for @addPetAllergiesLabel.
  ///
  /// In en, this message translates to:
  /// **'Allergies'**
  String get addPetAllergiesLabel;

  /// No description provided for @addPetAllergiesHint.
  ///
  /// In en, this message translates to:
  /// **'Add allergies'**
  String get addPetAllergiesHint;

  /// No description provided for @addPetPhotoQuestion.
  ///
  /// In en, this message translates to:
  /// **'Add a photo of your pet'**
  String get addPetPhotoQuestion;

  /// No description provided for @addPetTakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get addPetTakePhoto;

  /// No description provided for @addPetGallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get addPetGallery;

  /// No description provided for @petTypeDog.
  ///
  /// In en, this message translates to:
  /// **'Dog'**
  String get petTypeDog;

  /// No description provided for @petTypeCat.
  ///
  /// In en, this message translates to:
  /// **'Cat'**
  String get petTypeCat;

  /// No description provided for @petTypeHorse.
  ///
  /// In en, this message translates to:
  /// **'Horse'**
  String get petTypeHorse;

  /// No description provided for @petTypeBovine.
  ///
  /// In en, this message translates to:
  /// **'Bovine'**
  String get petTypeBovine;

  /// No description provided for @petTypeOvine.
  ///
  /// In en, this message translates to:
  /// **'Ovine'**
  String get petTypeOvine;

  /// No description provided for @petTypeCaprine.
  ///
  /// In en, this message translates to:
  /// **'Caprine'**
  String get petTypeCaprine;

  /// No description provided for @petTypePorcine.
  ///
  /// In en, this message translates to:
  /// **'Porcine'**
  String get petTypePorcine;

  /// No description provided for @petTypeAvian.
  ///
  /// In en, this message translates to:
  /// **'Avian'**
  String get petTypeAvian;

  /// No description provided for @petTypeParrot.
  ///
  /// In en, this message translates to:
  /// **'Parrot'**
  String get petTypeParrot;

  /// No description provided for @petTypeHamster.
  ///
  /// In en, this message translates to:
  /// **'Hamster'**
  String get petTypeHamster;

  /// No description provided for @petTypeGuineaPig.
  ///
  /// In en, this message translates to:
  /// **'Guinea pig'**
  String get petTypeGuineaPig;

  /// No description provided for @petTypeRabbit.
  ///
  /// In en, this message translates to:
  /// **'Rabbit'**
  String get petTypeRabbit;

  /// No description provided for @petTypeTurtle.
  ///
  /// In en, this message translates to:
  /// **'Turtle'**
  String get petTypeTurtle;

  /// No description provided for @petTypeSnake.
  ///
  /// In en, this message translates to:
  /// **'Snake'**
  String get petTypeSnake;

  /// No description provided for @petTypeFish.
  ///
  /// In en, this message translates to:
  /// **'Fish'**
  String get petTypeFish;

  /// No description provided for @petTypeCanary.
  ///
  /// In en, this message translates to:
  /// **'Canary'**
  String get petTypeCanary;

  /// No description provided for @petTypePigeon.
  ///
  /// In en, this message translates to:
  /// **'Pigeon'**
  String get petTypePigeon;

  /// No description provided for @petTypeGerbil.
  ///
  /// In en, this message translates to:
  /// **'Gerbil'**
  String get petTypeGerbil;

  /// No description provided for @petTypeOthers.
  ///
  /// In en, this message translates to:
  /// **'Others'**
  String get petTypeOthers;

  /// No description provided for @petTypeFerret.
  ///
  /// In en, this message translates to:
  /// **'Ferret'**
  String get petTypeFerret;

  /// No description provided for @petTypeChinchilla.
  ///
  /// In en, this message translates to:
  /// **'Chinchilla'**
  String get petTypeChinchilla;

  /// No description provided for @petTypeTarantula.
  ///
  /// In en, this message translates to:
  /// **'Tarantula'**
  String get petTypeTarantula;

  /// No description provided for @petTypeCommonDegu.
  ///
  /// In en, this message translates to:
  /// **'Common degu'**
  String get petTypeCommonDegu;

  /// No description provided for @petTypeUndefined.
  ///
  /// In en, this message translates to:
  /// **'Undefined'**
  String get petTypeUndefined;

  /// No description provided for @petTypeCamelid.
  ///
  /// In en, this message translates to:
  /// **'Camelid'**
  String get petTypeCamelid;

  /// No description provided for @petTypeDonkey.
  ///
  /// In en, this message translates to:
  /// **'Donkey'**
  String get petTypeDonkey;

  /// No description provided for @petTypeLizard.
  ///
  /// In en, this message translates to:
  /// **'Lizard'**
  String get petTypeLizard;

  /// No description provided for @petTypeHedgehog.
  ///
  /// In en, this message translates to:
  /// **'Hedgehog'**
  String get petTypeHedgehog;

  /// No description provided for @petTypeCorvidae.
  ///
  /// In en, this message translates to:
  /// **'Corvidae'**
  String get petTypeCorvidae;

  /// No description provided for @petTypeRat.
  ///
  /// In en, this message translates to:
  /// **'Rat'**
  String get petTypeRat;

  /// No description provided for @loginWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get loginWelcome;

  /// No description provided for @loginEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get loginEmailLabel;

  /// No description provided for @loginEmailHint.
  ///
  /// In en, this message translates to:
  /// **'you@example.com'**
  String get loginEmailHint;

  /// No description provided for @loginPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get loginPasswordLabel;

  /// No description provided for @loginPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get loginPasswordHint;

  /// No description provided for @loginButton.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get loginButton;

  /// No description provided for @loginSignupCta.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account? Sign up'**
  String get loginSignupCta;

  /// No description provided for @loginMissingFields.
  ///
  /// In en, this message translates to:
  /// **'Please enter email and password'**
  String get loginMissingFields;

  /// No description provided for @signupTitle.
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get signupTitle;

  /// No description provided for @signupNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get signupNameLabel;

  /// No description provided for @signupEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get signupEmailLabel;

  /// No description provided for @signupEmailHint.
  ///
  /// In en, this message translates to:
  /// **'you@example.com'**
  String get signupEmailHint;

  /// No description provided for @signupPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get signupPasswordLabel;

  /// No description provided for @signupPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Create a password'**
  String get signupPasswordHint;

  /// No description provided for @signupConfirmLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get signupConfirmLabel;

  /// No description provided for @signupConfirmHint.
  ///
  /// In en, this message translates to:
  /// **'Re-enter password'**
  String get signupConfirmHint;

  /// No description provided for @signupButton.
  ///
  /// In en, this message translates to:
  /// **'Sign up'**
  String get signupButton;

  /// No description provided for @signupLoginCta.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Login'**
  String get signupLoginCta;

  /// No description provided for @signupMissingFields.
  ///
  /// In en, this message translates to:
  /// **'Please fill all fields'**
  String get signupMissingFields;

  /// No description provided for @signupPasswordMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get signupPasswordMismatch;

  /// No description provided for @appointmentBookingTitle.
  ///
  /// In en, this message translates to:
  /// **'Book Appointment'**
  String get appointmentBookingTitle;

  /// No description provided for @appointmentBookingStep1.
  ///
  /// In en, this message translates to:
  /// **'Pet Details'**
  String get appointmentBookingStep1;

  /// No description provided for @appointmentBookingStep2.
  ///
  /// In en, this message translates to:
  /// **'Owner Details'**
  String get appointmentBookingStep2;

  /// No description provided for @appointmentBookingStep3.
  ///
  /// In en, this message translates to:
  /// **'Appointment Details'**
  String get appointmentBookingStep3;

  /// No description provided for @appointmentBookingStep4.
  ///
  /// In en, this message translates to:
  /// **'Reason for Visit'**
  String get appointmentBookingStep4;

  /// No description provided for @appointmentBookingStep5.
  ///
  /// In en, this message translates to:
  /// **'Medical History'**
  String get appointmentBookingStep5;

  /// No description provided for @petDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Pet Details'**
  String get petDetailsTitle;

  /// No description provided for @petDetailsDescription.
  ///
  /// In en, this message translates to:
  /// **'These help the vet know who is coming in'**
  String get petDetailsDescription;

  /// No description provided for @petDetailsName.
  ///
  /// In en, this message translates to:
  /// **'Pet Name'**
  String get petDetailsName;

  /// No description provided for @petDetailsNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter pet name'**
  String get petDetailsNameHint;

  /// No description provided for @petDetailsSpecies.
  ///
  /// In en, this message translates to:
  /// **'Species'**
  String get petDetailsSpecies;

  /// No description provided for @petDetailsSpeciesHint.
  ///
  /// In en, this message translates to:
  /// **'Select species'**
  String get petDetailsSpeciesHint;

  /// No description provided for @petDetailsBreed.
  ///
  /// In en, this message translates to:
  /// **'Breed'**
  String get petDetailsBreed;

  /// No description provided for @petDetailsBreedHint.
  ///
  /// In en, this message translates to:
  /// **'Enter breed (optional)'**
  String get petDetailsBreedHint;

  /// No description provided for @petDetailsAge.
  ///
  /// In en, this message translates to:
  /// **'Age / Date of Birth'**
  String get petDetailsAge;

  /// No description provided for @petDetailsGender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get petDetailsGender;

  /// No description provided for @petDetailsGenderMale.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get petDetailsGenderMale;

  /// No description provided for @petDetailsGenderFemale.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get petDetailsGenderFemale;

  /// No description provided for @petDetailsGenderNeutered.
  ///
  /// In en, this message translates to:
  /// **'Neutered'**
  String get petDetailsGenderNeutered;

  /// No description provided for @petDetailsGenderSpayed.
  ///
  /// In en, this message translates to:
  /// **'Spayed'**
  String get petDetailsGenderSpayed;

  /// No description provided for @petDetailsWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight (last known)'**
  String get petDetailsWeight;

  /// No description provided for @petDetailsWeightHint.
  ///
  /// In en, this message translates to:
  /// **'Enter weight in kg'**
  String get petDetailsWeightHint;

  /// No description provided for @petDetailsPhoto.
  ///
  /// In en, this message translates to:
  /// **'Pet Photo'**
  String get petDetailsPhoto;

  /// No description provided for @petDetailsPhotoOptional.
  ///
  /// In en, this message translates to:
  /// **'(optional, but great UX)'**
  String get petDetailsPhotoOptional;

  /// No description provided for @petDetailsUploadPhoto.
  ///
  /// In en, this message translates to:
  /// **'Upload Photo'**
  String get petDetailsUploadPhoto;

  /// No description provided for @petDetailsRequired.
  ///
  /// In en, this message translates to:
  /// **'Pet details are required'**
  String get petDetailsRequired;

  /// No description provided for @ownerDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Owner Details'**
  String get ownerDetailsTitle;

  /// No description provided for @ownerDetailsDescription.
  ///
  /// In en, this message translates to:
  /// **'Because pets don\'t answer calls (yet)'**
  String get ownerDetailsDescription;

  /// No description provided for @ownerDetailsFullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get ownerDetailsFullName;

  /// No description provided for @ownerDetailsFullNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your full name'**
  String get ownerDetailsFullNameHint;

  /// No description provided for @ownerDetailsMobile.
  ///
  /// In en, this message translates to:
  /// **'Mobile Number'**
  String get ownerDetailsMobile;

  /// No description provided for @ownerDetailsMobileHint.
  ///
  /// In en, this message translates to:
  /// **'Enter mobile number'**
  String get ownerDetailsMobileHint;

  /// No description provided for @ownerDetailsEmail.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get ownerDetailsEmail;

  /// No description provided for @ownerDetailsEmailHint.
  ///
  /// In en, this message translates to:
  /// **'Enter email address'**
  String get ownerDetailsEmailHint;

  /// No description provided for @ownerDetailsAddress.
  ///
  /// In en, this message translates to:
  /// **'Address / Area'**
  String get ownerDetailsAddress;

  /// No description provided for @ownerDetailsAddressHint.
  ///
  /// In en, this message translates to:
  /// **'Enter address (important for emergencies)'**
  String get ownerDetailsAddressHint;

  /// No description provided for @ownerDetailsRequired.
  ///
  /// In en, this message translates to:
  /// **'Owner details are required'**
  String get ownerDetailsRequired;

  /// No description provided for @appointmentDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Appointment Details'**
  String get appointmentDetailsTitle;

  /// No description provided for @appointmentDetailsDescription.
  ///
  /// In en, this message translates to:
  /// **'This is where scheduling sanity lives'**
  String get appointmentDetailsDescription;

  /// No description provided for @appointmentDetailsClinic.
  ///
  /// In en, this message translates to:
  /// **'Vet Clinic / Hospital Name'**
  String get appointmentDetailsClinic;

  /// No description provided for @appointmentDetailsClinicHint.
  ///
  /// In en, this message translates to:
  /// **'Select or enter clinic'**
  String get appointmentDetailsClinicHint;

  /// No description provided for @appointmentDetailsVet.
  ///
  /// In en, this message translates to:
  /// **'Preferred Vet'**
  String get appointmentDetailsVet;

  /// No description provided for @appointmentDetailsVetHint.
  ///
  /// In en, this message translates to:
  /// **'Optional - Select vet'**
  String get appointmentDetailsVetHint;

  /// No description provided for @appointmentDetailsType.
  ///
  /// In en, this message translates to:
  /// **'Appointment Type'**
  String get appointmentDetailsType;

  /// No description provided for @appointmentDetailsTypeConsultation.
  ///
  /// In en, this message translates to:
  /// **'Consultation'**
  String get appointmentDetailsTypeConsultation;

  /// No description provided for @appointmentDetailsTypeVaccination.
  ///
  /// In en, this message translates to:
  /// **'Vaccination'**
  String get appointmentDetailsTypeVaccination;

  /// No description provided for @appointmentDetailsTypeGrooming.
  ///
  /// In en, this message translates to:
  /// **'Grooming'**
  String get appointmentDetailsTypeGrooming;

  /// No description provided for @appointmentDetailsTypeSurgery.
  ///
  /// In en, this message translates to:
  /// **'Surgery Follow-up'**
  String get appointmentDetailsTypeSurgery;

  /// No description provided for @appointmentDetailsTypeEmergency.
  ///
  /// In en, this message translates to:
  /// **'Emergency'**
  String get appointmentDetailsTypeEmergency;

  /// No description provided for @appointmentDetailsDate.
  ///
  /// In en, this message translates to:
  /// **'Preferred Date'**
  String get appointmentDetailsDate;

  /// No description provided for @appointmentDetailsTime.
  ///
  /// In en, this message translates to:
  /// **'Preferred Time Slot'**
  String get appointmentDetailsTime;

  /// No description provided for @appointmentDetailsMode.
  ///
  /// In en, this message translates to:
  /// **'Mode'**
  String get appointmentDetailsMode;

  /// No description provided for @appointmentDetailsModeInClinic.
  ///
  /// In en, this message translates to:
  /// **'In-clinic'**
  String get appointmentDetailsModeInClinic;

  /// No description provided for @appointmentDetailsModeHomeVisit.
  ///
  /// In en, this message translates to:
  /// **'Home visit'**
  String get appointmentDetailsModeHomeVisit;

  /// No description provided for @appointmentDetailsModeOnline.
  ///
  /// In en, this message translates to:
  /// **'Online consultation'**
  String get appointmentDetailsModeOnline;

  /// No description provided for @appointmentDetailsRequired.
  ///
  /// In en, this message translates to:
  /// **'Appointment details are required'**
  String get appointmentDetailsRequired;

  /// No description provided for @reasonForVisitTitle.
  ///
  /// In en, this message translates to:
  /// **'Reason for Visit'**
  String get reasonForVisitTitle;

  /// No description provided for @reasonForVisitDescription.
  ///
  /// In en, this message translates to:
  /// **'This saves the vet\'s time and your money'**
  String get reasonForVisitDescription;

  /// No description provided for @reasonForVisitProblem.
  ///
  /// In en, this message translates to:
  /// **'Problem / Symptoms'**
  String get reasonForVisitProblem;

  /// No description provided for @reasonForVisitProblemHint.
  ///
  /// In en, this message translates to:
  /// **'Describe symptoms or concerns'**
  String get reasonForVisitProblemHint;

  /// No description provided for @reasonForVisitDuration.
  ///
  /// In en, this message translates to:
  /// **'Since when?'**
  String get reasonForVisitDuration;

  /// No description provided for @reasonForVisitDurationHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., 2 days, 1 week'**
  String get reasonForVisitDurationHint;

  /// No description provided for @reasonForVisitUrgency.
  ///
  /// In en, this message translates to:
  /// **'Urgency Level'**
  String get reasonForVisitUrgency;

  /// No description provided for @reasonForVisitUrgencyNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get reasonForVisitUrgencyNormal;

  /// No description provided for @reasonForVisitUrgencyUrgent.
  ///
  /// In en, this message translates to:
  /// **'Urgent'**
  String get reasonForVisitUrgencyUrgent;

  /// No description provided for @reasonForVisitUrgencyEmergency.
  ///
  /// In en, this message translates to:
  /// **'Emergency'**
  String get reasonForVisitUrgencyEmergency;

  /// No description provided for @reasonForVisitPreviousTreatment.
  ///
  /// In en, this message translates to:
  /// **'Previous treatment taken?'**
  String get reasonForVisitPreviousTreatment;

  /// No description provided for @reasonForVisitPreviousTreatmentYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get reasonForVisitPreviousTreatmentYes;

  /// No description provided for @reasonForVisitPreviousTreatmentNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get reasonForVisitPreviousTreatmentNo;

  /// No description provided for @reasonForVisitPreviousTreatmentDetails.
  ///
  /// In en, this message translates to:
  /// **'Treatment details (if any)'**
  String get reasonForVisitPreviousTreatmentDetails;

  /// No description provided for @reasonForVisitRequired.
  ///
  /// In en, this message translates to:
  /// **'Reason for visit is required'**
  String get reasonForVisitRequired;

  /// No description provided for @medicalHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Medical History'**
  String get medicalHistoryTitle;

  /// No description provided for @medicalHistoryDescription.
  ///
  /// In en, this message translates to:
  /// **'Goldmine for vets. Even partial data helps'**
  String get medicalHistoryDescription;

  /// No description provided for @medicalHistoryVaccination.
  ///
  /// In en, this message translates to:
  /// **'Vaccination Status'**
  String get medicalHistoryVaccination;

  /// No description provided for @medicalHistoryVaccinationUpToDate.
  ///
  /// In en, this message translates to:
  /// **'Up to date'**
  String get medicalHistoryVaccinationUpToDate;

  /// No description provided for @medicalHistoryVaccinationNotSure.
  ///
  /// In en, this message translates to:
  /// **'Not sure'**
  String get medicalHistoryVaccinationNotSure;

  /// No description provided for @medicalHistoryConditions.
  ///
  /// In en, this message translates to:
  /// **'Existing Conditions'**
  String get medicalHistoryConditions;

  /// No description provided for @medicalHistoryConditionsHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., allergies, diabetes'**
  String get medicalHistoryConditionsHint;

  /// No description provided for @medicalHistoryMedications.
  ///
  /// In en, this message translates to:
  /// **'Current Medications'**
  String get medicalHistoryMedications;

  /// No description provided for @medicalHistoryMedicationsHint.
  ///
  /// In en, this message translates to:
  /// **'List any current medications'**
  String get medicalHistoryMedicationsHint;

  /// No description provided for @medicalHistorySurgeries.
  ///
  /// In en, this message translates to:
  /// **'Past Surgeries'**
  String get medicalHistorySurgeries;

  /// No description provided for @medicalHistorySurgeriesHint.
  ///
  /// In en, this message translates to:
  /// **'List any past surgeries (if any)'**
  String get medicalHistorySurgeriesHint;

  /// No description provided for @medicalHistoryOptional.
  ///
  /// In en, this message translates to:
  /// **'(Optional but powerful)'**
  String get medicalHistoryOptional;

  /// No description provided for @appointmentBookingNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get appointmentBookingNext;

  /// No description provided for @appointmentBookingBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get appointmentBookingBack;

  /// No description provided for @appointmentBookingSubmit.
  ///
  /// In en, this message translates to:
  /// **'Book Appointment'**
  String get appointmentBookingSubmit;

  /// No description provided for @appointmentBookingSuccess.
  ///
  /// In en, this message translates to:
  /// **'Appointment booked successfully!'**
  String get appointmentBookingSuccess;

  /// No description provided for @appointmentBookingError.
  ///
  /// In en, this message translates to:
  /// **'Error booking appointment'**
  String get appointmentBookingError;

  /// No description provided for @appointmentBookingValidation.
  ///
  /// In en, this message translates to:
  /// **'Please fill all required fields'**
  String get appointmentBookingValidation;

  /// No description provided for @appointmentEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Appointment'**
  String get appointmentEditTitle;

  /// No description provided for @appointmentUpdateSubmit.
  ///
  /// In en, this message translates to:
  /// **'Update Appointment'**
  String get appointmentUpdateSubmit;

  /// No description provided for @appointmentUpdatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Appointment updated successfully'**
  String get appointmentUpdatedSuccess;

  /// No description provided for @appointmentSelectYourPet.
  ///
  /// In en, this message translates to:
  /// **'Select Your Pet'**
  String get appointmentSelectYourPet;

  /// No description provided for @appointmentNoPetsFound.
  ///
  /// In en, this message translates to:
  /// **'No pets found'**
  String get appointmentNoPetsFound;

  /// No description provided for @appointmentSelectClinicFirst.
  ///
  /// In en, this message translates to:
  /// **'Select clinic first'**
  String get appointmentSelectClinicFirst;

  /// No description provided for @appointmentFailedToFetchUser.
  ///
  /// In en, this message translates to:
  /// **'Failed to fetch user details'**
  String get appointmentFailedToFetchUser;

  /// No description provided for @appointmentErrorFetchingUser.
  ///
  /// In en, this message translates to:
  /// **'Error fetching user'**
  String get appointmentErrorFetchingUser;

  /// No description provided for @appointmentUserInfoNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'User information not available'**
  String get appointmentUserInfoNotAvailable;

  /// No description provided for @appointmentPleaseSelectPet.
  ///
  /// In en, this message translates to:
  /// **'Please select a pet'**
  String get appointmentPleaseSelectPet;

  /// No description provided for @appointmentPleaseSelectType.
  ///
  /// In en, this message translates to:
  /// **'Please select an appointment type'**
  String get appointmentPleaseSelectType;

  /// No description provided for @appointmentPleaseSelectDate.
  ///
  /// In en, this message translates to:
  /// **'Please select a date'**
  String get appointmentPleaseSelectDate;

  /// No description provided for @appointmentPleaseSelectTime.
  ///
  /// In en, this message translates to:
  /// **'Please select a time'**
  String get appointmentPleaseSelectTime;

  /// No description provided for @appointmentPleaseDescribeProblem.
  ///
  /// In en, this message translates to:
  /// **'Please describe the problem'**
  String get appointmentPleaseDescribeProblem;

  /// No description provided for @appointmentPleaseSpecifyDuration.
  ///
  /// In en, this message translates to:
  /// **'Please specify how long'**
  String get appointmentPleaseSpecifyDuration;

  /// No description provided for @appointmentOwnerName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get appointmentOwnerName;

  /// No description provided for @appointmentOwnerMobile.
  ///
  /// In en, this message translates to:
  /// **'Mobile'**
  String get appointmentOwnerMobile;

  /// No description provided for @appointmentOwnerEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get appointmentOwnerEmail;

  /// No description provided for @appointmentOwnerAddress.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get appointmentOwnerAddress;

  /// No description provided for @commonOptional.
  ///
  /// In en, this message translates to:
  /// **'(optional)'**
  String get commonOptional;

  /// No description provided for @commonNotProvided.
  ///
  /// In en, this message translates to:
  /// **'Not provided'**
  String get commonNotProvided;

  /// No description provided for @commonRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get commonRetry;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get commonEdit;

  /// No description provided for @commonView.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get commonView;

  /// No description provided for @commonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// No description provided for @commonAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get commonAdd;

  /// No description provided for @commonThisPet.
  ///
  /// In en, this message translates to:
  /// **'this pet'**
  String get commonThisPet;

  /// No description provided for @diaryUpdateTitle.
  ///
  /// In en, this message translates to:
  /// **'Diary Update'**
  String get diaryUpdateTitle;

  /// No description provided for @diaryUpdateButton.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get diaryUpdateButton;

  /// No description provided for @diaryDeletedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Diary deleted successfully'**
  String get diaryDeletedSuccess;

  /// No description provided for @petHistoryTabProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get petHistoryTabProfile;

  /// No description provided for @petHistoryTabDiary.
  ///
  /// In en, this message translates to:
  /// **'Diary'**
  String get petHistoryTabDiary;

  /// No description provided for @petHistoryTabRecords.
  ///
  /// In en, this message translates to:
  /// **'Records'**
  String get petHistoryTabRecords;

  /// No description provided for @petHistoryNoPetsFound.
  ///
  /// In en, this message translates to:
  /// **'No pets found. Add your first pet.'**
  String get petHistoryNoPetsFound;

  /// No description provided for @petHistoryAllPets.
  ///
  /// In en, this message translates to:
  /// **'All Pets'**
  String get petHistoryAllPets;

  /// No description provided for @petHistoryNoPetsToShow.
  ///
  /// In en, this message translates to:
  /// **'No pets to show yet. Add your first pet.'**
  String get petHistoryNoPetsToShow;

  /// No description provided for @petHistoryUpToDate.
  ///
  /// In en, this message translates to:
  /// **'Now you\'re up to date! 🎉'**
  String get petHistoryUpToDate;

  /// No description provided for @petHistoryRecordsContent.
  ///
  /// In en, this message translates to:
  /// **'Records content'**
  String get petHistoryRecordsContent;

  /// No description provided for @petHistoryAddAppointment.
  ///
  /// In en, this message translates to:
  /// **'Add appointment'**
  String get petHistoryAddAppointment;

  /// No description provided for @petHistoryViewProfile.
  ///
  /// In en, this message translates to:
  /// **'View profile'**
  String get petHistoryViewProfile;

  /// No description provided for @petHistoryNoMedications.
  ///
  /// In en, this message translates to:
  /// **'No medications'**
  String get petHistoryNoMedications;

  /// No description provided for @petHistoryUnableToLoadPets.
  ///
  /// In en, this message translates to:
  /// **'Unable to load pets'**
  String get petHistoryUnableToLoadPets;

  /// No description provided for @petHistoryFailedToLoadDiary.
  ///
  /// In en, this message translates to:
  /// **'Failed to load diary'**
  String get petHistoryFailedToLoadDiary;

  /// No description provided for @petHistoryAllergicTo.
  ///
  /// In en, this message translates to:
  /// **'Allergic To'**
  String get petHistoryAllergicTo;

  /// No description provided for @petHistoryNoKnownAllergies.
  ///
  /// In en, this message translates to:
  /// **'No known allergies'**
  String get petHistoryNoKnownAllergies;

  /// No description provided for @petProfileEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Pet Profile'**
  String get petProfileEditTitle;

  /// No description provided for @petProfileHealthCard.
  ///
  /// In en, this message translates to:
  /// **'Health Card'**
  String get petProfileHealthCard;

  /// No description provided for @petProfileLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to load pet profile'**
  String get petProfileLoadFailed;

  /// No description provided for @petProfileNoPatientData.
  ///
  /// In en, this message translates to:
  /// **'No patient data'**
  String get petProfileNoPatientData;

  /// No description provided for @petProfileEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get petProfileEdit;

  /// No description provided for @petProfileGender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get petProfileGender;

  /// No description provided for @petProfileAge.
  ///
  /// In en, this message translates to:
  /// **'Age'**
  String get petProfileAge;

  /// No description provided for @petProfileOverview.
  ///
  /// In en, this message translates to:
  /// **'OVERVIEW'**
  String get petProfileOverview;

  /// No description provided for @petProfilePreventive.
  ///
  /// In en, this message translates to:
  /// **'PREVENTIVE'**
  String get petProfilePreventive;

  /// No description provided for @petProfileMedications.
  ///
  /// In en, this message translates to:
  /// **'MEDICATIONS'**
  String get petProfileMedications;

  /// No description provided for @petProfilePlans.
  ///
  /// In en, this message translates to:
  /// **'PLANS'**
  String get petProfilePlans;

  /// No description provided for @petProfileHealth.
  ///
  /// In en, this message translates to:
  /// **'HEALTH'**
  String get petProfileHealth;

  /// No description provided for @petProfileWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get petProfileWeight;

  /// No description provided for @petProfileAllergies.
  ///
  /// In en, this message translates to:
  /// **'Allergies'**
  String get petProfileAllergies;

  /// No description provided for @petProfileNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get petProfileNone;

  /// No description provided for @petProfileShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get petProfileShare;

  /// No description provided for @petProfileRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get petProfileRemove;

  /// No description provided for @petProfileRemovePet.
  ///
  /// In en, this message translates to:
  /// **'Remove Pet'**
  String get petProfileRemovePet;

  /// No description provided for @petProfileRemoveConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to remove {name}? This action cannot be undone.'**
  String petProfileRemoveConfirm(String name);

  /// No description provided for @petProfileRemovedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Pet removed successfully'**
  String get petProfileRemovedSuccess;

  /// No description provided for @petProfileRemoveFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to remove pet'**
  String get petProfileRemoveFailed;

  /// No description provided for @editPetOverview.
  ///
  /// In en, this message translates to:
  /// **'OVERVIEW'**
  String get editPetOverview;

  /// No description provided for @editPetHealth.
  ///
  /// In en, this message translates to:
  /// **'HEALTH'**
  String get editPetHealth;

  /// No description provided for @editPetIds.
  ///
  /// In en, this message translates to:
  /// **'IDS'**
  String get editPetIds;

  /// No description provided for @editPetName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get editPetName;

  /// No description provided for @editPetAllergies.
  ///
  /// In en, this message translates to:
  /// **'Allergies'**
  String get editPetAllergies;

  /// No description provided for @editPetAllergiesHint.
  ///
  /// In en, this message translates to:
  /// **'Outside Food'**
  String get editPetAllergiesHint;

  /// No description provided for @editPetDistinctiveMarks.
  ///
  /// In en, this message translates to:
  /// **'Distinctive marks'**
  String get editPetDistinctiveMarks;

  /// No description provided for @editPetDistinctiveMarksHint.
  ///
  /// In en, this message translates to:
  /// **'Scars, spots, special markings…'**
  String get editPetDistinctiveMarksHint;

  /// No description provided for @editPetMicrochipCode.
  ///
  /// In en, this message translates to:
  /// **'Microchip Code'**
  String get editPetMicrochipCode;

  /// No description provided for @editPetPassportId.
  ///
  /// In en, this message translates to:
  /// **'Passport ID'**
  String get editPetPassportId;

  /// No description provided for @editPetInsuranceNumber.
  ///
  /// In en, this message translates to:
  /// **'Insurance Number'**
  String get editPetInsuranceNumber;

  /// No description provided for @editPetSpecies.
  ///
  /// In en, this message translates to:
  /// **'Species'**
  String get editPetSpecies;

  /// No description provided for @editPetBreed.
  ///
  /// In en, this message translates to:
  /// **'Breed'**
  String get editPetBreed;

  /// No description provided for @editPetNoBreedsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No breeds available'**
  String get editPetNoBreedsAvailable;

  /// No description provided for @editPetBreedOptional.
  ///
  /// In en, this message translates to:
  /// **'Breed (optional)'**
  String get editPetBreedOptional;

  /// No description provided for @editPetSelectBreedHint.
  ///
  /// In en, this message translates to:
  /// **'Select Breed (max 2)'**
  String get editPetSelectBreedHint;

  /// No description provided for @editPetSearchBreed.
  ///
  /// In en, this message translates to:
  /// **'Search breed'**
  String get editPetSearchBreed;

  /// No description provided for @editPetMaxTwoBreeds.
  ///
  /// In en, this message translates to:
  /// **'You can select maximum 2 breeds'**
  String get editPetMaxTwoBreeds;

  /// No description provided for @editPetColourOptional.
  ///
  /// In en, this message translates to:
  /// **'Colour (optional)'**
  String get editPetColourOptional;

  /// No description provided for @editPetGenderOptional.
  ///
  /// In en, this message translates to:
  /// **'Gender (optional)'**
  String get editPetGenderOptional;

  /// No description provided for @editPetSelectGender.
  ///
  /// In en, this message translates to:
  /// **'Select Gender'**
  String get editPetSelectGender;

  /// No description provided for @editPetReproductiveStatusOptional.
  ///
  /// In en, this message translates to:
  /// **'Reproductive Status (optional)'**
  String get editPetReproductiveStatusOptional;

  /// No description provided for @editPetSelectReproductiveStatus.
  ///
  /// In en, this message translates to:
  /// **'Select Reproductive Status'**
  String get editPetSelectReproductiveStatus;

  /// No description provided for @editPetBloodTypeOptional.
  ///
  /// In en, this message translates to:
  /// **'Blood type (optional)'**
  String get editPetBloodTypeOptional;

  /// No description provided for @editPetSelectBloodType.
  ///
  /// In en, this message translates to:
  /// **'Select blood type'**
  String get editPetSelectBloodType;

  /// No description provided for @editPetDateOfBirth.
  ///
  /// In en, this message translates to:
  /// **'Date of Birth'**
  String get editPetDateOfBirth;

  /// No description provided for @editPetWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get editPetWeight;

  /// No description provided for @editPetKg.
  ///
  /// In en, this message translates to:
  /// **'Kg'**
  String get editPetKg;

  /// No description provided for @editPetTakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take Photo'**
  String get editPetTakePhoto;

  /// No description provided for @editPetChooseFromLibrary.
  ///
  /// In en, this message translates to:
  /// **'Choose from Library'**
  String get editPetChooseFromLibrary;

  /// No description provided for @editPetPleaseEnterName.
  ///
  /// In en, this message translates to:
  /// **'Please enter a name'**
  String get editPetPleaseEnterName;

  /// No description provided for @editPetUpdatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Pet profile updated successfully'**
  String get editPetUpdatedSuccess;

  /// No description provided for @editPetUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to update pet profile'**
  String get editPetUpdateFailed;

  /// No description provided for @editPetSelectSpecies.
  ///
  /// In en, this message translates to:
  /// **'Select Species'**
  String get editPetSelectSpecies;

  /// No description provided for @editPetSearchSpecies.
  ///
  /// In en, this message translates to:
  /// **'Search species'**
  String get editPetSearchSpecies;

  /// No description provided for @addOptionsAppointment.
  ///
  /// In en, this message translates to:
  /// **'APPOINTMENT'**
  String get addOptionsAppointment;

  /// No description provided for @addOptionsDiaryUpdate.
  ///
  /// In en, this message translates to:
  /// **'DIARY UPDATE'**
  String get addOptionsDiaryUpdate;

  /// No description provided for @addOptionsChat.
  ///
  /// In en, this message translates to:
  /// **'CHAT'**
  String get addOptionsChat;

  /// No description provided for @addOptionsPet.
  ///
  /// In en, this message translates to:
  /// **'PET'**
  String get addOptionsPet;

  /// No description provided for @appointmentClinicInfo.
  ///
  /// In en, this message translates to:
  /// **'Clinic Information'**
  String get appointmentClinicInfo;

  /// No description provided for @appointmentReasonForVisit.
  ///
  /// In en, this message translates to:
  /// **'Reason for Visit'**
  String get appointmentReasonForVisit;

  /// No description provided for @appointmentMedicalHistorySection.
  ///
  /// In en, this message translates to:
  /// **'Medical History'**
  String get appointmentMedicalHistorySection;

  /// No description provided for @formatsDate.
  ///
  /// In en, this message translates to:
  /// **'DATE'**
  String get formatsDate;

  /// No description provided for @formatsHour.
  ///
  /// In en, this message translates to:
  /// **'HOUR'**
  String get formatsHour;

  /// No description provided for @formatsWeight.
  ///
  /// In en, this message translates to:
  /// **'WEIGHT'**
  String get formatsWeight;

  /// No description provided for @formatsTemperature.
  ///
  /// In en, this message translates to:
  /// **'TEMPERATURE'**
  String get formatsTemperature;

  /// No description provided for @formatsLiquids.
  ///
  /// In en, this message translates to:
  /// **'LIQUIDS'**
  String get formatsLiquids;

  /// No description provided for @discoverClinicOpeningSearch.
  ///
  /// In en, this message translates to:
  /// **'Opening clinic search...'**
  String get discoverClinicOpeningSearch;

  /// No description provided for @discoverClinicOpeningQR.
  ///
  /// In en, this message translates to:
  /// **'Opening QR scanner...'**
  String get discoverClinicOpeningQR;

  /// No description provided for @discoverClinicExploring.
  ///
  /// In en, this message translates to:
  /// **'Exploring clinics...'**
  String get discoverClinicExploring;

  /// No description provided for @changePasswordUserIdNotFound.
  ///
  /// In en, this message translates to:
  /// **'User ID not found. Please login again.'**
  String get changePasswordUserIdNotFound;

  /// No description provided for @changePasswordOpeningRecovery.
  ///
  /// In en, this message translates to:
  /// **'Opening password recovery...'**
  String get changePasswordOpeningRecovery;

  /// No description provided for @notificationPermissionError.
  ///
  /// In en, this message translates to:
  /// **'Error requesting permission'**
  String get notificationPermissionError;

  /// No description provided for @notificationPermissionEnabled.
  ///
  /// In en, this message translates to:
  /// **'Notifications enabled successfully!'**
  String get notificationPermissionEnabled;

  /// No description provided for @notificationPermissionRequired.
  ///
  /// In en, this message translates to:
  /// **'Notification permission is required for important updates. You can enable it later in settings.'**
  String get notificationPermissionRequired;

  /// No description provided for @notificationAlreadyEnabled.
  ///
  /// In en, this message translates to:
  /// **'Notifications already enabled on this device.'**
  String get notificationAlreadyEnabled;

  /// No description provided for @notificationEnabledShort.
  ///
  /// In en, this message translates to:
  /// **'Notifications enabled.'**
  String get notificationEnabledShort;

  /// No description provided for @notificationPermissionDescription.
  ///
  /// In en, this message translates to:
  /// **'Stay updated with important alerts, reminders, and updates about your pets.'**
  String get notificationPermissionDescription;

  /// No description provided for @notificationPermissionImportant.
  ///
  /// In en, this message translates to:
  /// **'Important notifications'**
  String get notificationPermissionImportant;

  /// No description provided for @notificationMaybeLater.
  ///
  /// In en, this message translates to:
  /// **'Maybe Later'**
  String get notificationMaybeLater;

  /// No description provided for @personalDetailsError.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get personalDetailsError;

  /// No description provided for @changePasswordFailedToFetchUser.
  ///
  /// In en, this message translates to:
  /// **'Failed to fetch user information'**
  String get changePasswordFailedToFetchUser;

  /// No description provided for @changePasswordSuccess.
  ///
  /// In en, this message translates to:
  /// **'Password changed successfully'**
  String get changePasswordSuccess;

  /// No description provided for @changePasswordFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to change password'**
  String get changePasswordFailed;

  /// No description provided for @notificationFailedToRegisterToken.
  ///
  /// In en, this message translates to:
  /// **'Failed to register notification token'**
  String get notificationFailedToRegisterToken;

  /// No description provided for @personalDetailsNewPassword.
  ///
  /// In en, this message translates to:
  /// **'New Password'**
  String get personalDetailsNewPassword;

  /// No description provided for @personalDetailsLeaveBlank.
  ///
  /// In en, this message translates to:
  /// **'Leave blank to keep current password'**
  String get personalDetailsLeaveBlank;

  /// No description provided for @personalDetailsProfileUpdated.
  ///
  /// In en, this message translates to:
  /// **'Profile updated'**
  String get personalDetailsProfileUpdated;

  /// No description provided for @personalDetailsFailedToUpdate.
  ///
  /// In en, this message translates to:
  /// **'Failed to update'**
  String get personalDetailsFailedToUpdate;

  /// No description provided for @personalDetailsAccountDeleted.
  ///
  /// In en, this message translates to:
  /// **'Account deleted'**
  String get personalDetailsAccountDeleted;

  /// No description provided for @personalDetailsFailedToDeleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete account'**
  String get personalDetailsFailedToDeleteAccount;

  /// No description provided for @personalDetailsSomethingWentWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get personalDetailsSomethingWentWrong;

  /// No description provided for @personalDetailsUnableToLoadProfile.
  ///
  /// In en, this message translates to:
  /// **'Unable to load your profile.'**
  String get personalDetailsUnableToLoadProfile;

  /// No description provided for @personalDetailsSaveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get personalDetailsSaveChanges;

  /// No description provided for @personalDetailsDeleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete Account'**
  String get personalDetailsDeleteAccount;

  /// No description provided for @personalDetailsDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete your account? This action cannot be undone.'**
  String get personalDetailsDeleteConfirm;

  /// No description provided for @personalDetailsCurrency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get personalDetailsCurrency;

  /// No description provided for @personalDetailsRole.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get personalDetailsRole;

  /// No description provided for @personalDetailsNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get personalDetailsNotSet;

  /// No description provided for @personalDetailsUser.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get personalDetailsUser;

  /// No description provided for @diaryDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Diary'**
  String get diaryDeleteTitle;

  /// No description provided for @diaryDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this diary entry? This action cannot be undone.'**
  String get diaryDeleteConfirm;

  /// No description provided for @diaryDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete diary'**
  String get diaryDeleteFailed;

  /// No description provided for @diaryTakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take Photo'**
  String get diaryTakePhoto;

  /// No description provided for @diaryChooseFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from Gallery'**
  String get diaryChooseFromGallery;

  /// No description provided for @diaryErrorSelectingFile.
  ///
  /// In en, this message translates to:
  /// **'Error selecting file'**
  String get diaryErrorSelectingFile;

  /// No description provided for @appointmentStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get appointmentStatus;

  /// No description provided for @appointmentSelectStatus.
  ///
  /// In en, this message translates to:
  /// **'Select status'**
  String get appointmentSelectStatus;

  /// No description provided for @appointmentUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get appointmentUpcoming;

  /// No description provided for @appointmentClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get appointmentClear;

  /// No description provided for @appointmentApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get appointmentApply;

  /// No description provided for @appointmentPleaseSelectClinic.
  ///
  /// In en, this message translates to:
  /// **'Please select a clinic'**
  String get appointmentPleaseSelectClinic;

  /// No description provided for @appointmentFailedToCreate.
  ///
  /// In en, this message translates to:
  /// **'Failed to create appointment'**
  String get appointmentFailedToCreate;

  /// No description provided for @appointmentErrorCreating.
  ///
  /// In en, this message translates to:
  /// **'Error creating appointment'**
  String get appointmentErrorCreating;

  /// No description provided for @appointmentLabelDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get appointmentLabelDate;

  /// No description provided for @appointmentLabelTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get appointmentLabelTime;

  /// No description provided for @appointmentLabelType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get appointmentLabelType;

  /// No description provided for @appointmentLabelVetClinic.
  ///
  /// In en, this message translates to:
  /// **'Vet Clinic'**
  String get appointmentLabelVetClinic;

  /// No description provided for @appointmentLabelSymptoms.
  ///
  /// In en, this message translates to:
  /// **'Symptoms'**
  String get appointmentLabelSymptoms;

  /// No description provided for @appointmentLabelDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get appointmentLabelDuration;

  /// No description provided for @appointmentLabelUrgency.
  ///
  /// In en, this message translates to:
  /// **'Urgency'**
  String get appointmentLabelUrgency;

  /// No description provided for @appointmentLabelPreviousTreatment.
  ///
  /// In en, this message translates to:
  /// **'Previous Treatment'**
  String get appointmentLabelPreviousTreatment;

  /// No description provided for @appointmentLabelTreatmentDetails.
  ///
  /// In en, this message translates to:
  /// **'Treatment Details'**
  String get appointmentLabelTreatmentDetails;

  /// No description provided for @appointmentLabelVaccinationStatus.
  ///
  /// In en, this message translates to:
  /// **'Vaccination Status'**
  String get appointmentLabelVaccinationStatus;

  /// No description provided for @appointmentLabelConditions.
  ///
  /// In en, this message translates to:
  /// **'Conditions'**
  String get appointmentLabelConditions;

  /// No description provided for @appointmentLabelMedications.
  ///
  /// In en, this message translates to:
  /// **'Medications'**
  String get appointmentLabelMedications;

  /// No description provided for @appointmentLabelSurgeries.
  ///
  /// In en, this message translates to:
  /// **'Surgeries'**
  String get appointmentLabelSurgeries;

  /// No description provided for @addPetSearchBreed.
  ///
  /// In en, this message translates to:
  /// **'Search breed'**
  String get addPetSearchBreed;

  /// No description provided for @addPetColourOptional.
  ///
  /// In en, this message translates to:
  /// **'Colour (optional)'**
  String get addPetColourOptional;

  /// No description provided for @addPetBloodTypeOptional.
  ///
  /// In en, this message translates to:
  /// **'Blood type (optional)'**
  String get addPetBloodTypeOptional;

  /// No description provided for @addPetSelectBloodType.
  ///
  /// In en, this message translates to:
  /// **'Select blood type'**
  String get addPetSelectBloodType;

  /// No description provided for @addPetDistinctiveMarks.
  ///
  /// In en, this message translates to:
  /// **'Distinctive marks'**
  String get addPetDistinctiveMarks;

  /// No description provided for @addPetDistinctiveMarksHint.
  ///
  /// In en, this message translates to:
  /// **'Scars, spots, special markings…'**
  String get addPetDistinctiveMarksHint;

  /// No description provided for @addPetMicrochipCode.
  ///
  /// In en, this message translates to:
  /// **'Microchip code'**
  String get addPetMicrochipCode;

  /// No description provided for @addPetMicrochipHint.
  ///
  /// In en, this message translates to:
  /// **'000000000000000'**
  String get addPetMicrochipHint;

  /// No description provided for @addPetPassportId.
  ///
  /// In en, this message translates to:
  /// **'Passport ID'**
  String get addPetPassportId;

  /// No description provided for @addPetPassportHint.
  ///
  /// In en, this message translates to:
  /// **'Passport number'**
  String get addPetPassportHint;

  /// No description provided for @addPetInsuranceNumber.
  ///
  /// In en, this message translates to:
  /// **'Insurance number'**
  String get addPetInsuranceNumber;

  /// No description provided for @addPetInsuranceHint.
  ///
  /// In en, this message translates to:
  /// **'Policy number'**
  String get addPetInsuranceHint;

  /// No description provided for @addPetPetAddedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Pet added successfully'**
  String get addPetPetAddedSuccess;

  /// No description provided for @addPetFailedToAdd.
  ///
  /// In en, this message translates to:
  /// **'Failed to add pet'**
  String get addPetFailedToAdd;

  /// No description provided for @addPetError.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get addPetError;

  /// No description provided for @signupEnterYourName.
  ///
  /// In en, this message translates to:
  /// **'Enter your name'**
  String get signupEnterYourName;

  /// No description provided for @signupRegistrationSuccess.
  ///
  /// In en, this message translates to:
  /// **'Registration successful'**
  String get signupRegistrationSuccess;

  /// No description provided for @signupRegistrationFailed.
  ///
  /// In en, this message translates to:
  /// **'Registration failed'**
  String get signupRegistrationFailed;

  /// No description provided for @signupError.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get signupError;

  /// No description provided for @loginLoginSuccess.
  ///
  /// In en, this message translates to:
  /// **'Login successful'**
  String get loginLoginSuccess;

  /// No description provided for @loginLoginFailed.
  ///
  /// In en, this message translates to:
  /// **'Login failed'**
  String get loginLoginFailed;

  /// No description provided for @loginError.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get loginError;

  /// No description provided for @editPetError.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get editPetError;

  /// No description provided for @editPetErrorPickingImage.
  ///
  /// In en, this message translates to:
  /// **'Error picking image'**
  String get editPetErrorPickingImage;
}

class _SDelegate extends LocalizationsDelegate<S> {
  const _SDelegate();

  @override
  Future<S> load(Locale locale) {
    return SynchronousFuture<S>(lookupS(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_SDelegate old) => false;
}

S lookupS(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return SEn();
    case 'es':
      return SEs();
  }

  throw FlutterError(
    'S.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
