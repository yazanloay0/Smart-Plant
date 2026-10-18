import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import 'social_button.dart';

/// The three-phase primary CTA shared by the auth screens — a direct port of
/// the prototype's JS button choreography.
///
/// Takes PRIMITIVES (`busy` / `success`) instead of a status enum on purpose:
/// sign-in and sign-up each own their state-machine enum, but the button only
/// cares about which phase it is rendering. Both screens therefore share one
/// widget while keeping their controllers independent.
///
///   idle       -> [label] + trailing arrow badge
///   busy       -> spinner + [submittingLabel]  ("Connecting to Greenhouse...")
///   success    -> check badge + [successLabel] ("Welcome, Elena!")
class AuthCta extends StatelessWidget {
  const AuthCta({
    super.key,
    required this.label,
    required this.submittingLabel,
    required this.successLabel,
    required this.busy,
    required this.success,
    required this.onPressed,
  });

  final String label;
  final String submittingLabel;
  final String successLabel;
  final bool busy;
  final bool success;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final bool locked = busy || success;
    return PressScale(
      pressedScale: 0.98,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: SpColors.primary, // #0F5238 — the mock's dark forest green
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.12),
              offset: const Offset(0, 4),
              blurRadius: 10,
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(24),
            onTap: locked ? null : onPressed,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (busy && !success)
                    const Padding(
                      padding: EdgeInsets.only(right: 10),
                      child: SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor:
                              AlwaysStoppedAnimation(SpColors.onPrimary),
                        ),
                      ),
                    ),
                  if (success)
                    const Padding(
                      padding: EdgeInsets.only(right: 10),
                      child: Icon(
                        Icons.check_circle,
                        size: 18,
                        color: SpColors.onPrimary,
                      ),
                    ),
                  Text(
                    success
                        ? successLabel
                        : busy
                            ? submittingLabel
                            : label,
                    style: SpTypography.labelLg
                        .copyWith(color: SpColors.onPrimary),
                  ),
                  if (!busy && !success) ...[
                    const SizedBox(width: 8),
                    const Icon(
                      Icons.arrow_forward,
                      size: 18,
                      color: SpColors.onPrimary,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Hairline divider with a centered caption — shared by both auth cards
/// (sign-in says "OR SIGN IN WITH", sign-up says "OR").
class OrDivider extends StatelessWidget {
  const OrDivider({this.caption = 'OR SIGN IN WITH', super.key});

  final String caption;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(
          child: SizedBox(
            height: 1,
            child: ColoredBox(color: SpColors.surfaceContainerHigh),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            caption,
            style: SpTypography.labelSm.copyWith(color: SpColors.outline),
          ),
        ),
        const Expanded(
          child: SizedBox(
            height: 1,
            child: ColoredBox(color: SpColors.surfaceContainerHigh),
          ),
        ),
      ],
    );
  }
}
