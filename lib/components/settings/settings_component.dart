import 'package:flutter/material.dart';
import 'package:digitail_v1/generated/l10n.dart';
import 'package:digitail_v1/components/settings/language_selector.dart';
import 'package:digitail_v1/components/settings/formats_component.dart';
import 'package:digitail_v1/components/settings/notifications_component.dart';
import 'package:digitail_v1/components/settings/change_password_component.dart';
import 'package:digitail_v1/components/settings/personal_details_component.dart';
import 'package:digitail_v1/actions/actions.dart';
import 'package:digitail_v1/components/appointment/appointment_booking_screen.dart';

class SettingsComponent extends StatefulWidget {
  const SettingsComponent({super.key});

  @override
  State<SettingsComponent> createState() => _SettingsComponentState();
}

class _SettingsComponentState extends State<SettingsComponent> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Rebuild whenever the locale changes
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context),
              const SizedBox(height: 24),
              _buildPreferencesCard(context),
              const SizedBox(height: 24),
              _buildAboutSection(context),
              const SizedBox(height: 24),
              _buildLogoutButton(context),
              const SizedBox(height: 16),
              _buildVersionText(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        // IconButton(
        //   icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
        //   color: Colors.grey.shade800,
        //   onPressed: () {
        //     Navigator.of(context).maybePop();
        //   },
        // ),
        Expanded(
          child: Center(
            child: Text(
              S.of(context)!.settingsAccount,
              style: TextStyle(
                color: Colors.black,
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        const SizedBox(width: 48),
      ],
    );
  }

  Widget _buildPreferencesCard(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              S.of(context)!.settingsPreferences,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade800,
              ),
            ),
            const SizedBox(height: 16),
            GridView.count(
              shrinkWrap: true,
              physics: const ClampingScrollPhysics(),
              crossAxisCount: 3,
              mainAxisSpacing: 16,
              crossAxisSpacing: 12,
              childAspectRatio: 0.9,
              children: [
                _PreferenceTile(
                  icon: Icons.list_alt,
                  label: S.of(context)!.settingsActivity,
                ),
                _PreferenceTile(
                  icon: Icons.pets,
                  label: S.of(context)!.settingsPets,
                ),
                _PreferenceTile(
                  icon: Icons.person_outline,
                  label: S.of(context)!.settingsPersonalDetails,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const PersonalDetailsComponent(),
                    ),
                  ),
                ),
                _PreferenceTile(
                  icon: Icons.chat_bubble_outline,
                  label: S.of(context)!.settingsChangePassword,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ChangePasswordComponent(),
                    ),
                  ),
                ),
                _PreferenceTile(
                  icon: Icons.language,
                  label: S.of(context)!.settingsLanguage,
                  onTap: () => showLanguageSelector(context),
                ),
                _PreferenceTile(
                  icon: Icons.description_outlined,
                  label: S.of(context)!.settingsFormats,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const FormatsComponent(),
                    ),
                  ),
                ),
                _PreferenceTile(
                  icon: Icons.notifications_none,
                  label: S.of(context)!.settingsNotifications,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const NotificationsComponent(),
                    ),
                  ),
                ),
                _PreferenceTile(
                  icon: Icons.local_hospital_outlined,
                  label: S.of(context)!.settingsDiscoverClinics,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const AppointmentBookingScreen(),
                    ),
                  ),
                ),
                _PreferenceTile(
                  icon: Icons.credit_card,
                  label: S.of(context)!.settingsPayment,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAboutSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          S.of(context)!.settingsAbout,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.grey.shade800,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            children: [
              _AboutTile(title: S.of(context)!.settingsShareDigitail),
              const Divider(height: 1),
              _AboutTile(title: S.of(context)!.settingsEmailUs),
              const Divider(height: 1),
              _AboutTile(
                title: S.of(context)!.settingsAccountDeletion,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const PersonalDetailsComponent(),
                  ),
                ),
              ),
              const Divider(height: 1),
              _AboutTile(title: S.of(context)!.settingsPrivacyPolicy),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLogoutButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: () async {
          // Confirm logout
          final confirmed = await showDialog<bool>(
            context: context,
            builder: (ctx) => AlertDialog(
              backgroundColor: Colors.white,
              title: Text(
                S.of(context)!.settingsLogout,
                style: const TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.w600,
                ),
              ),
              content: Text(
                S.of(context)!.settingsLogout,
                style: const TextStyle(
                  color: Colors.black,
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(false),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(color: Colors.black),
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(true),
                  child: Text(
                    S.of(context)!.settingsLogout,
                    style: const TextStyle(color: Colors.red),
                  ),
                ),
              ],
            ),
          );

          if (confirmed != true) return;

          // App-level logout: try backend device logout, fall back to local if server has no device
          final resp = await logoutCurrentDevice();
          if (!mounted) return;

          if (!resp.success && (resp.statusCode == 404 || resp.statusCode == 400)) {
            await logout();
          }

          Navigator.pushNamedAndRemoveUntil(context, '/login', (_) => false);
        },
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.red,
          side: const BorderSide(color: Colors.red),
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        child: Text(
          S.of(context)!.settingsLogout,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  Widget _buildVersionText() {
    return Center(
      // child: Text(
      //   'VERSION NUMBER 2.7.26',
      //   style: TextStyle(
      //     fontSize: 12,
      //     color: Colors.grey.shade500,
      //   ),
      // ),
    );
  }
}

class _PreferenceTile extends StatelessWidget {
  const _PreferenceTile({required this.icon, required this.label, this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: const Color(0xFFF6F8FF),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(icon, color: const Color(0xFF3B6FF5), size: 28),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label.toUpperCase(),
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 11,
            letterSpacing: 0.3,
            color: Colors.grey.shade700,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _AboutTile extends StatelessWidget {
  const _AboutTile({required this.title, this.onTap});

  final String title;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(
        title.toUpperCase(),
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: Color(0xFF3B6FF5),
        ),
      ),
      trailing: const Icon(
        Icons.arrow_forward_ios_rounded,
        size: 16,
        color: Color(0xFFB0B5C3),
      ),
      onTap: onTap,
    );
  }
}
