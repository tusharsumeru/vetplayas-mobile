import 'package:flutter/material.dart';

class ActionBottomSheet extends StatelessWidget {
  final List<ActionItem> actions;
  final String? title;

  const ActionBottomSheet({
    super.key,
    required this.actions,
    this.title,
  });

  static void show({
    required BuildContext context,
    required List<ActionItem> actions,
    String? title,
  }) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => ActionBottomSheet(
        actions: actions,
        title: title,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
            if (title != null) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Text(
                  title!,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Colors.black87,
                  ),
                ),
              ),
              const Divider(height: 1),
            ],
            ...actions.map((action) {
              return ListTile(
                leading: action.icon != null
                    ? Icon(action.icon, color: action.iconColor ?? const Color(0xFF00C2D1))
                    : null,
                title: Text(
                  action.label,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: action.textColor ?? Colors.black87,
                  ),
                ),
                onTap: () {
                  Navigator.pop(context);
                  action.onTap();
                },
              );
            }).toList(),
            ],
          ),
        ),
      ),
    );
  }
}

class ActionItem {
  final String label;
  final IconData? icon;
  final Color? iconColor;
  final Color? textColor;
  final VoidCallback onTap;

  ActionItem({
    required this.label,
    this.icon,
    this.iconColor,
    this.textColor,
    required this.onTap,
  });
}

