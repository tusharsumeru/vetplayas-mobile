import 'package:flutter/material.dart';
import '../../actions/actions.dart';
import '../../main_screen/add_new_screen.dart';
import '../../main_screen/appointment_screen.dart';
import '../../generated/l10n.dart';
import '../diary/diary_component.dart';

class HomeComponent extends StatefulWidget {
  const HomeComponent({super.key, this.onAddAppointment});

  final VoidCallback? onAddAppointment;

  @override
  State<HomeComponent> createState() => _HomeComponentState();
}

class _HomeComponentState extends State<HomeComponent> {
  late Future<ApiResponse<GetUserResponse>> _futureUser;
  Future<ApiResponse<List<Patient>>>? _futurePets;

  @override
  void initState() {
    super.initState();
    _futureUser = getUser();
    _futurePets = getAllPatientsApi();
  }

  void refreshPets() {
    setState(() {
      _futurePets = getAllPatientsApi();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Rebuild whenever the locale changes
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        physics: const ClampingScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildGreeting(),
              const SizedBox(height: 16),
              _buildPetSelector(),
              const SizedBox(height: 20),
              _buildAppointmentsCard(context),
              const SizedBox(height: 14),
              _buildRequiresAttentionCard(),
              const SizedBox(height: 14),
              _buildLatestVisitCard(),
              const SizedBox(height: 20),
              _buildMoreToDoSection(),
              const SizedBox(height: 20),
              _buildLearningCard(),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGreeting() {
    return FutureBuilder<ApiResponse<GetUserResponse>>(
      future: _futureUser,
      builder: (context, snapshot) {
        final String name = snapshot.hasData &&
                snapshot.data != null &&
                snapshot.data!.success &&
                snapshot.data!.data != null
            ? snapshot.data!.data!.user.name
            : '';

        final displayName = name.isNotEmpty ? name : 'User';

        return Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: ClipOval(
                child: Container(
                  color: Colors.grey.shade200,
                  child: Center(
                    child: Text(
                      displayName[0].toUpperCase(),
                      style: const TextStyle(
                        color: Color(0xFF3B6FF5),
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hello $displayName',
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  S.of(context)!.greetingGoodMorning,
                  style: const TextStyle(
                    fontSize: 18,
                    color: Colors.black,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const Spacer(),
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: const Icon(
                Icons.notifications_none,
                size: 20,
                color: Colors.black87,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildPetSelector() {
    final colors = <Color>[
      Colors.orange,
      Colors.purple,
      Colors.blue,
      Colors.green,
      Colors.teal,
      Colors.pink,
    ];

    if (_futurePets == null) {
      _futurePets = getAllPatientsApi();
    }

    return FutureBuilder<ApiResponse<List<Patient>>>(
      future: _futurePets,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return SizedBox(
            height: 85,
            child: ListView.builder(
              physics: const ClampingScrollPhysics(),
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: 4,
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
                        height: 11,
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

        if (!snapshot.hasData ||
            !snapshot.data!.success ||
            snapshot.data!.data == null) {
          return SizedBox(
            height: 85,
            child: Center(
              child: Text(
                snapshot.data?.message ?? 'No pets found',
                style: TextStyle(color: Colors.grey.shade600),
              ),
            ),
          );
        }

        // Sort pets by creation date (newest first)
        final pets = sortPetsByCreatedDate(snapshot.data!.data!);

        return SizedBox(
          height: 85,
          child: ListView.builder(
            physics: const ClampingScrollPhysics(),
            scrollDirection: Axis.horizontal,
            itemCount: pets.length + 1,
            itemBuilder: (context, index) {
              if (index == pets.length) {
                // Add button
                return _PetCircle(
                  label: S.of(context)!.navAdd,
                  color: const Color.fromRGBO(0, 194, 209, 1),
                  icon: Icons.add,
                  isAdd: true,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const Scaffold(body: AddNewScreen()),
                      ),
                    ).then((_) {
                      setState(() {
                        _futurePets = getAllPatientsApi();
                      });
                    });
                  },
                );
              }
              final pet = pets[index];
              final color = colors[index % colors.length];
              // debugPrint('PET IMAGE => ${pet.photoUrl}');
              return _PetCircle(
                label: pet.name,
                color: color,
                photoUrl: pet.photoUrl, // pass photoUrl!
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildAppointmentsCard(BuildContext context) {
    return _CardShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeader(
            S.of(context)!.homeUpcomingAppointments.toUpperCase(),
            trailing: const Icon(
              Icons.chevron_right,
              size: 18,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFFE7ECFF),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.calendar_today_outlined,
                  color: Color(0xFF4E6BDF),
                ),
              ),
              const SizedBox(height: 32, width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      S.of(context)!.homeNoUpcomingAppointments,
                      style: TextStyle(
                        fontSize: 15,
                        color: Colors.black87,
                        height: 1.4,
                      ),
                    ),
                    SizedBox(height: 12),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerLeft,
            child: _OutlinedPillButton(
              label: S.of(context)!.homeAddAppointment,
              onPressed: () {
                if (widget.onAddAppointment != null) {
                  widget.onAddAppointment!.call();
                  return;
                }
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        const Scaffold(body: AppointmentScreen()),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRequiresAttentionCard() {
    return _CardShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeader(S.of(context)!.homeRequiresAttention.toUpperCase()),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFFE7ECFF),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.list_alt_outlined,
                  color: Color(0xFF4E6BDF),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  S.of(context)!.homeRequiresAttentionDescription,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.black87,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLatestVisitCard() {
    return _CardShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeader(
            S.of(context)!.homeLatestVisit.toUpperCase() +
                ' ' +
                S.of(context)!.homeSummariesSuffix,
            trailing: const Icon(
              Icons.chevron_right,
              size: 18,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFFE7ECFF),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.description_outlined,
                  color: Color(0xFF4E6BDF),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  S.of(context)!.homeLatestVisitDescription,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.black87,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMoreToDoSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          S.of(context)!.homeMoreToDo +
              ' ' +
              S.of(context)!.navSettings.toLowerCase(),
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          S.of(context)!.homeAddDiaryUpdates,
          style: const TextStyle(fontSize: 14, color: Colors.grey),
        ),
        const SizedBox(height: 12),
        _CardShell(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _IconLabel(
                icon: Icons.auto_awesome,
                label: S.of(context)!.homeDiaryQuickGeneral,
              ),
              _IconLabel(
                icon: Icons.favorite_border,
                label: S.of(context)!.homeDiaryQuickMedical,
              ),
              _IconLabel(
                icon: Icons.repeat,
                label: S.of(context)!.homeDiaryQuickBehaviour,
              ),
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const DiaryComponent(),
                    ),
                  );
                },
                child: _IconLabel(
                  icon: Icons.more_horiz,
                  label: S.of(context)!.homeDiaryQuickMore,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLearningCard() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          S.of(context)!.homeDiscoverLearningSpace,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        _CardShell(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  S.of(context)!.homeLessonsAvailable,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Colors.black87,
                  ),
                ),
              ),
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: const Color(0xFFE7ECFF),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.school_outlined,
                  color: Color(0xFF4E6BDF),
                  size: 28,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _cardHeader(String title, {Widget? trailing}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: Colors.grey,
            letterSpacing: 0.2,
          ),
        ),
        if (trailing != null) trailing,
      ],
    );
  }
}

class _PetCircle extends StatelessWidget {
  const _PetCircle({
    required this.label,
    required this.color,
    this.photoUrl, // Now accepts photoUrl!
    this.icon,
    this.isAdd = false,
    this.onTap,
  });

  final String label;
  final Color color;
  final String? photoUrl; // Added!
  final IconData? icon;
  final bool isAdd;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(100),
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
                color: isAdd ? color : Colors.white,
                border: isAdd ? null : Border.all(color: color, width: 2.5),
              ),
              child: ClipOval(
                child: isAdd
                    ? Container(
                        color: color,
                        child: icon != null
                            ? Icon(icon, color: Colors.white, size: 28)
                            : Icon(Icons.pets, color: color, size: 30),
                      )
                    : SizedBox.expand(
                        child: photoUrl != null && photoUrl!.isNotEmpty
                            ? Image.network(
                                photoUrl!.startsWith('http')
                                    ? photoUrl!
                                    : '$mediaBaseUrl${photoUrl!}',
                                fit: BoxFit.cover,
                                width: double.infinity,
                                height: double.infinity,
                                errorBuilder: (_, __, ___) => Icon(
                                  Icons.pets,
                                  color: color,
                                  size: 30,
                                ),
                              )
                            : icon != null
                                ? Icon(icon, color: Colors.white, size: 28)
                                : Icon(Icons.pets, color: color, size: 30),
                      ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: Colors.black87,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _CardShell extends StatelessWidget {
  const _CardShell({required this.child, this.padding});

  final Widget child;
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding ?? const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _OutlinedPillButton extends StatelessWidget {
  const _OutlinedPillButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        side: const BorderSide(color: Color(0xFF4E6BDF)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Color(0xFF4E6BDF),
          fontWeight: FontWeight.w700,
          fontSize: 14,
        ),
      ),
    );
  }
}

class _IconLabel extends StatelessWidget {
  const _IconLabel({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: const Color(0xFFE7ECFF),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: const Color(0xFF4E6BDF), size: 22),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }
}
