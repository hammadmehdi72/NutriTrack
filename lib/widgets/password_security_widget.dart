// PURPOSE:  Password strength meter.
// USES:     AppValidators.
// STRATEGY: Score the password as the user types.
// DOES:     Shows strength, rules met and whether passwords match.

import 'package:flutter/material.dart';
import '../utils/constants.dart';
import '../utils/validators.dart';

class PasswordSecurityWidget extends StatelessWidget {
  final String password;
  final String? confirmPassword;

  const PasswordSecurityWidget({
    super.key,
    required this.password,
    this.confirmPassword,
  });

  @override
  Widget build(BuildContext context) {
    if (password.isEmpty) {
      return const SizedBox.shrink();
    }

    final score = AppValidators.getPasswordStrengthScore(password);
    final strengthLabel = AppValidators.getPasswordStrengthLabel(score);

    Color strengthColor;
    switch (score) {
      case 1:
        strengthColor = const Color(0xFFEF4444); // Red
        break;
      case 2:
        strengthColor = const Color(0xFFF97316); // Orange
        break;
      case 3:
        strengthColor = const Color(0xFFF59E0B); // Amber
        break;
      case 4:
        strengthColor = AppColors.success; // Emerald Green
        break;
      default:
        strengthColor = Colors.grey;
    }

    final bool hasLength = AppValidators.hasMinLength(password, 8);
    final bool hasUpperLower = AppValidators.hasUppercase(password) && AppValidators.hasLowercase(password);
    final bool hasNumber = AppValidators.hasDigit(password);
    final bool hasSpecial = AppValidators.hasSpecialChar(password);

    final bool showMatch = confirmPassword != null && confirmPassword!.isNotEmpty;
    final bool isMatching = showMatch && (password == confirmPassword);

    return Container(
      margin: const EdgeInsets.only(top: 8, bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Theme.of(context).brightness == Brightness.dark
              ? AppColors.borderDark
              : AppColors.borderLight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Strength Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Password Strength',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              ),
              Text(
                strengthLabel,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: strengthColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),

          // 4-segment meter
          Row(
            children: List.generate(4, (index) {
              final active = index < score;
              return Expanded(
                child: Container(
                  height: 4,
                  margin: EdgeInsets.only(right: index < 3 ? 4 : 0),
                  decoration: BoxDecoration(
                    color: active ? strengthColor : Colors.grey.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 10),

          // Checklist rules
          _buildRequirementItem(
            text: 'At least 8 characters',
            isMet: hasLength,
          ),
          _buildRequirementItem(
            text: 'Both uppercase & lowercase letters',
            isMet: hasUpperLower,
          ),
          _buildRequirementItem(
            text: 'At least one number (0-9)',
            isMet: hasNumber,
          ),
          _buildRequirementItem(
            text: 'At least one special character (!@#\$%^&*)',
            isMet: hasSpecial,
          ),

          // Confirm match indicator if typed
          if (showMatch) ...[
            const Divider(height: 16),
            Row(
              children: [
                Icon(
                  isMatching ? Icons.check_circle : Icons.cancel,
                  size: 14,
                  color: isMatching ? AppColors.success : const Color(0xFFEF4444),
                ),
                const SizedBox(width: 6),
                Text(
                  isMatching ? 'Passwords match' : 'Passwords do not match yet',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: isMatching ? AppColors.success : const Color(0xFFEF4444),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildRequirementItem({required String text, required bool isMet}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Row(
        children: [
          Icon(
            isMet ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
            size: 13,
            color: isMet ? AppColors.success : Colors.grey.shade400,
          ),
          const SizedBox(width: 6),
          Text(
            text,
            style: TextStyle(
              fontSize: 11,
              fontWeight: isMet ? FontWeight.w600 : FontWeight.normal,
              color: isMet ? AppColors.success : Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }
}
