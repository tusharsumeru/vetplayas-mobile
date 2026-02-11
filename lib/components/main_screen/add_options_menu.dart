import 'package:flutter/material.dart';
import 'package:digitail_v1/generated/l10n.dart';

void showAddOptionsMenu(
  BuildContext context,
  VoidCallback onPetTap, {
  VoidCallback? onAppointmentTap,
  VoidCallback? onDiaryTap,
  VoidCallback? onSheetOpened,
  VoidCallback? onSheetClosed,
  void Function(VoidCallback close)? onSheetReady,
}) {
  final double navbarHeight = 78;
  final double safeAreaBottom = MediaQuery.of(context).padding.bottom;

  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.transparent,
    isScrollControlled: true,
    useSafeArea: false,
    enableDrag: false,
    isDismissible: true,
    builder: (sheetContext) {
      final closeSheet = () {
        Navigator.pop(sheetContext);
        onSheetClosed?.call();
      };
      // Defer so we don't call setState during build
      WidgetsBinding.instance.addPostFrameCallback((_) {
        onSheetReady?.call(closeSheet);
        onSheetOpened?.call();
      });
      return Padding(
        padding: EdgeInsets.only(bottom: navbarHeight + safeAreaBottom),
        child: AddOptionsMenu(
          onPetTap: onPetTap,
          onAppointmentTap: onAppointmentTap,
          onDiaryTap: onDiaryTap,
          onClose: closeSheet,
        ),
      );
    },
  ).whenComplete(() => onSheetClosed?.call());
}

class AddOptionsMenu extends StatelessWidget {
  const AddOptionsMenu({
    super.key,
    required this.onPetTap,
    required this.onClose,
    this.onAppointmentTap,
    this.onDiaryTap,
  });

  final VoidCallback onPetTap;
  final VoidCallback? onAppointmentTap;
  final VoidCallback? onDiaryTap;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Container(
        decoration: const BoxDecoration(
          color: Color(0xFF00C2D1),
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _OptionButton(
                icon: Icons.calendar_today_outlined,
                label: S.of(context)!.addOptionsAppointment,
                onTap: () {
                  onClose();
                  onAppointmentTap?.call();
                },
              ),
              _OptionButton(
                icon: Icons.description_outlined,
                label: S.of(context)!.addOptionsDiaryUpdate,
                onTap: () {
                  onClose();
                  onDiaryTap?.call();
                },
              ),
              _OptionButton(
                icon: Icons.chat_bubble_outline,
                label: S.of(context)!.addOptionsChat,
                onTap: () {
                  onClose();
                  // TODO: Navigate to chat
                },
              ),
              _OptionButton(
                icon: Icons.pets,
                label: S.of(context)!.addOptionsPet,
                onTap: () {
                  onClose();
                  onPetTap();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OptionButton extends StatelessWidget {
  const _OptionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 3),
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 24,
                color: const Color(0xFF00C2D1),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF00C2D1),
                  letterSpacing: 0.2,
                  height: 1.1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
