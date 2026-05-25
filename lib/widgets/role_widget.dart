import 'package:flutter/material.dart';
import '../controllers/auth_controller.dart';

class RoleWidget extends StatelessWidget {
  final List<String> allowedRoles;
  final Widget child;
  final Widget? fallback;

  const RoleWidget({
    super.key,
    required this.allowedRoles,
    required this.child,
    this.fallback,
  });

  @override
  Widget build(BuildContext context) {
    if (allowedRoles.contains(AuthController.currentRole)) {
      return child;
    }

    return fallback ?? const SizedBox.shrink();
  }
}
